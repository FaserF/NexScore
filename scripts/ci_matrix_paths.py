"""Changed-domain path classifiers and frontend discovery for ci_matrix_detect.py."""

from __future__ import annotations

import json
import os
import subprocess
from pathlib import Path
from typing import Any

__version__ = "1.0.0"

FRONTEND_CANDIDATES = (
    ".",
    "frontend",
    "web",
    "admin",
    "panel",
    "pages-template",
    "frontend-template",
    "frontend-template/showcase",
)


def _has_glob(repo_root: Path, pattern: str) -> bool:
    return any(repo_root.glob(pattern))


def _has_shell_scripts(repo_root: Path) -> bool:
    if (repo_root / "tests" / "shell").is_dir() or (
        repo_root / "tests" / "installer"
    ).is_dir():
        return True
    skip_dirs = {
        ".git",
        "node_modules",
        ".venv",
        "venv",
        "dist",
        "build",
        ".dart_tool",
        "target",
        "__pycache__",
        ".astro",
    }
    try:
        for _root, dirs, files in os.walk(repo_root, followlinks=False):
            dirs[:] = [d for d in dirs if d not in skip_dirs]
            if any(f.endswith(".sh") for f in files):
                return True
    except OSError:
        return False
    return False


def _is_flutter_pubspec(pubspec: Path) -> bool:
    if not pubspec.is_file():
        return False
    try:
        content = pubspec.read_text(encoding="utf-8", errors="ignore")
    except OSError:
        return False
    return "flutter:" in content or "sdk: flutter" in content


def _classify_ui_mode(pkg_dir: Path, pkg_data: dict[str, Any], cfg_mode: str) -> str:
    if cfg_mode and cfg_mode != "none":
        return cfg_mode
    deps: dict[str, Any] = {}
    for section in ("dependencies", "devDependencies", "peerDependencies"):
        part = pkg_data.get(section)
        if isinstance(part, dict):
            deps.update(part)
    if "@astrojs/starlight" in deps:
        return "pages"
    if "astro" in deps:
        return "astro"
    if "@faserf/ha-ui" in deps or "lit" in deps:
        return "ha-panel"
    if "@faserf/addon-ui" in deps:
        return "addon-ui"
    if "react" in deps or "vue" in deps or "vite" in deps:
        return "web-spa"
    if (pkg_dir / "vite.config.ts").is_file() or (pkg_dir / "vite.config.js").is_file():
        return "web-spa"
    return "node-lib"


def discover_frontends(repo_root: Path, cfg: dict[str, Any]) -> list[dict[str, Any]]:
    """Discover JS/TS/Astro/SPA package directories across common repo layouts."""
    raw_fe = cfg.get("frontend")
    fe_cfg: dict[str, Any] = raw_fe if isinstance(raw_fe, dict) else {}
    cfg_mode = str(fe_cfg.get("mode") or "")
    found: list[dict[str, Any]] = []
    seen: set[str] = set()
    for rel in FRONTEND_CANDIDATES:
        pkg_dir = repo_root if rel == "." else repo_root / rel
        pkg_file = pkg_dir / "package.json"
        if not pkg_file.is_file():
            continue
        key = "." if rel == "." else rel
        if key in seen:
            continue
        seen.add(key)
        try:
            data = json.loads(pkg_file.read_text(encoding="utf-8-sig"))
            if not isinstance(data, dict):
                data = {}
        except (OSError, json.JSONDecodeError):
            data = {}
        raw_scripts = data.get("scripts")
        scripts: dict[str, Any] = raw_scripts if isinstance(raw_scripts, dict) else {}
        deps_all: dict[str, Any] = {}
        for sec in ("dependencies", "devDependencies"):
            if isinstance(data.get(sec), dict):
                deps_all.update(data[sec])
        found.append(
            {
                "dir": key,
                "mode": _classify_ui_mode(
                    pkg_dir, data, cfg_mode if rel != "." else ""
                ),
                "has_test": "test" in scripts,
                "has_lint": "lint" in scripts,
                "has_typecheck": "typecheck" in scripts or "type-check" in scripts,
                "has_build": "build" in scripts or "build:release" in scripts,
                "has_pwa": "vite-plugin-pwa" in deps_all
                or (pkg_dir / "public" / "sw-custom.js").is_file()
                or (pkg_dir / "public" / "manifest.webmanifest").is_file(),
            }
        )
    return found


def _compute_changed_domains(
    changed_files: list[str], tier: str, caps: dict[str, bool]
) -> dict[str, bool]:
    has_be = any(
        caps[k] for k in ("is_python", "is_go", "is_dotnet", "is_flutter", "is_php")
    )
    if tier == "full" or not changed_files:
        return {
            "backend": has_be,
            "frontend": caps["is_node"],
            "infra": caps["is_docker"] or caps["is_shell"] or caps["is_docs"],
            "shell": caps["is_shell"],
        }
    if any(f.startswith((".github/workflows/", "scripts/")) for f in changed_files):
        return {
            "backend": has_be,
            "frontend": caps["is_node"],
            "infra": True,
            "shell": caps["is_shell"],
        }

    fe_touched = any(
        f.startswith(
            (
                "frontend/",
                "web/",
                "admin/",
                "panel/",
                "pages-template/",
                "frontend-template/",
            )
        )
        or f.endswith(
            (
                ".ts",
                ".tsx",
                ".js",
                ".jsx",
                ".css",
                ".astro",
                ".mjs",
                "package.json",
                "package-lock.json",
            )
        )
        for f in changed_files
    )
    be_touched = any(
        f.endswith(
            (
                ".py",
                ".go",
                ".cs",
                ".csproj",
                ".sln",
                ".dart",
                ".php",
                "pyproject.toml",
                "go.mod",
                "go.sum",
                "Directory.Packages.props",
                "pubspec.yaml",
                "composer.json",
            )
        )
        or (Path(f).name.startswith("requirements") and f.endswith(".txt"))
        or f.startswith(
            ("app/", "backend/", "custom_components/", "src/", "lib/", "tests/")
        )
        for f in changed_files
    )
    shell_touched = any(
        f.endswith(".sh") or f.startswith(("tests/shell/", "tests/installer/"))
        for f in changed_files
    )
    infra_touched = shell_touched or any(
        f.startswith(("docs/", ".github/"))
        or f.endswith((".yml", ".yaml", ".md", "Dockerfile"))
        or "compose" in f
        for f in changed_files
    )
    return {
        "backend": be_touched and has_be,
        "frontend": fe_touched and caps["is_node"],
        "infra": infra_touched,
        "shell": shell_touched and caps["is_shell"],
    }


def _git_changed_files(repo_root: Path, base_ref: str) -> list[str]:
    if not base_ref:
        return []
    res = subprocess.run(
        ["git", "diff", "--name-only", base_ref, "HEAD"],
        cwd=repo_root,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        check=False,
    )
    if res.returncode != 0:
        return []
    return [
        line.strip().replace("\\", "/")
        for line in res.stdout.splitlines()
        if line.strip()
    ]

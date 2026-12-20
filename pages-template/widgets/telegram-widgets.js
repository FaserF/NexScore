(function () {
  function loadTelegramWidgets() {
    const containers = document.querySelectorAll(".telegram-widget");
    if (!containers.length) return;
    const theme = document.documentElement.getAttribute("data-faserf-theme") === "light" ? "light" : "dark";
    containers.forEach((el) => {
      const post = el.getAttribute("data-post") || "";
      if (!post) return;
      if (el.getAttribute("data-loaded") === "true" && el.getAttribute("data-faserf-theme") === theme) return;
      const script = document.createElement("script");
      script.src = "https://telegram.org/js/telegram-widget.js?22";
      script.setAttribute("data-telegram-post", post);
      script.setAttribute("data-width", "100%");
      if (theme === "dark") script.setAttribute("data-dark", "1");
      if (el.getAttribute("data-discussion")) script.setAttribute("data-discussion", "true");
      el.innerHTML = "";
      el.appendChild(script);
      el.setAttribute("data-loaded", "true");
      el.setAttribute("data-faserf-theme", theme);
    });
  }
  document.addEventListener("DOMContentLoaded", loadTelegramWidgets);
  window.addEventListener("faserf-theme-change", loadTelegramWidgets);
})();

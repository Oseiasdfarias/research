// Interactions for the home page: research diagram and current-section highlight.
(function () {
  "use strict";

  function initDiagram(root) {
    var nodes = root.querySelectorAll(".node");
    var section = root.closest("section");

    function open(node) {
      nodes.forEach(function (n) {
        var on = n === node;
        n.classList.toggle("is-active", on);
        n.setAttribute("aria-expanded", on ? "true" : "false");
        var panel = section.querySelector("#" + n.getAttribute("aria-controls"));
        if (panel) panel.hidden = !on;
      });
    }

    nodes.forEach(function (n) {
      n.addEventListener("click", function () { open(n); });
      n.addEventListener("keydown", function (e) {
        if (e.key === "Enter" || e.key === " ") { e.preventDefault(); open(n); }
      });
    });
    if (nodes.length) open(nodes[0]);

    var reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (reduce || !("IntersectionObserver" in window)) return;
    root.classList.add("anim");
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (e) {
        if (e.isIntersecting) { root.classList.add("drawn"); io.disconnect(); }
      });
    }, { threshold: 0.3 });
    io.observe(root);
  }

  function initNav() {
    var links = document.querySelectorAll(".topnav ol a");
    if (!("IntersectionObserver" in window) || !links.length) return;
    var byId = {};
    links.forEach(function (a) { byId[a.getAttribute("href").slice(1)] = a; });
    var io = new IntersectionObserver(function (entries) {
      entries.forEach(function (e) {
        if (!e.isIntersecting) return;
        links.forEach(function (a) { a.classList.remove("is-current"); });
        var a = byId[e.target.id];
        if (a) a.classList.add("is-current");
      });
    }, { rootMargin: "-45% 0px -50% 0px" });
    Object.keys(byId).forEach(function (id) {
      var el = document.getElementById(id);
      if (el) io.observe(el);
    });
  }

  document.querySelectorAll("[data-diagram]").forEach(initDiagram);
  initNav();
})();

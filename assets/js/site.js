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

  // Section menu on small screens, and the scroll-progress line under the bar.
  function initMenu() {
    var nav = document.querySelector(".topnav");
    if (!nav) return;
    var btn = nav.querySelector(".menu-btn");
    nav.classList.add("has-js");
    function setOpen(on) {
      nav.classList.toggle("is-open", on);
      btn.setAttribute("aria-expanded", on ? "true" : "false");
    }
    btn.addEventListener("click", function () { setOpen(!nav.classList.contains("is-open")); });
    nav.querySelectorAll("ol a").forEach(function (a) { a.addEventListener("click", function () { setOpen(false); }); });
    document.addEventListener("keydown", function (e) {
      if (e.key === "Escape" && nav.classList.contains("is-open")) { setOpen(false); btn.focus(); }
    });
    document.addEventListener("click", function (e) { if (!nav.contains(e.target)) setOpen(false); });

    function progress() {
      var max = document.documentElement.scrollHeight - window.innerHeight;
      nav.style.setProperty("--progress", max > 0 ? Math.min(1, window.scrollY / max).toFixed(4) : 0);
    }
    window.addEventListener("scroll", progress, { passive: true });
    window.addEventListener("resize", progress);
    progress();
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

  // Back-to-top button appears once the first screen is scrolled past.
  function initToTop() {
    var btn = document.querySelector(".totop");
    if (!btn) return;
    var foot = document.querySelector(".foot-bar");
    // Hidden on the first screen, and again once the footer (which has its own link) is in view.
    function update() {
      var past = window.scrollY > window.innerHeight * 0.8;
      var atFoot = foot && foot.getBoundingClientRect().top < window.innerHeight;
      btn.classList.toggle("is-shown", past && !atFoot);
    }
    window.addEventListener("scroll", update, { passive: true });
    btn.addEventListener("click", function (e) { e.preventDefault(); window.scrollTo({ top: 0 }); });
    update();
  }

  document.querySelectorAll("[data-diagram]").forEach(initDiagram);
  initMenu();
  initNav();
  initToTop();
})();

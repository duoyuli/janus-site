// 主题切换、语言记忆、按系统突出下载按钮、复制提示词、从链接打开常见问题、首屏拱门打开。
(function () {
  var root = document.documentElement;

  function store(key, value) {
    try { value == null ? localStorage.removeItem(key) : localStorage.setItem(key, value); } catch (e) {}
  }
  function read(key) {
    try { return localStorage.getItem(key); } catch (e) { return null; }
  }

  // 截图按主题换深浅两版：手动选了主题时改写 <source> 的 media
  var dark = matchMedia("(prefers-color-scheme: dark)");
  function applyTheme(mode) {
    if (mode === "light" || mode === "dark") root.setAttribute("data-theme", mode);
    else root.removeAttribute("data-theme");
    var media = mode === "dark" ? "all" : mode === "light" ? "not all" : "(prefers-color-scheme: dark)";
    document.querySelectorAll("source[data-dark]").forEach(function (s) { s.media = media; });
    var button = document.getElementById("theme");
    if (button) button.dataset.mode = mode || "system";
    var meta = document.querySelectorAll('meta[name="theme-color"]');
    var isDark = mode === "dark" || (!mode && dark.matches);
    meta.forEach(function (m) { m.content = isDark ? "#17130f" : "#f6f4f0"; });
  }

  document.addEventListener("DOMContentLoaded", function () {
    var mode = read("janus-theme");
    applyTheme(mode);

    document.getElementById("theme").addEventListener("click", function () {
      var order = ["system", "light", "dark"];
      var current = read("janus-theme") || "system";
      var next = order[(order.indexOf(current) + 1) % order.length];
      store("janus-theme", next === "system" ? null : next);
      applyTheme(next === "system" ? null : next);
    });
    dark.addEventListener("change", function () { applyTheme(read("janus-theme")); });

    // 点了语言就记住，之后不再按浏览器语言自动跳转
    document.querySelectorAll("a[data-lang]").forEach(function (a) {
      a.addEventListener("click", function () { store("janus-lang", a.dataset.lang); });
    });

    // 下载：没有脚本时，两个按钮都去最新版本的发布页。电脑上突出本机系统的那个，并换成最新版本里的安装包；
    // 问不到 GitHub，或那个版本还没有这个系统的包时，链接不动。iPad 自称 Mac，靠触点数认出来
    var ua = navigator.userAgent;
    var os = /Windows NT/.test(ua) ? "win" : /Macintosh/.test(ua) && navigator.maxTouchPoints < 2 ? "mac" : null;
    if (os) {
      root.dataset.os = os;
      fetch("https://api.github.com/repos/duoyuli/Janus/releases/latest")
        .then(function (r) { return r.ok ? r.json() : Promise.reject(r.status); })
        .then(function (release) {
          // 2026.12.28.1 及以前的安装包叫 Janus-<版本>.dmg 和 Janus-<版本>-setup.exe
          var kinds = { mac: /^Janus-(Installer-macOS-)?[\d.]+\.dmg$/, win: /^Janus-(Installer-Windows-[\d.]+|[\d.]+-setup)\.exe$/ };
          document.querySelectorAll("a[data-os]").forEach(function (a) {
            var file = release.assets.find(function (f) { return kinds[a.dataset.os].test(f.name); });
            if (file) a.href = file.browser_download_url;
          });
        })
        .catch(function () {});
    }

    // 复制提示词：按钮短暂显示「已复制」
    document.querySelectorAll("button[data-copy]").forEach(function (b) {
      var label = b.textContent;
      b.addEventListener("click", function () {
        var text = document.getElementById(b.dataset.copy).textContent;
        navigator.clipboard.writeText(text).then(function () {
          b.textContent = b.dataset.done;
          setTimeout(function () { b.textContent = label; }, 1600);
        });
      });
    });

    // 链接指向某个常见问题时，把它展开。项目主控一节以前的锚点是 #liaison，旧链接转到现在的
    function openTarget() {
      if (location.hash === "#liaison") return location.replace("#project-hub");
      var target = location.hash && document.getElementById(location.hash.slice(1));
      if (target && target.tagName === "DETAILS") target.open = true;
    }
    addEventListener("hashchange", openTarget);
    openTarget();

    var nav = document.querySelector(".nav");
    function onScroll() { nav.classList.toggle("scrolled", scrollY > 8); }
    addEventListener("scroll", onScroll, { passive: true });
    onScroll();

    // 截图解码好再开门，免得门后是空的
    var gate = document.getElementById("gate");
    var img = gate.querySelector("img");
    var open = function () { requestAnimationFrame(function () { gate.classList.add("open"); }); };
    var ready = img.complete ? Promise.resolve() : new Promise(function (r) { img.addEventListener("load", r); img.addEventListener("error", r); });
    Promise.race([ready.then(function () { return img.decode ? img.decode().catch(function () {}) : null; }), new Promise(function (r) { setTimeout(r, 2500); })]).then(open);
  });
})();

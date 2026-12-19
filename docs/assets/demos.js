// Converteix cada <div class="demo" data-demo="nom"> en un reproductor amb pestanyes Ubuntu / AlmaLinux.
// Sense JavaScript, o si alguna cosa falla, queda la transcripció en text que hi ha a sota.
(function () {
  "use strict";
  const base = new URL("../demos/", document.currentScript.src);
  const sistemes = [["ubuntu", "Ubuntu 26.04"], ["almalinux", "AlmaLinux 10"]];

  function munta(caixa) {
    const demo = caixa.dataset.demo;
    if (caixa.dataset.muntada || !/^[a-z0-9-]+$/.test(demo)) return;
    caixa.dataset.muntada = "1";
    const barra = document.createElement("div");
    barra.className = "demo-barra";
    const pantalla = document.createElement("div");
    let reproductor = null;

    function mostra(sistema, engega) {
      if (reproductor) reproductor.dispose();
      pantalla.textContent = "";
      for (const boto of barra.children) boto.setAttribute("aria-pressed", String(boto.dataset.sistema === sistema));
      reproductor = AsciinemaPlayer.create(new URL(`${sistema}/${demo}.cast`, base).href, pantalla, {
        autoPlay: engega, preload: true, idleTimeLimit: 2, poster: "npt:0:06",
        theme: "asciinema", fit: "width", terminalFontFamily: "ui-monospace, 'DejaVu Sans Mono', Menlo, Consolas, monospace",
      });
    }
    for (const [sistema, nom] of sistemes) {
      const boto = document.createElement("button");
      boto.type = "button";
      boto.textContent = nom;
      boto.dataset.sistema = sistema;
      boto.addEventListener("click", () => mostra(sistema, true));
      barra.append(boto);
    }
    caixa.prepend(barra, pantalla);
    mostra("ubuntu", false);
  }

  const totes = () => document.querySelectorAll(".demo[data-demo]").forEach(munta);
  // Amb navigation.instant les pàgines canvien sense recarregar: document$ avisa a cada canvi.
  if (window.document$) window.document$.subscribe(totes);
  else if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", totes);
  else totes();
})();

/**
 * Chroniva Motion Engine — Particules en apesanteur, scroll-reveal & spotlight 3D.
 */
(function () {
  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  // 1. Champ de particules interactif (style Antigravity adapté aux couleurs Chroniva)
  function initParticleField() {
    const canvas = document.getElementById("chroniva-particles");
    if (!canvas || reducedMotion) return;
    const ctx = canvas.getContext("2d");
    const parent = canvas.parentElement;

    let w = 0;
    let h = 0;
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    const colors = ["#0EA5E9", "#3B82F6", "#8B5CF6", "#93C5FD", "#C4B5FD"];
    const mouse = { x: -9999, y: -9999, active: false };

    function resize() {
      w = parent.clientWidth;
      h = parent.clientHeight;
      canvas.width = Math.floor(w * dpr);
      canvas.height = Math.floor(h * dpr);
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    }
    resize();
    window.addEventListener("resize", resize);

    const count = Math.min(72, Math.max(36, Math.floor((w * h) / 18000)));
    const particles = Array.from({ length: count }, () => ({
      x: Math.random() * w,
      y: Math.random() * h,
      vx: (Math.random() - 0.5) * 0.45,
      vy: (Math.random() - 0.5) * 0.45 - 0.12, // légère dérive anti-gravité vers le haut
      r: Math.random() * 2.2 + 1.1,
      color: colors[Math.floor(Math.random() * colors.length)],
      alpha: Math.random() * 0.55 + 0.3
    }));

    parent.addEventListener("mousemove", (e) => {
      const rect = parent.getBoundingClientRect();
      mouse.x = e.clientX - rect.left;
      mouse.y = e.clientY - rect.top;
      mouse.active = true;
    });
    parent.addEventListener("mouseleave", () => {
      mouse.active = false;
    });

    function tick() {
      ctx.clearRect(0, 0, w, h);

      for (let i = 0; i < particles.length; i++) {
        const p = particles[i];

        // Répulsion douce façon apesanteur autour du curseur
        if (mouse.active) {
          const dx = p.x - mouse.x;
          const dy = p.y - mouse.y;
          const dist = Math.hypot(dx, dy);
          if (dist < 130 && dist > 0.1) {
            const force = (130 - dist) / 130;
            p.vx += (dx / dist) * force * 0.16;
            p.vy += (dy / dist) * force * 0.16;
          }
        }

        // Amortissement fluide
        p.vx *= 0.985;
        p.vy = p.vy * 0.985 - 0.002;
        p.x += p.vx;
        p.y += p.vy;

        // Boucle douce aux bords
        if (p.x < -10) p.x = w + 10;
        if (p.x > w + 10) p.x = -10;
        if (p.y < -10) p.y = h + 10;
        if (p.y > h + 10) p.y = -10;

        // Lignes de constellation entre particules proches
        for (let j = i + 1; j < particles.length; j++) {
          const q = particles[j];
          const d = Math.hypot(p.x - q.x, p.y - q.y);
          if (d < 115) {
            ctx.beginPath();
            ctx.strokeStyle = `rgba(147, 197, 253, ${(1 - d / 115) * 0.16})`;
            ctx.lineWidth = 1;
            ctx.moveTo(p.x, p.y);
            ctx.lineTo(q.x, q.y);
            ctx.stroke();
          }
        }

        ctx.beginPath();
        ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2);
        ctx.fillStyle = p.color;
        ctx.globalAlpha = p.alpha;
        ctx.fill();
        ctx.globalAlpha = 1;
      }

      requestAnimationFrame(tick);
    }
    requestAnimationFrame(tick);
  }

  // 2. Scroll-Reveal en cascade
  function initReveal() {
    const items = document.querySelectorAll(".reveal");
    if (!items.length) return;
    if (reducedMotion || !("IntersectionObserver" in window)) {
      items.forEach((el) => el.classList.add("is-visible"));
      return;
    }
    const io = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            const delay = entry.target.getAttribute("data-delay") || "0";
            entry.target.style.transitionDelay = `${delay}ms`;
            entry.target.classList.add("is-visible");
            io.unobserve(entry.target);
          }
        });
      },
      { threshold: 0.12, rootMargin: "0px 0px -30px 0px" }
    );
    items.forEach((el) => io.observe(el));
  }

  // 3. Spotlight curseur sur cartes + légère inclinaison 3D sur l'aperçu Hero
  function initPointerEffects() {
    if (reducedMotion) return;
    document.querySelectorAll(".spotlight-card").forEach((card) => {
      card.addEventListener("mousemove", (e) => {
        const r = card.getBoundingClientRect();
        card.style.setProperty("--mx", `${e.clientX - r.left}px`);
        card.style.setProperty("--my", `${e.clientY - r.top}px`);
      });
    });

    const preview = document.querySelector(".tilt-preview");
    if (preview) {
      preview.addEventListener("mousemove", (e) => {
        const r = preview.getBoundingClientRect();
        const x = (e.clientX - r.left) / r.width - 0.5;
        const y = (e.clientY - r.top) / r.height - 0.5;
        preview.style.transform = `perspective(1200px) rotateX(${(-y * 4.5).toFixed(2)}deg) rotateY(${(x * 4.5).toFixed(2)}deg) translateY(-2px)`;
      });
      preview.addEventListener("mouseleave", () => {
        preview.style.transform = "perspective(1200px) rotateX(0deg) rotateY(0deg)";
      });
    }
  }

  document.addEventListener("DOMContentLoaded", () => {
    initParticleField();
    initReveal();
    initPointerEffects();
  });
})();

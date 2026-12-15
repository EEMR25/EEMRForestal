/* ==========================================================================
   EEMR Forestal — Bilingual ES/EN Engine, Mobile Nav & Lightbox
   ========================================================================== */
(function () {
  const STORAGE_KEY = 'eemr_lang';

  function getInitialLang() {
    try {
      const saved = localStorage.getItem(STORAGE_KEY);
      if (saved === 'es' || saved === 'en') return saved;
    } catch (e) {}
    const browser = (navigator.language || 'en').toLowerCase();
    return browser.startsWith('es') ? 'es' : 'en';
  }

  function applyLang(lang) {
    document.documentElement.lang = lang;
    try {
      localStorage.setItem(STORAGE_KEY, lang);
    } catch (e) {}

    // Update elements with data-en / data-es (HTML supported)
    document.querySelectorAll('[data-en][data-es]').forEach((el) => {
      const value = el.getAttribute(`data-${lang}`);
      if (value !== null) {
        el.innerHTML = value;
      }
    });

    // Update page <title> if configured on body
    const titleVal = document.body.getAttribute(`data-title-${lang}`);
    if (titleVal) document.title = titleVal;

    // Update ES / EN toggle buttons
    document.querySelectorAll('.lang-btn').forEach((btn) => {
      const isMatch = btn.getAttribute('data-set-lang') === lang;
      btn.classList.toggle('active', isMatch);
      btn.setAttribute('aria-pressed', String(isMatch));
    });
  }

  function initLangToggle() {
    document.querySelectorAll('.lang-btn').forEach((btn) => {
      btn.addEventListener('click', () => {
        const target = btn.getAttribute('data-set-lang');
        if (target === 'es' || target === 'en') {
          applyLang(target);
        }
      });
    });
    applyLang(getInitialLang());
  }

  function initMobileMenu() {
    const toggle = document.getElementById('menuToggle');
    const nav = document.getElementById('navLinks');
    if (!toggle || !nav) return;
    toggle.addEventListener('click', () => {
      const open = nav.classList.toggle('open');
      toggle.setAttribute('aria-expanded', String(open));
    });
  }

  function initLightbox() {
    const tiles = document.querySelectorAll('.photo-tile');
    if (!tiles.length) return;

    let box = document.getElementById('lightbox');
    if (!box) {
      box = document.createElement('div');
      box.id = 'lightbox';
      box.className = 'lightbox';
      box.innerHTML = `
        <button class="lightbox-close" aria-label="Close">&times;</button>
        <img id="lightboxImg" src="" alt="">
        <div id="lightboxCaption" class="lightbox-caption"></div>
      `;
      document.body.appendChild(box);
    }

    const lbImg = box.querySelector('#lightboxImg');
    const lbCap = box.querySelector('#lightboxCaption');
    const lbClose = box.querySelector('.lightbox-close');

    const close = () => box.classList.remove('active');

    tiles.forEach((tile) => {
      tile.addEventListener('click', () => {
        const img = tile.querySelector('img');
        if (!img) return;
        const cap = tile.querySelector('.photo-caption');
        lbImg.src = img.src;
        lbImg.alt = img.alt || '';
        lbCap.textContent = cap ? cap.textContent.trim() : '';
        box.classList.add('active');
      });
    });

    lbClose.addEventListener('click', close);
    box.addEventListener('click', (e) => {
      if (e.target === box) close();
    });
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape') close();
    });
  }

  document.addEventListener('DOMContentLoaded', () => {
    initLangToggle();
    initMobileMenu();
    initLightbox();
  });
})();

/* ==========================================================================
   EEMR Forestal — Bilingual ES/EN Engine, Mobile Nav & Swipeable Lightbox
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
    const header = document.querySelector('.site-header');
    if (!toggle || !nav) return;

    const setMenuState = (open) => {
      nav.classList.toggle('open', open);
      toggle.setAttribute('aria-expanded', String(open));
      toggle.textContent = open ? '✕' : '☰';
    };

    toggle.addEventListener('click', (e) => {
      e.stopPropagation();
      setMenuState(!nav.classList.contains('open'));
    });

    nav.querySelectorAll('a').forEach((link) => {
      link.addEventListener('click', () => setMenuState(false));
    });

    document.addEventListener('click', (e) => {
      if (!nav.classList.contains('open')) return;
      if (header && !header.contains(e.target)) {
        setMenuState(false);
      }
    });

    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape' && nav.classList.contains('open')) {
        setMenuState(false);
      }
    });

    window.addEventListener('resize', () => {
      if (window.innerWidth > 1080 && nav.classList.contains('open')) {
        setMenuState(false);
      }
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
      box.setAttribute('role', 'dialog');
      box.setAttribute('aria-modal', 'true');
      box.innerHTML = `
        <span id="lightboxCounter" class="lightbox-counter"></span>
        <button type="button" class="lightbox-close" aria-label="Close">&times;</button>
        <button type="button" class="lightbox-nav lightbox-prev" aria-label="Previous">&#8249;</button>
        <div class="lightbox-stage">
          <img id="lightboxImg" src="" alt="">
        </div>
        <button type="button" class="lightbox-nav lightbox-next" aria-label="Next">&#8250;</button>
        <div id="lightboxCaption" class="lightbox-caption"></div>
      `;
      document.body.appendChild(box);
    }

    const lbImg = box.querySelector('#lightboxImg');
    const lbCap = box.querySelector('#lightboxCaption');
    const lbCounter = box.querySelector('#lightboxCounter');
    const lbClose = box.querySelector('.lightbox-close');
    const lbPrev = box.querySelector('.lightbox-prev');
    const lbNext = box.querySelector('.lightbox-next');

    let currentGroup = [];
    let currentIndex = 0;

    const renderCurrent = () => {
      const tile = currentGroup[currentIndex];
      if (!tile) return;
      const img = tile.querySelector('img');
      if (!img) return;
      const cap = tile.querySelector('.photo-caption');
      lbImg.src = img.src;
      lbImg.alt = img.alt || '';
      lbCap.textContent = cap ? cap.textContent.trim() : '';
      const hasMultiple = currentGroup.length > 1;
      lbCounter.textContent = hasMultiple ? `${currentIndex + 1} / ${currentGroup.length}` : '';
      lbCounter.style.display = hasMultiple ? 'inline-block' : 'none';
      lbPrev.classList.toggle('hidden', !hasMultiple);
      lbNext.classList.toggle('hidden', !hasMultiple);
    };

    const open = (group, index) => {
      currentGroup = group;
      currentIndex = index;
      renderCurrent();
      box.classList.add('active');
      document.body.style.overflow = 'hidden';
    };

    const close = () => {
      box.classList.remove('active');
      document.body.style.overflow = '';
    };

    const step = (delta) => {
      if (currentGroup.length <= 1) return;
      currentIndex = (currentIndex + delta + currentGroup.length) % currentGroup.length;
      renderCurrent();
    };

    tiles.forEach((tile) => {
      tile.addEventListener('click', () => {
        const parentGrid = tile.closest('.photo-grid');
        const group = parentGrid
          ? Array.from(parentGrid.querySelectorAll('.photo-tile'))
          : [tile];
        const idx = Math.max(0, group.indexOf(tile));
        open(group, idx);
      });
    });

    lbClose.addEventListener('click', close);
    lbPrev.addEventListener('click', (e) => {
      e.stopPropagation();
      step(-1);
    });
    lbNext.addEventListener('click', (e) => {
      e.stopPropagation();
      step(1);
    });

    box.addEventListener('click', (e) => {
      if (e.target === box || e.target.classList.contains('lightbox-stage')) {
        close();
      }
    });

    document.addEventListener('keydown', (e) => {
      if (!box.classList.contains('active')) return;
      if (e.key === 'Escape') close();
      if (e.key === 'ArrowLeft') step(-1);
      if (e.key === 'ArrowRight') step(1);
    });

    // Touch swipe support for mobile galleries
    let touchStartX = 0;
    let touchStartY = 0;
    box.addEventListener('touchstart', (e) => {
      if (e.touches.length !== 1) return;
      touchStartX = e.touches[0].clientX;
      touchStartY = e.touches[0].clientY;
    }, { passive: true });

    box.addEventListener('touchend', (e) => {
      if (!box.classList.contains('active') || !e.changedTouches.length) return;
      const dx = e.changedTouches[0].clientX - touchStartX;
      const dy = e.changedTouches[0].clientY - touchStartY;
      if (Math.abs(dx) > 45 && Math.abs(dx) > Math.abs(dy)) {
        step(dx < 0 ? 1 : -1);
      }
    }, { passive: true });
  }

  document.addEventListener('DOMContentLoaded', () => {
    initLangToggle();
    initMobileMenu();
    initLightbox();
  });
})();

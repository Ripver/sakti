// Documentation pages: code colouring, copy buttons, heading links, contents, search, the mobile menu and motion.
(function () {
  'use strict';

  var H = window.SaktiHighlight;
  var I18N = window.SAKTI_I18N || { copy: 'Copy', copied: 'Copied' };
  var body = document.body;
  var lang = body.dataset.lang || 'id';
  var base = body.dataset.base || '';
  var hasGsap = typeof window.gsap !== 'undefined';
  var motion = hasGsap && !window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var article = document.querySelector('.article');

  // ------------------------------------------------------------------------------------------- code blocks

  var OUTPUT = { keluaran: true, output: true };
  article.querySelectorAll('pre > code').forEach(function (codeEl) {
    var pre = codeEl.parentNode;
    var kind = (codeEl.className.match(/language-([\w-]+)/) || [])[1] || 'text';
    var text = codeEl.textContent.replace(/\n$/, '');
    if (OUTPUT[kind]) {
      pre.classList.add('is-output');
      // Mark an output block that directly follows its program, so the two read as one unit.
      var prevEl = pre.previousElementSibling;
      if (prevEl && prevEl.classList.contains('is-code')) prevEl.classList.add('has-output');
      return;
    }
    pre.classList.add('is-code');
    if (kind === 'sakti' || kind === 'sakti-device') {
      codeEl.innerHTML = H.code(text);
      if (kind === 'sakti-device') pre.dataset.label = 'device';
    }
    var button = document.createElement('button');
    button.type = 'button';
    button.className = 'copy';
    button.textContent = I18N.copy;
    button.addEventListener('click', function () {
      var done = function () {
        button.textContent = I18N.copied;
        button.classList.add('is-done');
        setTimeout(function () { button.textContent = I18N.copy; button.classList.remove('is-done'); }, 1400);
      };
      if (navigator.clipboard) navigator.clipboard.writeText(text).then(done, function () {});
    });
    pre.appendChild(button);
  });

  // Wide tables scroll inside their own box on narrow screens.
  article.querySelectorAll('table').forEach(function (table) {
    var wrap = document.createElement('div');
    wrap.className = 'table-wrap';
    table.parentNode.insertBefore(wrap, table);
    wrap.appendChild(table);
  });

  // --------------------------------------------------------------------------------- headings and contents

  var headings = Array.prototype.slice.call(article.querySelectorAll('h2[id], h3[id]'));
  var toc = document.getElementById('toc');
  headings.forEach(function (h) {
    var a = document.createElement('a');
    a.className = 'anchor';
    a.href = '#' + h.id;
    a.setAttribute('aria-hidden', 'true');
    a.textContent = '#';
    h.appendChild(a);
    var li = document.createElement('li');
    li.className = h.tagName === 'H3' ? 'toc-sub' : '';
    var link = document.createElement('a');
    link.href = '#' + h.id;
    link.textContent = h.firstChild.textContent;
    li.appendChild(link);
    toc.appendChild(li);
  });
  if (headings.length < 2) document.querySelector('.toc').classList.add('is-empty');

  // Highlight the section being read.
  if ('IntersectionObserver' in window && headings.length) {
    var links = toc.querySelectorAll('a');
    var visible = {};
    var observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (e) { visible[e.target.id] = e.isIntersecting; });
      var current = null;
      for (var i = 0; i < headings.length; i++) {
        if (visible[headings[i].id]) { current = headings[i].id; break; }
      }
      if (!current) return;
      links.forEach(function (l) { l.classList.toggle('is-active', l.getAttribute('href') === '#' + current); });
    }, { rootMargin: '0px 0px -70% 0px' });
    headings.forEach(function (h) { observer.observe(h); });
  }

  // Search results link with a simple slug; find the heading when it does not match the generated id exactly.
  function slug(s) {
    return s.toLowerCase().normalize('NFKD').replace(/[^\w\s-]/g, '').trim().replace(/\s+/g, '-');
  }
  if (location.hash && !document.getElementById(decodeURIComponent(location.hash.slice(1)))) {
    var want = decodeURIComponent(location.hash.slice(1)).replace(/-+/g, '-');
    var match = headings.filter(function (h) { return slug(h.firstChild.textContent).replace(/-+/g, '-') === want; })[0];
    if (match) match.scrollIntoView();
  }

  // --------------------------------------------------------------------------------------------- mobile menu

  var menuBtn = document.getElementById('menu-btn');
  var sidebar = document.getElementById('sidebar');
  var scrim = document.getElementById('scrim');
  function setMenu(open) {
    body.classList.toggle('menu-open', open);
    menuBtn.setAttribute('aria-expanded', open ? 'true' : 'false');
    scrim.hidden = !open;
    if (motion) {
      if (open) {
        gsap.fromTo(sidebar, { x: -24, opacity: 0 }, { x: 0, opacity: 1, duration: 0.3, ease: 'power3.out' });
        gsap.fromTo(scrim, { opacity: 0 }, { opacity: 1, duration: 0.25 });
      }
    }
  }
  if (menuBtn) {
    menuBtn.addEventListener('click', function () { setMenu(!body.classList.contains('menu-open')); });
    scrim.addEventListener('click', function () { setMenu(false); });
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape') setMenu(false); });
  }

  // Sections with sub-pages open and close.
  document.querySelectorAll('.side-nav li.has-items > a').forEach(function (a) {
    var toggle = document.createElement('button');
    toggle.type = 'button';
    toggle.className = 'side-toggle';
    toggle.setAttribute('aria-label', a.textContent);
    toggle.setAttribute('aria-expanded', a.parentNode.classList.contains('is-open') ? 'true' : 'false');
    toggle.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 6l6 6-6 6"/></svg>';
    a.after(toggle);
    toggle.addEventListener('click', function () {
      var li = a.parentNode;
      var open = !li.classList.contains('is-open');
      li.classList.toggle('is-open', open);
      toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
      var list = li.querySelector('ul');
      if (motion && open) gsap.from(list.children, { opacity: 0, x: -6, duration: 0.25, stagger: 0.02, ease: 'power2.out' });
      placeMarker(false);
    });
  });

  // The marker beside the current page in the sidebar.
  var marker = document.querySelector('.side-marker');
  function placeMarker(animate) {
    var current = document.querySelector('.side-nav a[aria-current="page"]');
    if (!current || !current.offsetParent) { marker.style.opacity = 0; return; }
    var nav = document.querySelector('.side-nav');
    var top = current.getBoundingClientRect().top - nav.getBoundingClientRect().top;
    var props = { y: top, height: current.offsetHeight, opacity: 1 };
    if (motion && animate) gsap.fromTo(marker, { y: top, height: 0, opacity: 1 }, { height: current.offsetHeight, duration: 0.5, ease: 'power3.out', delay: 0.15 });
    else if (hasGsap) gsap.set(marker, props);
    else { marker.style.transform = 'translateY(' + top + 'px)'; marker.style.height = current.offsetHeight + 'px'; marker.style.opacity = 1; }
  }
  placeMarker(true);
  window.addEventListener('resize', function () { placeMarker(false); });

  // ------------------------------------------------------------------------------------------------- search

  var input = document.getElementById('search-input');
  var results = document.getElementById('search-results');
  var index = null;
  var selected = -1;

  function loadIndex() {
    if (index) return Promise.resolve(index);
    return fetch(base + '/search.json').then(function (r) { return r.json(); }).then(function (all) {
      index = all.filter(function (e) { return e.lang === lang; });
      index.forEach(function (e) { e.hay = (e.title + ' ' + e.section + ' ' + e.text).toLowerCase(); });
      return index;
    });
  }

  function snippet(text, q) {
    var i = text.toLowerCase().indexOf(q);
    if (i < 0) return H.esc(text.slice(0, 110));
    var start = Math.max(0, i - 40);
    var part = text.slice(start, start + 120);
    var j = i - start;
    return (start ? '… ' : '') + H.esc(part.slice(0, j)) + '<mark>' + H.esc(part.slice(j, j + q.length)) + '</mark>' + H.esc(part.slice(j + q.length));
  }

  function render(q) {
    q = q.trim().toLowerCase();
    selected = -1;
    if (!q) { results.hidden = true; results.innerHTML = ''; return; }
    var words = q.split(/\s+/);
    var hits = index.filter(function (e) { return words.every(function (w) { return e.hay.indexOf(w) >= 0; }); })
      .map(function (e) {
        var score = (e.section.toLowerCase().indexOf(q) >= 0 ? 4 : 0) + (e.title.toLowerCase().indexOf(q) >= 0 ? 3 : 0);
        return { e: e, score: score };
      })
      .sort(function (a, b) { return b.score - a.score; })
      .slice(0, 8);
    if (!hits.length) {
      results.innerHTML = '<li class="search-empty">' + H.esc(results.dataset.empty) + '</li>';
    } else {
      results.innerHTML = hits.map(function (h) {
        var e = h.e;
        var href = base + e.url + (e.anchor ? '#' + e.anchor : '');
        return '<li><a href="' + href + '"><span class="search-where">' + H.esc(e.title) + (e.section ? ' › ' + H.esc(e.section) : '') +
          '</span><span class="search-text">' + snippet(e.text, words[0]) + '</span></a></li>';
      }).join('');
    }
    results.hidden = false;
    if (motion) gsap.from(results.children, { opacity: 0, y: 4, duration: 0.2, stagger: 0.02 });
  }

  input.addEventListener('focus', loadIndex);
  input.addEventListener('input', function () { loadIndex().then(function () { render(input.value); }); });
  input.addEventListener('keydown', function (e) {
    var items = results.querySelectorAll('a');
    if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
      e.preventDefault();
      if (!items.length) return;
      selected = (selected + (e.key === 'ArrowDown' ? 1 : items.length - 1)) % items.length;
      items.forEach(function (a, i) { a.classList.toggle('is-selected', i === selected); });
    } else if (e.key === 'Enter' && items.length) {
      location.href = items[Math.max(0, selected)].href;
    } else if (e.key === 'Escape') {
      input.value = ''; render(''); input.blur();
    }
  });
  document.addEventListener('keydown', function (e) {
    if (e.key === '/' && document.activeElement !== input && !/INPUT|TEXTAREA|SELECT/.test(document.activeElement.tagName)) {
      e.preventDefault();
      if (window.innerWidth <= 900 && !body.classList.contains('menu-open')) setMenu(true);
      input.focus();
    }
  });
  document.addEventListener('click', function (e) {
    if (!e.target.closest('.search')) results.hidden = true;
  });

  // ------------------------------------------------------------------------------------------------- motion

  if (motion) {
    var first = Array.prototype.slice.call(article.children, 0, 6);
    gsap.from(first, { y: 14, opacity: 0, duration: 0.55, stagger: 0.05, ease: 'power3.out', clearProps: 'transform,opacity' });
    gsap.from('.toc li', { opacity: 0, x: 8, duration: 0.4, stagger: 0.03, delay: 0.2, ease: 'power2.out', clearProps: 'all' });
    if (typeof window.ScrollTrigger !== 'undefined') {
      gsap.registerPlugin(ScrollTrigger);
      Array.prototype.slice.call(article.children, 6).forEach(function (el) {
        if (el.getBoundingClientRect().top < window.innerHeight) return;
        gsap.from(el, {
          y: 16, opacity: 0, duration: 0.5, ease: 'power2.out', clearProps: 'transform,opacity',
          scrollTrigger: { trigger: el, start: 'top 92%', once: true }
        });
      });
    }
    // A copy button gives a small nod when it works.
    article.addEventListener('click', function (e) {
      var b = e.target.closest('.copy');
      if (b) gsap.fromTo(b, { scale: 0.9 }, { scale: 1, duration: 0.35, ease: 'back.out(3)' });
    });
  }
})();

// Sakti landing page: live demos run by the real interpreter (sakti.js), motion by GSAP.
// Everything works without GSAP; it only adds the motion.
(function () {
  'use strict';

  var hasGsap = typeof window.gsap !== 'undefined';
  var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var motion = hasGsap && !reduce;
  var hasSakti = typeof window.saktiRun === 'function';

  // ------------------------------------------------------------------------------------------- highlighting

  var KEYWORDS = ('jika if elif else selain itu atau selama while untuk for dalam in dari from sampai ke to langkah step ' +
    'ulangi repeat kali times berhenti break lanjut continue lewati pass fungsi function def kembalikan return kelas class ' +
    'ini this induk super coba try tangkap catch akhirnya finally lempar throw pilih match kasus case lainnya default ' +
    'benar true salah false kosong none null dan and or bukan not tetap const simpan var global pastikan assert mod xor ' +
    'keadaan states jadi become saat when diklik clicked sambung connect gambar image ikut follows state').split(' ');
  var KW = {};
  KEYWORDS.forEach(function (k) { KW[k] = true; });

  function esc(s) {
    return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  }

  // One line of Sakti to HTML: comments, strings, numbers (with units) and keywords.
  function highlightLine(line) {
    var out = '';
    var re = /(#.*$)|("(?:[^"\\]|\\.)*")|(\b0[xb][0-9a-fA-F_]+\b|\b\d[\d_]*(?:\.\d+)?(?:\s?(?:[kMmµu]?(?:A|V|W|Ω|Hz|s)\b))?)|([A-Za-z_À-ɏ][\wÀ-ɏ]*)/g;
    var last = 0, m;
    while ((m = re.exec(line))) {
      out += esc(line.slice(last, m.index));
      if (m[1]) out += '<span class="com">' + esc(m[1]) + '</span>';
      else if (m[2]) out += '<span class="str">' + esc(m[2]) + '</span>';
      else if (m[3]) out += '<span class="num">' + esc(m[3]) + '</span>';
      else out += KW[m[4]] ? '<span class="kw">' + m[4] + '</span>' : esc(m[4]);
      last = re.lastIndex;
    }
    return out + esc(line.slice(last));
  }

  function highlight(code) {
    return code.split('\n').map(function (l) {
      return '<span class="line">' + (highlightLine(l) || ' ') + '</span>';
    }).join('');
  }

  function run(code) {
    if (!hasSakti) return { output: [], error: 'Interpreter Sakti tidak termuat.' };
    return JSON.parse(window.saktiRun(code));
  }

  // ---------------------------------------------------------------------------------------------- hero

  function hero() {
    if (!motion) return;
    var paths = document.querySelectorAll('.hero-mark .draw');
    var tl = gsap.timeline({ defaults: { ease: 'power3.out' } });
    paths.forEach(function (p) {
      var len = p.getTotalLength();
      gsap.set(p, { strokeDasharray: len, strokeDashoffset: len });
    });
    tl.from('.eyebrow', { y: 8, opacity: 0, duration: 0.5 })
      .from('.hero-title span', { yPercent: 60, opacity: 0, duration: 0.7, stagger: 0.06 }, '-=0.25')
      .to(paths, { strokeDashoffset: 0, duration: 1.3, stagger: 0.18, ease: 'power2.inOut' }, 0.15)
      .from('.lead, .actions, .meta', { y: 12, opacity: 0, duration: 0.6, stagger: 0.08 }, '-=0.9');
  }

  // ------------------------------------------------------------------------------- 01: two languages

  // ⟦a|b⟧ is a word that differs between the Indonesian (a) and English (b) version.
  var BILINGUAL = [
    '⟦fungsi|function⟧ ⟦daya|power⟧(v, i):',
    '    ⟦kembalikan|return⟧ v * i',
    '',
    '⟦untuk|for⟧ ⟦beban|load⟧ ⟦dalam|in⟧ [2 A, 5 A, 12 A]:',
    '    p = ⟦daya|power⟧(230 V, ⟦beban|load⟧)',
    '    ⟦jika|if⟧ p > 2 kW:',
    '        ⟦tulis|print⟧("{⟦beban|load⟧}: ⟦terlalu besar|too much⟧ ({p})")',
    '    ⟦selain itu|else⟧:',
    '        ⟦tulis|print⟧("{⟦beban|load⟧}: ⟦aman|fine⟧ ({p})")'
  ];

  function bilingualSource(lang) {
    var i = lang === 'en' ? 2 : 1;
    return BILINGUAL.map(function (l) {
      return l.replace(/⟦([^|⟧]*)\|([^⟧]*)⟧/g, function (_, a, b) { return i === 1 ? a : b; });
    }).join('\n');
  }

  function bilingualHtml(lang) {
    var i = lang === 'en' ? 2 : 1;
    return BILINGUAL.map(function (l) {
      // Highlight the plain line, then wrap the swappable words so they can be animated.
      var parts = l.split(/(⟦[^⟧]*⟧)/);
      var html = parts.map(function (part) {
        var m = /^⟦([^|⟧]*)\|([^⟧]*)⟧$/.exec(part);
        if (!m) return null;
        var word = m[i];
        var isKw = KW[word.split(' ')[0]];
        return '<span class="swap' + (isKw ? ' kw' : '') + '">' + esc(word) + '</span>';
      });
      // Highlight the line with a private-use character standing in for each swappable word, then put the words back.
      var plain = parts.map(function (part, k) { return html[k] === null ? part : String.fromCharCode(0xE000 + k); }).join('');
      var lit = highlightLine(plain).replace(/[-]/g, function (c) { return html[c.charCodeAt(0) - 0xE000]; });
      return '<span class="line">' + (lit || ' ') + '</span>';
    }).join('') + '<span class="line"> </span><span class="line com" id="lang-out"></span>';
  }

  function languages() {
    var pre = document.getElementById('lang-code');
    var buttons = document.querySelectorAll('.seg-btn');
    var current = 'id';

    function showOutput(lang) {
      var r = run(bilingualSource(lang));
      var out = document.getElementById('lang-out');
      out.textContent = '# ' + (r.error || r.output.join('  ·  '));
    }

    function render(lang) {
      pre.innerHTML = bilingualHtml(lang);
      showOutput(lang);
    }

    function swapTo(lang) {
      if (lang === current) return;
      current = lang;
      buttons.forEach(function (b) {
        var on = b.dataset.lang === lang;
        b.classList.toggle('is-on', on);
        b.setAttribute('aria-pressed', on ? 'true' : 'false');
      });
      if (!motion) { render(lang); return; }
      var old = pre.querySelectorAll('.swap, #lang-out');
      gsap.to(old, {
        y: -6, opacity: 0, duration: 0.18, stagger: 0.012, ease: 'power1.in',
        onComplete: function () {
          render(lang);
          gsap.from(pre.querySelectorAll('.swap, #lang-out'), { y: 6, opacity: 0, duration: 0.3, stagger: 0.015, ease: 'power2.out' });
        }
      });
    }

    buttons.forEach(function (b) {
      b.addEventListener('click', function () { swapTo(b.dataset.lang); });
    });
    render('id');
  }

  // ----------------------------------------------------------------------------------------- 02: units

  function units() {
    var iv = document.getElementById('u-i'), iu = document.getElementById('u-iu');
    var rv = document.getElementById('u-r'), ru = document.getElementById('u-ru');
    var codeEl = document.getElementById('u-code'), out = document.getElementById('u-out');
    var err = document.getElementById('u-err');
    var shown = { value: 47 };

    function source() {
      var i = (iv.value || '0') + ' ' + iu.value, r = (rv.value || '0') + ' ' + ru.value;
      return 'I = ' + i + '\nR = ' + r + '\ntulis(I * R)';
    }

    function update() {
      var code = source();
      codeEl.innerHTML = highlight(code);
      err.hidden = true;
      var r = run(code);
      var text = r.error ? r.error : r.output[0] || '';
      var m = /^(-?[\d.]+)\s*(.*)$/.exec(text);
      if (!m || r.error || !motion) { out.textContent = text; return; }
      var target = parseFloat(m[1]), unit = m[2];
      var decimals = (m[1].split('.')[1] || '').length;
      gsap.to(shown, {
        value: target, duration: 0.45, ease: 'power2.out', overwrite: true,
        onUpdate: function () { out.textContent = shown.value.toFixed(decimals) + ' ' + unit; },
        onComplete: function () { out.textContent = text; }
      });
      // A new prefix (mV → V) restarts the count from the new figure's scale.
      if (unit !== out.dataset.unit) { shown.value = target * 0.6; out.dataset.unit = unit; }
    }

    [iv, rv].forEach(function (el) { el.addEventListener('input', update); });
    [iu, ru].forEach(function (el) { el.addEventListener('change', update); });
    out.dataset.unit = 'V';

    document.getElementById('u-wrong').addEventListener('click', function () {
      var code = 'I = ' + (iv.value || '0') + ' ' + iu.value + '\nV = 5 V\ntulis(I + V)';
      codeEl.innerHTML = highlight(code);
      var r = run(code);
      err.textContent = r.error || r.output.join('\n');
      err.hidden = false;
      out.textContent = '?';
      if (motion) {
        gsap.fromTo(err, { x: -6 }, { x: 0, duration: 0.4, ease: 'elastic.out(1, 0.35)' });
        var line = codeEl.querySelectorAll('.line')[2];
        if (line) { line.classList.add('hot'); }
      }
    });
    update();
  }

  // ---------------------------------------------------------------------------------------- 03: device

  var MCB = [
    '# MCB 10 A: trip seketika saat hubung singkat,',
    '# dan pelan saat beban lebih',
    'keadaan: mati, nyala, trip',
    'tetap RATING = 10 A',
    'simpan panas = 0',
    '',
    'saat diklik:',
    '    jika nyala: jadi mati',
    '    selain itu:',
    '        jadi nyala',
    '        panas = 0',
    '',
    'sambung 1 ke 2 saat nyala',
    'I = arus 1-2',
    '',
    'jika I > 5 * RATING:',
    '    jadi trip',
    'panas = batasi(panas + ((I / RATING) ^ 2 - 1) * nilai(dt), 0, 100)',
    'jika panas > 30:',
    '    jadi trip',
    '',
    'gambar ikut keadaan'
  ].join('\n');

  function device() {
    var pre = document.getElementById('mcb-code');
    pre.innerHTML = highlight(MCB);
    var lines = pre.querySelectorAll('.line');
    var stateEl = document.getElementById('mcb-state');
    var amps = document.getElementById('mcb-amps'), ampsOut = document.getElementById('mcb-amps-out');
    var heat = document.getElementById('mcb-heat'), note = document.getElementById('mcb-note');
    var blade = document.querySelector('.contact .blade');
    var button = document.getElementById('mcb-click');
    if (!hasSakti) { note.textContent = 'Interpreter Sakti tidak termuat, jadi simulasinya tidak berjalan.'; button.disabled = true; return; }

    var id = JSON.parse(window.saktiDeviceNew(MCB)).id;
    var last = null, connected = null;

    function flash(indexes) {
      indexes.forEach(function (i) {
        var l = lines[i];
        if (!l) return;
        l.classList.add('hot');
        setTimeout(function () { l.classList.remove('hot'); }, 900);
      });
    }

    function setBlade(closed) {
      if (closed === connected) return;
      connected = closed;
      var angle = closed ? 0 : -28;
      if (motion) gsap.to(blade, { rotation: angle, svgOrigin: '70 30', duration: 0.35, ease: closed ? 'power3.out' : 'back.out(2)' });
      else blade.setAttribute('transform', 'rotate(' + angle + ' 70 30)');
    }

    function show(s) {
      if (s.error) { note.textContent = s.error; return; }
      if (s.state !== last) {
        if (last !== null) {
          if (s.state === 'trip') {
            flash(s.vars && s.vars.panas > 30 ? [18, 19] : [15, 16]);
            note.textContent = s.vars && s.vars.panas > 30
              ? 'Trip termal: bimetal terlalu panas. Klik untuk menyalakan lagi.'
              : 'Trip magnetik: arus lebih dari 5 kali rating. Klik untuk menyalakan lagi.';
          } else {
            note.textContent = 'Di atas 10 A, panas naik pelan sampai trip. Di atas 50 A, trip seketika.';
          }
          if (motion) gsap.fromTo(stateEl, { scale: 0.86 }, { scale: 1, duration: 0.45, ease: 'back.out(3)' });
        }
        last = s.state;
        stateEl.textContent = s.state;
        stateEl.dataset.state = s.state;
      }
      setBlade(!!(s.connections && s.connections['1-2']));
      var h = Math.min(100, ((s.vars && s.vars.panas) || 0) / 30 * 100);
      if (motion) gsap.to(heat, { width: h + '%', duration: 0.2, ease: 'none', overwrite: true });
      else heat.style.width = h + '%';
    }

    function step() {
      var current = +amps.value;
      var s = JSON.parse(window.saktiDeviceStep(id, 0.1, JSON.stringify({
        currents: { '1-2': connected ? current : 0 }, watch: ['panas']
      })));
      show(s);
    }

    button.addEventListener('click', function () {
      flash([6, 7, 8, 9, 10]);
      JSON.parse(window.saktiDeviceClick(id));
      step();
    });
    amps.addEventListener('input', function () {
      ampsOut.textContent = amps.value + ' A';
      amps.style.accentColor = +amps.value > 50 ? 'var(--danger)' : +amps.value > 10 ? 'var(--accent)' : '';
    });

    // Only simulate while the panel can be seen.
    var timer = null;
    function start() { if (!timer) timer = setInterval(step, 100); }
    function stop() { clearInterval(timer); timer = null; }
    if ('IntersectionObserver' in window) {
      new IntersectionObserver(function (entries) {
        entries[0].isIntersecting ? start() : stop();
      }).observe(document.getElementById('device'));
    } else {
      start();
    }
    step();
  }

  // ------------------------------------------------------------------------------------ 04: playground

  var EXAMPLES = {
    halo: [
      '# Program pertama: menulis teks, menghitung, dan memakai satuan.',
      'tulis("Halo, Sakti!")',
      '',
      'tegangan = 12 V',
      'hambatan = 470 Ω',
      'arus = tegangan / hambatan',
      'tulis("Arus:", bulat(arus, 2))',
      'tulis("Daya:", bulat(tegangan * arus, 3))'
    ],
    fungsi: [
      '# Fungsi dengan nilai bawaan, dan hasil yang membawa satuan.',
      'fungsi kabel_turun(arus, panjang, luas = 2.5, rho = 0.0175):',
      '    # Jatuh tegangan kabel dua arah, rho dalam ohm mm²/m',
      '    hambatan = 2 * rho * panjang / luas * 1 Ω',
      '    kembalikan arus * hambatan',
      '',
      'untuk luas dalam [1.5, 2.5, 4]:',
      '    turun = kabel_turun(16 A, 30, luas = luas)',
      '    persen = nilai(turun) / 230 * 100',
      '    tulis("{luas} mm²:", bulat(turun, 2), "=", bulat(persen, 1), "%")'
    ],
    kelas: [
      'kelas Beban:',
      '    fungsi buat(nama, daya, cos_phi = 1):',
      '        ini.nama = nama',
      '        ini.daya = daya',
      '        ini.cos_phi = cos_phi',
      '',
      '    fungsi arus(tegangan = 230 V):',
      '        kembalikan ini.daya / (tegangan * ini.cos_phi)',
      '',
      'kelas Motor(Beban):',
      '    fungsi buat(nama, daya, efisiensi, cos_phi = 0.85):',
      '        induk.buat(nama, daya, cos_phi)',
      '        ini.efisiensi = efisiensi',
      '',
      '    fungsi arus(tegangan = 400 V):',
      '        kembalikan ini.daya / (akar(3) * tegangan * ini.cos_phi * ini.efisiensi)',
      '',
      'untuk b dalam [Beban("Pemanas", 2 kW), Motor("Pompa", 5.5 kW, 0.89)]:',
      '    tulis(b.nama, bulat(b.arus(), 2))'
    ],
    bit: [
      '# Register status 8 bit: bit 0 = RUN, bit 1 = FAULT, bit 2 = READY',
      'tetap RUN = 0',
      'tetap FAULT = 1',
      'tetap READY = 2',
      '',
      'status = 0b0000_0000',
      'status = setel_bit(status, READY)',
      'status = setel_bit(status, RUN)',
      'tulis("status:", bin(status, 8), hex(status, 2))',
      '',
      'data = [0x02, 0x31, 0x45, 0x7F]',
      'cek = 0',
      'untuk byte dalam data:',
      '    cek = cek xor byte',
      'tulis("checksum:", hex(cek, 2))',
      'tulis("u8(255 + 1) =", u8(255 + 1))'
    ],
    inggris: [
      '# The same language with English keywords.',
      'function average(values):',
      '    if length(values) == 0:',
      '        return none',
      '    return sum(values) / length(values)',
      '',
      'readings = [228 V, 231 V, 229.5 V, 233 V]',
      'print("average:", round(average(readings), 1))',
      '',
      'for v in readings:',
      '    print(v, "high" if v > 232 V else "ok")'
    ]
  };

  function playground() {
    var pick = document.getElementById('play-example');
    var ta = document.getElementById('play-code');
    var out = document.getElementById('play-out');

    function load() {
      ta.value = EXAMPLES[pick.value].join('\n');
      out.innerHTML = '<span class="dim">Tekan Jalankan untuk melihat hasilnya.</span>';
    }

    function go() {
      var t0 = performance.now();
      var r = run(ta.value);
      var ms = Math.max(1, Math.round(performance.now() - t0));
      var html = r.output.map(esc).join('\n');
      if (r.error) html += (html ? '\n' : '') + '<span class="err">' + esc(r.error) + '</span>';
      if (!html) html = '<span class="dim">(program tidak menulis apa pun)</span>';
      out.innerHTML = html + '\n<span class="dim">selesai dalam ' + ms + ' ms</span>';
      if (motion) gsap.fromTo(out, { backgroundColor: 'rgba(242,169,0,0.18)' }, { backgroundColor: 'rgba(242,169,0,0)', duration: 0.8, clearProps: 'backgroundColor' });
    }

    pick.addEventListener('change', load);
    document.getElementById('play-run').addEventListener('click', go);
    ta.addEventListener('keydown', function (e) {
      if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') { e.preventDefault(); go(); return; }
      if (e.key === 'Tab' && !e.shiftKey) {
        // Tab indents by four spaces, as Sakti blocks do.
        e.preventDefault();
        var s = ta.selectionStart;
        ta.setRangeText('    ', s, ta.selectionEnd, 'end');
      }
    });
    load();
  }

  // ----------------------------------------------------------------------------------- scroll reveals

  function reveals() {
    if (!motion || typeof window.ScrollTrigger === 'undefined') return;
    gsap.registerPlugin(ScrollTrigger);
    gsap.utils.toArray('.block').forEach(function (block) {
      var head = block.querySelectorAll('.block-head > *');
      var body = block.querySelectorAll('.block > :not(.block-head)');
      gsap.timeline({ scrollTrigger: { trigger: block, start: 'top 80%', once: true } })
        .from(head, { y: 18, opacity: 0, duration: 0.6, stagger: 0.07, ease: 'power3.out' })
        .from(body, { y: 24, opacity: 0, duration: 0.7, ease: 'power3.out' }, '-=0.35');
    });
    gsap.from('.spec > div', {
      opacity: 0, x: -10, duration: 0.4, stagger: 0.04, ease: 'power2.out',
      scrollTrigger: { trigger: '.spec', start: 'top 85%', once: true }
    });
  }

  hero();
  languages();
  units();
  device();
  playground();
  reveals();
})();

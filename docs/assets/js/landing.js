// Sakti home page: live demos run by the real interpreter (sakti.js), motion by GSAP.
// Everything works without GSAP; it only adds the motion.
(function () {
  'use strict';

  var H = window.SaktiHighlight;
  var PAGE = document.body.dataset.lang === 'en' ? 'en' : 'id';
  var hasGsap = typeof window.gsap !== 'undefined';
  var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var motion = hasGsap && !reduce;
  var hasSakti = typeof window.saktiRun === 'function';

  var TEXT = {
    id: {
      noInterpreter: 'Interpreter Sakti tidak termuat, jadi simulasinya tidak berjalan.',
      mcbIdle: 'Di atas 10 A, panas naik pelan sampai trip. Di atas 50 A, trip seketika.',
      mcbThermal: 'Trip termal: bimetal terlalu panas. Klik untuk menyalakan lagi.',
      mcbMagnetic: 'Trip magnetik: arus lebih dari 5 kali rating. Klik untuk menyalakan lagi.',
      pressRun: 'Tekan Jalankan untuk melihat hasilnya.',
      nothing: '(program tidak menulis apa pun)',
      took: function (ms) { return 'selesai dalam ' + ms + ' ms'; }
    },
    en: {
      noInterpreter: 'The Sakti interpreter did not load, so the simulation is not running.',
      mcbIdle: 'Above 10 A the heat rises slowly until it trips. Above 50 A it trips at once.',
      mcbThermal: 'Thermal trip: the bimetal got too hot. Click to switch it on again.',
      mcbMagnetic: 'Magnetic trip: more than 5 times the rating. Click to switch it on again.',
      pressRun: 'Press Run to see the result.',
      nothing: '(the program printed nothing)',
      took: function (ms) { return 'finished in ' + ms + ' ms'; }
    }
  }[PAGE];

  function run(code, english) {
    if (!hasSakti) return { output: [], error: TEXT.noInterpreter };
    return JSON.parse(window.saktiRun(code, !!english));
  }

  // ---------------------------------------------------------------------------------------------- hero

  function hero() {
    if (!motion) return;
    var paths = document.querySelectorAll('.hero-mark .draw');
    paths.forEach(function (p) {
      var len = p.getTotalLength();
      gsap.set(p, { strokeDasharray: len, strokeDashoffset: len });
    });
    gsap.timeline({ defaults: { ease: 'power3.out' } })
      .from('.eyebrow', { y: 8, opacity: 0, duration: 0.5 })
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
  var SWAP = /⟦([^|⟧]*)\|([^⟧]*)⟧/g;

  function bilingualSource(lang) {
    return BILINGUAL.map(function (l) {
      return l.replace(SWAP, function (_, a, b) { return lang === 'en' ? b : a; });
    }).join('\n');
  }

  function bilingualHtml(lang) {
    return BILINGUAL.map(function (l) {
      var parts = l.split(/(⟦[^⟧]*⟧)/);
      var words = parts.map(function (part) {
        var m = /^⟦([^|⟧]*)\|([^⟧]*)⟧$/.exec(part);
        if (!m) return null;
        var word = lang === 'en' ? m[2] : m[1];
        var isKw = H.keywords[word.split(' ')[0]];
        return '<span class="swap' + (isKw ? ' kw' : '') + '">' + H.esc(word) + '</span>';
      });
      // Highlight with a private-use character standing in for each swappable word, then put the words back.
      var plain = parts.map(function (part, k) { return words[k] === null ? part : String.fromCharCode(0xE000 + k); }).join('');
      var lit = H.line(plain).replace(/[-]/g, function (c) { return words[c.charCodeAt(0) - 0xE000]; });
      return '<span class="line">' + (lit || ' ') + '</span>';
    }).join('') + '<span class="line"> </span><span class="line com" id="lang-out"></span>';
  }

  function languages() {
    var pre = document.getElementById('lang-code');
    var buttons = document.querySelectorAll('.seg-btn');
    var current = PAGE;

    function render(lang) {
      pre.innerHTML = bilingualHtml(lang);
      var r = run(bilingualSource(lang), lang === 'en');
      document.getElementById('lang-out').textContent = '# ' + (r.error || r.output.join('  ·  '));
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
      gsap.to(pre.querySelectorAll('.swap, #lang-out'), {
        y: -6, opacity: 0, duration: 0.18, stagger: 0.012, ease: 'power1.in',
        onComplete: function () {
          render(lang);
          gsap.from(pre.querySelectorAll('.swap, #lang-out'), { y: 6, opacity: 0, duration: 0.3, stagger: 0.015, ease: 'power2.out' });
        }
      });
    }

    buttons.forEach(function (b) { b.addEventListener('click', function () { swapTo(b.dataset.lang); }); });
    render(current);
  }

  // ----------------------------------------------------------------------------------------- 02: units

  function units() {
    var iv = document.getElementById('u-i'), iu = document.getElementById('u-iu');
    var rv = document.getElementById('u-r'), ru = document.getElementById('u-ru');
    var codeEl = document.getElementById('u-code'), out = document.getElementById('u-out');
    var err = document.getElementById('u-err');
    var printWord = PAGE === 'en' ? 'print' : 'tulis';
    var shown = { value: 47 };
    out.dataset.unit = 'V';

    function update() {
      var code = 'I = ' + (iv.value || '0') + ' ' + iu.value + '\nR = ' + (rv.value || '0') + ' ' + ru.value + '\n' + printWord + '(I * R)';
      codeEl.innerHTML = H.code(code);
      err.hidden = true;
      var r = run(code, PAGE === 'en');
      var text = r.error ? r.error : r.output[0] || '';
      var m = /^(-?[\d.]+)\s*(.*)$/.exec(text);
      if (!m || r.error || !motion) { out.textContent = text; return; }
      var target = parseFloat(m[1]), unit = m[2];
      var decimals = (m[1].split('.')[1] || '').length;
      // A new prefix (mV to V) restarts the count near the new figure.
      if (unit !== out.dataset.unit) { shown.value = target * 0.6; out.dataset.unit = unit; }
      gsap.to(shown, {
        value: target, duration: 0.45, ease: 'power2.out', overwrite: true,
        onUpdate: function () { out.textContent = shown.value.toFixed(decimals) + ' ' + unit; },
        onComplete: function () { out.textContent = text; }
      });
    }

    [iv, rv].forEach(function (el) { el.addEventListener('input', update); });
    [iu, ru].forEach(function (el) { el.addEventListener('change', update); });

    document.getElementById('u-wrong').addEventListener('click', function () {
      var code = 'I = ' + (iv.value || '0') + ' ' + iu.value + '\nV = 5 V\n' + printWord + '(I + V)';
      codeEl.innerHTML = H.code(code);
      var r = run(code, PAGE === 'en');
      err.textContent = r.error || r.output.join('\n');
      err.hidden = false;
      out.textContent = '?';
      var line = codeEl.querySelectorAll('.line')[2];
      if (line) line.classList.add('hot');
      if (motion) gsap.fromTo(err, { x: -6 }, { x: 0, duration: 0.4, ease: 'elastic.out(1, 0.35)' });
    });
    update();
  }

  // ---------------------------------------------------------------------------------------- 03: device

  // Both versions keep the same line numbers, so the same lines light up.
  var MCB = {
    id: [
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
    ],
    en: [
      '# 10 A breaker: trips at once on a short circuit,',
      '# and slowly on overload',
      'states: off, on, tripped',
      'const RATING = 10 A',
      'var heat = 0',
      '',
      'when clicked:',
      '    if on: become off',
      '    else:',
      '        become on',
      '        heat = 0',
      '',
      'connect 1 to 2 while on',
      'I = current 1-2',
      '',
      'if I > 5 * RATING:',
      '    become tripped',
      'heat = clamp(heat + ((I / RATING) ^ 2 - 1) * value(dt), 0, 100)',
      'if heat > 30:',
      '    become tripped',
      '',
      'image follows state'
    ]
  };
  var ROLE = { mati: 'off', off: 'off', nyala: 'on', on: 'on', trip: 'trip', tripped: 'trip' };

  function device() {
    var source = MCB[PAGE].join('\n');
    var heatVar = PAGE === 'en' ? 'heat' : 'panas';
    var pre = document.getElementById('mcb-code');
    pre.innerHTML = H.code(source);
    var lines = pre.querySelectorAll('.line');
    var stateEl = document.getElementById('mcb-state');
    var amps = document.getElementById('mcb-amps'), ampsOut = document.getElementById('mcb-amps-out');
    var heat = document.getElementById('mcb-heat'), note = document.getElementById('mcb-note');
    var blade = document.querySelector('.contact .blade');
    var button = document.getElementById('mcb-click');
    note.textContent = TEXT.mcbIdle;
    stateEl.textContent = PAGE === 'en' ? 'off' : 'mati';
    stateEl.dataset.state = 'off';
    if (!hasSakti) { note.textContent = TEXT.noInterpreter; button.disabled = true; return; }

    var id = JSON.parse(window.saktiDeviceNew(source, PAGE === 'en')).id;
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
      var h = (s.vars && s.vars[heatVar]) || 0;
      if (s.state !== last) {
        if (last !== null) {
          if (ROLE[s.state] === 'trip') {
            flash(h > 30 ? [18, 19] : [15, 16]);
            note.textContent = h > 30 ? TEXT.mcbThermal : TEXT.mcbMagnetic;
          } else {
            note.textContent = TEXT.mcbIdle;
          }
          if (motion) gsap.fromTo(stateEl, { scale: 0.86 }, { scale: 1, duration: 0.45, ease: 'back.out(3)' });
        }
        last = s.state;
        stateEl.textContent = s.state;
        stateEl.dataset.state = ROLE[s.state] || 'off';
      }
      setBlade(!!(s.connections && s.connections['1-2']));
      var w = Math.min(100, h / 30 * 100);
      if (motion) gsap.to(heat, { width: w + '%', duration: 0.2, ease: 'none', overwrite: true });
      else heat.style.width = w + '%';
    }

    function step() {
      show(JSON.parse(window.saktiDeviceStep(id, 0.1, JSON.stringify({
        currents: { '1-2': connected ? +amps.value : 0 }, watch: [heatVar]
      }))));
    }

    button.addEventListener('click', function () {
      flash([6, 7, 8, 9, 10]);
      window.saktiDeviceClick(id);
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
      new IntersectionObserver(function (entries) { entries[0].isIntersecting ? start() : stop(); })
        .observe(document.getElementById('device'));
    } else {
      start();
    }
    step();
  }

  // ------------------------------------------------------------------------------------ 04: playground

  var EXAMPLES = {
    id: [
      ['Halo dan hukum Ohm', [
        '# Program pertama: menulis teks, menghitung, dan memakai satuan.',
        'tulis("Halo, Sakti!")',
        '',
        'tegangan = 12 V',
        'hambatan = 470 Ω',
        'arus = tegangan / hambatan',
        'tulis("Arus:", bulat(arus, 2))',
        'tulis("Daya:", bulat(tegangan * arus, 3))'
      ]],
      ['Fungsi dan satuan', [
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
      ]],
      ['Kelas dan pewarisan', [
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
      ]],
      ['Bit dan register', [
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
      ]],
      ['Kata kunci Inggris', [
        '# Bahasa yang sama dengan kata kunci Inggris.',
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
      ]]
    ],
    en: [
      ['Hello and Ohm\'s law', [
        '# A first program: printing, arithmetic and units.',
        'print("Hello, Sakti!")',
        '',
        'voltage = 12 V',
        'resistance = 470 Ω',
        'current = voltage / resistance',
        'print("Current:", round(current, 2))',
        'print("Power:", round(voltage * current, 3))'
      ]],
      ['Functions and units', [
        '# A function with default values, returning a value with a unit.',
        'function cable_drop(current, length, area = 2.5, rho = 0.0175):',
        '    # Voltage drop over a two-way cable, rho in ohm mm²/m',
        '    resistance = 2 * rho * length / area * 1 Ω',
        '    return current * resistance',
        '',
        'for area in [1.5, 2.5, 4]:',
        '    drop = cable_drop(16 A, 30, area = area)',
        '    percent = value(drop) / 230 * 100',
        '    print("{area} mm²:", round(drop, 2), "=", round(percent, 1), "%")'
      ]],
      ['Classes and inheritance', [
        'class Load:',
        '    function init(name, power, cos_phi = 1):',
        '        this.name = name',
        '        this.power = power',
        '        this.cos_phi = cos_phi',
        '',
        '    function current(voltage = 230 V):',
        '        return this.power / (voltage * this.cos_phi)',
        '',
        'class Motor(Load):',
        '    function init(name, power, efficiency, cos_phi = 0.85):',
        '        super.init(name, power, cos_phi)',
        '        this.efficiency = efficiency',
        '',
        '    function current(voltage = 400 V):',
        '        return this.power / (sqrt(3) * voltage * this.cos_phi * this.efficiency)',
        '',
        'for l in [Load("Heater", 2 kW), Motor("Pump", 5.5 kW, 0.89)]:',
        '    print(l.name, round(l.current(), 2))'
      ]],
      ['Bits and registers', [
        '# An 8-bit status register: bit 0 = RUN, bit 1 = FAULT, bit 2 = READY',
        'const RUN = 0',
        'const FAULT = 1',
        'const READY = 2',
        '',
        'status = 0b0000_0000',
        'status = set_bit(status, READY)',
        'status = set_bit(status, RUN)',
        'print("status:", bin(status, 8), hex(status, 2))',
        '',
        'data = [0x02, 0x31, 0x45, 0x7F]',
        'check = 0',
        'for byte in data:',
        '    check = check xor byte',
        'print("checksum:", hex(check, 2))',
        'print("u8(255 + 1) =", u8(255 + 1))'
      ]],
      ['Indonesian keywords', [
        '# The same language with Indonesian keywords.',
        'fungsi rata(nilai_nilai):',
        '    jika panjang(nilai_nilai) == 0:',
        '        kembalikan kosong',
        '    kembalikan jumlah(nilai_nilai) / panjang(nilai_nilai)',
        '',
        'bacaan = [228 V, 231 V, 229.5 V, 233 V]',
        'tulis("rata-rata:", bulat(rata(bacaan), 1))',
        '',
        'untuk v dalam bacaan:',
        '    tulis(v, "tinggi" jika v > 232 V selain itu "ok")'
      ]]
    ]
  }[PAGE];

  function playground() {
    var pick = document.getElementById('play-example');
    var ta = document.getElementById('play-code');
    var out = document.getElementById('play-out');
    EXAMPLES.forEach(function (ex, i) {
      var o = document.createElement('option');
      o.value = i;
      o.textContent = ex[0];
      pick.appendChild(o);
    });

    function load() {
      ta.value = EXAMPLES[+pick.value][1].join('\n');
      out.innerHTML = '<span class="dim">' + H.esc(TEXT.pressRun) + '</span>';
    }

    function go() {
      var t0 = performance.now();
      var r = run(ta.value, PAGE === 'en');
      var ms = Math.max(1, Math.round(performance.now() - t0));
      var html = r.output.map(H.esc).join('\n');
      if (r.error) html += (html ? '\n' : '') + '<span class="err">' + H.esc(r.error) + '</span>';
      if (!html) html = '<span class="dim">' + H.esc(TEXT.nothing) + '</span>';
      out.innerHTML = html + '\n<span class="dim">' + H.esc(TEXT.took(ms)) + '</span>';
      if (motion) gsap.fromTo(out, { backgroundColor: 'rgba(242,169,0,0.18)' }, { backgroundColor: 'rgba(242,169,0,0)', duration: 0.8, clearProps: 'backgroundColor' });
    }

    pick.addEventListener('change', load);
    document.getElementById('play-run').addEventListener('click', go);
    ta.addEventListener('keydown', function (e) {
      if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') { e.preventDefault(); go(); return; }
      if (e.key === 'Tab' && !e.shiftKey) {
        // Tab indents by four spaces, as Sakti blocks do.
        e.preventDefault();
        ta.setRangeText('    ', ta.selectionStart, ta.selectionEnd, 'end');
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

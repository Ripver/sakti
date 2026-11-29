// Syntax colouring for Sakti, shared by the home page and the documentation.
(function () {
  'use strict';

  var KEYWORDS = ('jika if elif else selain itu selainnya atau selama while untuk for dalam in dari from sampai ke to langkah step ' +
    'ulangi repeat kali times berhenti break lanjut continue lewati pass fungsi function def kembalikan return kelas class ' +
    'ini this induk super coba try tangkap catch akhirnya finally lempar throw pilih match kasus case lainnya default ' +
    'benar true salah false kosong none null dan and or bukan not tetap const simpan var global pastikan assert mod xor ' +
    'keadaan states jadi become saat when diklik clicked ditekan pressed dilepas released masuk enter setiap every ' +
    'sambung connect keluarkan output tampil show layar screen gambar image ikut follows').split(' ');
  var KW = {};
  KEYWORDS.forEach(function (k) { KW[k] = true; });

  function esc(s) {
    return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  }

  var TOKEN = /(#.*$)|("""[\s\S]*?"""|"(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*')|(\b0[xbo][0-9a-fA-F_]+\b|\b\d[\d_]*(?:\.\d+)?(?:[eE][+-]?\d+)?(?:\s?(?:[nuµmkMG]?(?:A|V|VA|W|Wh|Ω|ohm|Hz|s|S|F|H|J|C|g|m)\b|rpm\b|min\b|h\b|°C|%))?)|([A-Za-z_À-ɏ][\wÀ-ɏ]*)/g;

  // One line of Sakti to HTML: comments, strings, numbers (with units) and keywords.
  function line(text) {
    var out = '', last = 0, m;
    TOKEN.lastIndex = 0;
    while ((m = TOKEN.exec(text))) {
      out += esc(text.slice(last, m.index));
      if (m[1]) out += '<span class="com">' + esc(m[1]) + '</span>';
      else if (m[2]) out += '<span class="str">' + esc(m[2]) + '</span>';
      else if (m[3]) out += '<span class="num">' + esc(m[3]) + '</span>';
      else out += KW[m[4]] ? '<span class="kw">' + m[4] + '</span>' : esc(m[4]);
      last = TOKEN.lastIndex;
    }
    return out + esc(text.slice(last));
  }

  // A whole program, one <span class="line"> per line so lines can be marked.
  function code(text) {
    return text.split('\n').map(function (l) {
      return '<span class="line">' + (line(l) || ' ') + '</span>';
    }).join('');
  }

  window.SaktiHighlight = { line: line, code: code, esc: esc, keywords: KW };
})();

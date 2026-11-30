/// An error in a Sakti program: where it is and what went wrong, in plain words.
///
/// The message is written in the language the program runs in (see [withLanguage]): Indonesian by default, English
/// when the program was started with `english: true`.
class SaktiError implements Exception {
  SaktiError(this.message, {this.line = 0, this.column = 0, this.kind = 'Error'}) : english = saktiEnglish;

  final String message;
  final int line;
  final int column;

  /// 'Sintaks' for a program that cannot be read, 'Error' for one that fails while running.
  final String kind;

  /// Whether [message] is in English.
  final bool english;

  @override
  String toString() {
    if (english) {
      final what = kind == 'Sintaks' ? 'Syntax error' : 'Error';
      return line > 0 ? '$what on line $line: $message' : '$what: $message';
    }
    return line > 0 ? '$kind di baris $line: $message' : '$kind: $message';
  }
}

bool _english = false;

/// Whether error messages are being written in English right now.
bool get saktiEnglish => _english;

/// Runs [body] with error messages in English or Indonesian, and puts the previous language back afterwards.
R withLanguage<R>(bool english, R Function() body) {
  final before = _english;
  _english = english;
  try {
    return body();
  } finally {
    _english = before;
  }
}

/// A message in the current language: [id] in Indonesian, [en] in English.
String tr(String id, String en) => _english ? en : id;

/// A short phrase that error messages put inside a sentence ("awal blok", "nilai awal"), in the current language.
String phrase(String id) => _english ? (_phrases[id] ?? id) : id;

const _phrases = {
  // What the parser expected.
  'awal blok': 'the start of a block',
  'nilai awal': 'the starting value',
  'variabel': 'variable',
  'variabel perulangan': 'loop variable',
  'fungsi': 'function',
  'daftar parameter': 'the parameter list',
  'parameter': 'parameter',
  'akhir daftar parameter': 'the end of the parameter list',
  'kelas': 'class',
  'akhir nama kelas induk': 'the end of the parent class name',
  'awal daftar kasus': 'the start of the cases',
  'keadaan': 'state',
  'fungsi singkat': 'a short function',
  'akhir argumen': 'the end of the arguments',
  'akhir indeks': 'the end of the index',
  'nama method induk': 'the parent method name',
  'method': 'method',
  'pemisah dua terminal': 'the separator between two terminals',
  'penutup kurung': 'the closing bracket',
  'akhir list': 'the end of the list',
  'pemisah kunci dan nilai': 'the separator between key and value',
  'akhir map': 'the end of the map',
  // How the parser describes what it found.
  'akhir baris': 'the end of the line',
  'akhir program': 'the end of the program',
  'indentasi baru': 'a new indentation',
  'akhir blok': 'the end of a block',
  'teks': 'text',
  // What a number was needed for.
  'jumlah ulangan': 'the repeat count',
  'nomor layar': 'the screen number',
  'nilai akhir': 'the end value',
  'langkah': 'the step',
  'langkah potongan': 'the slice step',
  'batas potongan': 'a slice bound',
  'angka': 'a number',
  'operasi bit': 'a bit operation',
  'jumlah ulangan teks': 'the number of text repeats',
  'jumlah ulangan list': 'the number of list repeats',
  'indeks': 'the index',
  'periode "setiap"': 'the "every" period',
  'jumlah desimal': 'the number of decimals',
  'sudut': 'the angle',
  'batas bawah': 'the lower bound',
  'batas atas': 'the upper bound',
  'batas': 'the end',
  'awal': 'the start',
  'lebar': 'the width',
  // Unit mismatches.
  'menjumlahkan': 'add',
  'mengurangkan': 'subtract',
  'membandingkan': 'compare',
};

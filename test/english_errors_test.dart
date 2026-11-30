import 'package:sakti/sakti.dart';
import 'package:test/test.dart';

/// The error a program stops with, in English or Indonesian.
String errorOf(String code, {bool english = true}) {
  try {
    runSakti(code, english: english);
  } on SaktiError catch (e) {
    return e.toString();
  }
  fail('no error from: $code');
}

/// Programs that each fail in a different way: grammar, names, types, units, calls, collections, devices.
const broken = [
  'if x > 0\n    print(x)',
  'x = "abc',
  'x = 1 @ 2',
  'x = 5 A + 3 V',
  'print(5 A < 3 V)',
  'print(10 / 0)',
  'print(10 mod 0)',
  'print(undefined_name)',
  'const K = 1\nK = 2',
  'print([1, 2][5])',
  'print({"a": 1}["b"])',
  'print("a" - 1)',
  'print(1 < "a")',
  'function f(a):\n    return a\nf(1, 2)',
  'function f(a):\n    return a\nf()',
  'function f(a):\n    return a\nf(b = 1)',
  'print(sqrt(-1))',
  'print(average([]))',
  'print(range(1, 5, 0))',
  'print(number("abc"))',
  'print(len(5))',
  'x = 5\nx()',
  'for i in 5:\n    pass',
  'repeat "a" times:\n    pass',
  'print(2 A ^ 0.5)',
  'print(1 & 1.5)',
  'class A:\n    pass\nprint(A().missing)',
  'print(this)',
  'break',
  'match 1:\nprint(1)',
  'try:\n    pass',
  'function f(a = 1, b):\n    pass',
  'x = [1, 2]\nx.remove(9)',
  'print(sorted([1, "a"]))',
  'print(interpolate(5, 1))',
  'print(in_unit(1 A, "V"))',
  'x = 1 +',
  'print(5 kQ)',
  'assert 1 > 2, "it is not"',
  'function f(n):\n    return f(n + 1)\nf(1)',
  'var if = 3',
  'for i from 1 3:\n    pass',
  'print(1, x = 2, 3)',
];

/// Words that would mean an Indonesian phrase slipped into an English message.
final indonesian = RegExp(r'\b(tidak|bukan|harus|belum|di baris|dengan|butuh|untuk|sebelum|sesudah|seharusnya|tulis|nilai|kosong|benar|salah|angka|teks|kata kunci)\b');

void main() {
  test('every kind of error has an English message, with no Indonesian left in it', () {
    for (final code in broken) {
      final message = errorOf(code);
      expect(message, matches(RegExp(r'^(Syntax error|Error)( on line \d+)?: ')), reason: code);
      expect(indonesian.hasMatch(message.replaceAll(RegExp(r'"[^"]*"'), '')), isFalse, reason: '$code\n$message');
    }
  });

  test('Indonesian stays the default, word for word', () {
    expect(errorOf('print(10 / 0)', english: false), 'Error di baris 1: Pembagian dengan nol.');
    expect(errorOf('jika x > 0\n    tulis(x)', english: false), 'Sintaks di baris 1: Di sini seharusnya ada ":" (awal blok), bukan akhir baris.');
    expect(errorOf('x = 5 A + 3 V', english: false), 'Error di baris 1: Satuan tidak cocok: tidak bisa menjumlahkan A dengan V.');
  });

  test('some English messages in full', () {
    expect(errorOf('print(10 / 0)'), 'Error on line 1: Division by zero.');
    expect(errorOf('if x > 0\n    print(x)'), 'Syntax error on line 1: ":" (the start of a block) belongs here, not the end of the line.');
    expect(errorOf('input_voltage = 230 V\nprint(input_voltge)'), 'Error on line 2: "input_voltge" has not been created. Did you mean "input_voltage"?');
    expect(errorOf('x = 5 A + 3 V'), 'Error on line 1: The units do not match: cannot add A and V.');
    expect(errorOf('repeat "a" times:\n    pass'), 'Error on line 1: The repeat count must be a number, not text.');
    expect(errorOf('var if = 3'), contains('"if" is a Sakti keyword, so it cannot be the name of a'));
  });

  test('break and continue outside a loop are reported, and a top-level return ends the program early', () {
    expect(errorOf('print(1)\nbreak'), 'Error on line 2: "break" can only be used inside a loop.');
    expect(errorOf('lanjut', english: false), 'Error di baris 1: "lanjut" hanya bisa dipakai di dalam perulangan.');
    expect(runSakti('print(1)\nreturn\nprint(2)', english: true), ['1']);
  });

  test('a caught error reads in the language the program runs in', () {
    expect(runSakti('try:\n    x = 1 / 0\ncatch e:\n    print(e)', english: true), ['Division by zero.']);
    expect(runSakti('coba:\n    x = 1 / 0\ntangkap e:\n    tulis(e)'), ['Pembagian dengan nol.']);
  });

  test('a device program reports in its own language, and the language goes back after each call', () {
    final device = SaktiDevice('states: a\nevery 0 s:\n    pass', english: true);
    expect(() => device.step(0.1), throwsA(predicate((e) => e.toString() == 'Error on line 2: The "every" period must be more than zero.')));
    // Outside the device the default is Indonesian again.
    expect(errorOf('print(10 / 0)', english: false), contains('Pembagian'));
    expect(() => SaktiDevice('jika x\n    y'), throwsA(predicate((e) => e.toString().startsWith('Sintaks di baris 1'))));
    expect(() => SaktiDevice('if x\n    y', english: true), throwsA(predicate((e) => e.toString().startsWith('Syntax error on line 1'))));
  });
}

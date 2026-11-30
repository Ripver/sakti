import 'errors.dart';
import 'dart:math' as math;

import 'interpreter.dart';
import 'units.dart';
import 'values.dart';

const _second = Dim(0, 0, 1);

/// Puts Sakti's built-in functions into the global scope and sets up the methods of lists, maps and texts.
void installSaktiBuiltins(Interpreter it) {
  void def(List<String> names, NativeFn fn) {
    final native = SNative(names.first, fn);
    for (final name in names) {
      it.globals.vars[name] = native;
    }
  }

  void constant(List<String> names, Object? value) {
    for (final name in names) {
      it.globals.vars[name] = value;
      it.globals.constants.add(name);
    }
  }

  void arity(List<Object?> args, int min, int max, String name, int line) {
    if (args.length < min || args.length > max) {
      final want = min == max ? '$min' : '$min sampai $max';
      it.fail(tr('$name butuh $want argumen, diberi ${args.length}.', '$name needs $want arguments, and was given ${args.length}.'), line);
    }
  }

  SNum n(Object? v, int line, [String what = 'argumen']) => it.num(v, line, what);
  double plain(Object? v, int line, [String what = 'argumen']) {
    final x = n(v, line, what);
    return x.v;
  }

  SNum dimless(double v) => SNum(v);

  List<Object?> items(Object? v, int line, String name) {
    if (v is SList) return v.items;
    if (v is String) return v.split('');
    if (v is SMap) return v.map.keys.toList();
    it.fail(tr('$name butuh list, bukan ${it.typeName(v)}.', '$name needs a list, not ${it.typeName(v)}.'), line);
  }

  // ------------------------------------------------------------------------------------------------ output, types

  def(['tulis', 'print'], (args, named, line) {
    final sep = named.containsKey('pemisah') ? it.text(named['pemisah']) : (named.containsKey('sep') ? it.text(named['sep']) : ' ');
    it.host.print(args.map(it.text).join(sep));
    return null;
  });
  def(['panjang', 'len', 'length'], (args, named, line) {
    arity(args, 1, 1, 'panjang', line);
    final v = args.single;
    if (v is String) return dimless(v.length.toDouble());
    if (v is SList) return dimless(v.items.length.toDouble());
    if (v is SMap) return dimless(v.map.length.toDouble());
    it.fail(tr('panjang() butuh teks, list, atau map, bukan ${it.typeName(v)}.', 'length() needs text, a list or a map, not ${it.typeName(v)}.'), line);
  });
  def(['jenis', 'type'], (args, named, line) {
    arity(args, 1, 1, 'jenis', line);
    return it.typeName(args.single);
  });
  def(['angka', 'number'], (args, named, line) {
    arity(args, 1, 1, 'angka', line);
    final v = args.single;
    if (v is SNum) return v;
    if (v is bool) return dimless(v ? 1 : 0);
    if (v is String) {
      final m = RegExp(r'^\s*([-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?)\s*(\S*)\s*$').firstMatch(v);
      if (m == null) it.fail(tr('Teks "$v" bukan angka.', 'The text "$v" is not a number.'), line);
      final value = double.parse(m.group(1)!);
      final unit = m.group(2)!;
      if (unit.isEmpty) return dimless(value);
      final (factor, dim) = it.parseUnit(unit, line);
      return SNum(value * factor, dim);
    }
    it.fail(tr('Tidak bisa mengubah ${it.typeName(v)} menjadi angka.', '${it.typeName(v)} cannot be turned into a number.'), line);
  });
  def(['teks', 'text', 'str'], (args, named, line) {
    arity(args, 1, 2, 'teks', line);
    final v = args.first;
    if (args.length == 2) {
      final digits = it.integer(args[1], line, 'jumlah desimal');
      final x = n(v, line);
      if (x.d.isNone) return x.v.toStringAsFixed(digits);
      return '${x.v.toStringAsFixed(digits)} ${x.d.symbol}';
    }
    return it.text(v);
  });
  def(['bulat', 'round'], (args, named, line) {
    arity(args, 1, 2, 'bulat', line);
    final x = n(args.first, line);
    final digits = args.length == 2 ? it.integer(args[1], line, 'jumlah desimal') : 0;
    final f = math.pow(10, digits).toDouble();
    // Rounding happens in the unit the number is shown in when it has one: bulat(12.345 mA, 1) is 12.3 mA.
    final shown = formatQuantity(x.v, x.d).split(' ');
    if (!x.d.isNone && shown.length == 2) {
      final scale = x.v / double.parse(shown.first);
      if (scale.isFinite && scale != 0) return SNum((x.v / scale * f).roundToDouble() / f * scale, x.d);
    }
    return SNum((x.v * f).roundToDouble() / f, x.d);
  });
  def(['bawah', 'floor'], (args, named, line) {
    arity(args, 1, 1, 'bawah', line);
    final x = n(args.single, line);
    return SNum(x.v.floorToDouble(), x.d);
  });
  def(['atas', 'ceil'], (args, named, line) {
    arity(args, 1, 1, 'atas', line);
    final x = n(args.single, line);
    return SNum(x.v.ceilToDouble(), x.d);
  });
  def(['mutlak', 'abs'], (args, named, line) {
    arity(args, 1, 1, 'mutlak', line);
    final x = n(args.single, line);
    return SNum(x.v.abs(), x.d);
  });

  Object? extreme(List<Object?> args, int line, bool wantMax, String name) {
    final values = args.length == 1 && args.single is SList ? (args.single as SList).items : args;
    if (values.isEmpty) it.fail(tr('$name butuh minimal satu nilai.', '$name needs at least one value.'), line);
    Object? best = values.first;
    for (final v in values.skip(1)) {
      final bigger = it.binary('-', v, best, line);
      final d = n(bigger, line).v;
      if (wantMax ? d > 0 : d < 0) best = v;
    }
    return best;
  }

  def(['min'], (args, named, line) => extreme(args, line, false, 'min'));
  def(['max'], (args, named, line) => extreme(args, line, true, 'max'));
  def(['batasi', 'clamp'], (args, named, line) {
    arity(args, 3, 3, 'batasi', line);
    var x = args[0];
    if (n(it.binary('-', x, args[1], line), line).v < 0) x = args[1];
    if (n(it.binary('-', x, args[2], line), line).v > 0) x = args[2];
    return x;
  });
  def(['akar', 'sqrt'], (args, named, line) {
    arity(args, 1, 1, 'akar', line);
    final x = n(args.single, line);
    if (x.v < 0) it.fail(tr('Akar dari bilangan negatif.', 'The square root of a negative number.'), line);
    return it.binary('^', x, const SNum(0.5), line);
  });
  def(['pangkat', 'pow'], (args, named, line) {
    arity(args, 2, 2, 'pangkat', line);
    return it.binary('^', args[0], args[1], line);
  });

  double angle(Object? v, int line) {
    final x = n(v, line, 'sudut');
    return x.v;
  }

  def(['sin'], (args, named, line) => dimless(math.sin(angle(args.single, line))));
  def(['cos'], (args, named, line) => dimless(math.cos(angle(args.single, line))));
  def(['tan'], (args, named, line) => dimless(math.tan(angle(args.single, line))));
  def(['asin'], (args, named, line) => dimless(math.asin(plain(args.single, line))));
  def(['acos'], (args, named, line) => dimless(math.acos(plain(args.single, line))));
  def(['atan'], (args, named, line) => dimless(math.atan(plain(args.single, line))));
  def(['atan2'], (args, named, line) {
    arity(args, 2, 2, 'atan2', line);
    return dimless(math.atan2(plain(args[0], line), plain(args[1], line)));
  });
  def(['ln'], (args, named, line) => dimless(math.log(plain(args.single, line))));
  def(['log'], (args, named, line) {
    arity(args, 1, 2, 'log', line);
    final base = args.length == 2 ? plain(args[1], line) : 10.0;
    return dimless(math.log(plain(args.first, line)) / math.log(base));
  });
  def(['log2'], (args, named, line) => dimless(math.log(plain(args.single, line)) / math.ln2));
  def(['exp'], (args, named, line) => dimless(math.exp(plain(args.single, line))));
  def(['derajat', 'degrees'], (args, named, line) => dimless(plain(args.single, line) * 180 / math.pi));
  def(['radian', 'radians'], (args, named, line) => dimless(plain(args.single, line) * math.pi / 180));
  constant(['pi'], const SNum(math.pi));
  constant(['e'], const SNum(math.e));
  constant(['tak_hingga', 'infinity'], const SNum(double.infinity));
  def(['acak', 'random'], (args, named, line) {
    arity(args, 0, 2, 'acak', line);
    if (args.isEmpty) return it.randomUnit();
    final lo = args.length == 2 ? it.integer(args[0], line, 'batas bawah') : 0;
    final hi = it.integer(args.last, line, 'batas atas');
    if (hi < lo) it.fail(tr('Batas atas acak lebih kecil dari batas bawah.', 'The upper bound of random is below its lower bound.'), line);
    return dimless(it.randomInt(lo, hi).toDouble());
  });

  // ---------------------------------------------------------------------------------------------------- units

  def(['nilai', 'value'], (args, named, line) {
    arity(args, 1, 1, 'nilai', line);
    final v = args.single;
    if (v == null) return dimless(0);
    return dimless(n(v, line).v);
  });
  def(['satuan', 'unit'], (args, named, line) {
    arity(args, 1, 1, 'satuan', line);
    final x = n(args.single, line);
    return x.d.isNone ? '' : x.d.symbol;
  });
  def(['dalam_satuan', 'in_unit'], (args, named, line) {
    arity(args, 2, 2, 'dalam_satuan', line);
    final x = n(args[0], line);
    final (factor, dim) = it.parseUnit(it.text(args[1]), line);
    if (!x.d.isNone && x.d != dim) it.fail(tr('${x.d} tidak bisa diubah ke ${it.text(args[1])}.', '${x.d} cannot be converted to ${it.text(args[1])}.'), line);
    return dimless(x.v / factor);
  });
  def(['dengan_satuan', 'with_unit'], (args, named, line) {
    arity(args, 2, 2, 'dengan_satuan', line);
    final (factor, dim) = it.parseUnit(it.text(args[1]), line);
    return SNum(plain(args[0], line) * factor, dim);
  });

  // -------------------------------------------------------------------------------------------- simulation helpers

  def(['ramp'], (args, named, line) {
    arity(args, 3, 4, 'ramp', line);
    final now = args[0], target = args[1];
    final step = args.length == 4 ? args[3] : it.globals.vars['dt'];
    final maxMove = n(it.binary('*', args[2], step, line), line);
    final diff = n(it.binary('-', target, now, line), line);
    if (diff.v.abs() <= maxMove.v.abs()) return target;
    return it.binary(diff.v > 0 ? '+' : '-', now, SNum(maxMove.v.abs(), diff.d.isNone ? maxMove.d : diff.d), line);
  });
  def(['tapis', 'lowpass'], (args, named, line) {
    arity(args, 3, 4, 'tapis', line);
    final step = plain(args.length == 4 ? args[3] : it.globals.vars['dt'], line);
    final tau = plain(args[2], line);
    final alpha = tau + step == 0 ? 1.0 : step / (tau + step);
    final diff = it.binary('-', args[1], args[0], line);
    return it.binary('+', args[0], it.binary('*', diff, SNum(alpha), line), line);
  });
  def(['interpolasi', 'interpolate'], (args, named, line) {
    arity(args, 2, 2, 'interpolasi', line);
    final table = args[0];
    if (table is! SList || table.items.isEmpty) it.fail(tr('interpolasi butuh tabel berupa list pasangan [x, y].', 'interpolate needs a table as a list of [x, y] pairs.'), line);
    final points = <(Object?, Object?)>[];
    for (final p in table.items) {
      if (p is! SList || p.items.length != 2) it.fail(tr('Setiap baris tabel interpolasi harus [x, y].', 'Each row of an interpolation table must be [x, y].'), line);
      points.add((p.items[0], p.items[1]));
    }
    final x = args[1];
    double at(Object? v) => n(v, line).v;
    if (at(it.binary('-', x, points.first.$1, line)) <= 0) return points.first.$2;
    if (at(it.binary('-', x, points.last.$1, line)) >= 0) return points.last.$2;
    for (var i = 0; i + 1 < points.length; i++) {
      final (x0, y0) = points[i];
      final (x1, y1) = points[i + 1];
      if (at(it.binary('-', x, x1, line)) <= 0) {
        final t = at(it.binary('-', x, x0, line)) / at(it.binary('-', x1, x0, line));
        return it.binary('+', y0, it.binary('*', it.binary('-', y1, y0, line), SNum(t), line), line);
      }
    }
    return points.last.$2;
  });
  // The function forms of the device readings: arus("1", "2") is arus 1-2.
  def(['arus', 'current'], (args, named, line) {
    arity(args, 2, 2, 'arus', line);
    return SNum(it.host.current(it.text(args[0]), it.text(args[1])), const Dim(1));
  });
  def(['tegangan', 'voltage'], (args, named, line) {
    arity(args, 2, 2, 'tegangan', line);
    return SNum(it.host.voltage(it.text(args[0]), it.text(args[1])), const Dim(0, 1));
  });
  def(['frekuensi', 'frequency'], (args, named, line) {
    arity(args, 2, 2, 'frekuensi', line);
    return SNum(it.host.frequency(it.text(args[0]), it.text(args[1])), const Dim(0, 0, -1));
  });
  def(['masukan', 'input'], (args, named, line) {
    arity(args, 1, 1, 'masukan', line);
    return it.host.input(it.text(args.single));
  });
  def(['slider', 'kontrol', 'control'], (args, named, line) {
    arity(args, 1, 1, 'slider', line);
    return SNum(it.host.control(it.text(args.single)));
  });
  def(['waktu', 'time'], (args, named, line) => it.globals.vars['sim_time'] ?? const SNum(0, _second));

  // ------------------------------------------------------------------------------------------------- collections

  def(['rentang', 'range'], (args, named, line) {
    arity(args, 1, 3, 'rentang', line);
    var start = 0, end = 0, step = 1;
    if (args.length == 1) {
      end = it.integer(args[0], line, 'batas');
    } else {
      start = it.integer(args[0], line, 'awal');
      end = it.integer(args[1], line, 'batas');
      if (args.length == 3) step = it.integer(args[2], line, 'langkah');
    }
    if (step == 0) it.fail(tr('Langkah rentang tidak boleh nol.', 'The range step cannot be zero.'), line);
    final out = <Object?>[];
    for (var i = start; step > 0 ? i < end : i > end; i += step) {
      out.add(dimless(i.toDouble()));
      if (out.length > 10000000) it.fail(tr('Rentang terlalu besar.', 'The range is too large.'), line);
    }
    return SList(out);
  });
  def(['jumlah', 'sum'], (args, named, line) {
    arity(args, 1, 1, 'jumlah', line);
    Object? total = const SNum(0);
    for (final v in items(args.single, line, 'jumlah')) {
      total = it.binary('+', total, v, line);
    }
    return total;
  });
  def(['rata_rata', 'average', 'mean'], (args, named, line) {
    arity(args, 1, 1, 'rata_rata', line);
    final list = items(args.single, line, 'rata_rata');
    if (list.isEmpty) it.fail(tr('Rata-rata dari list kosong.', 'The average of an empty list.'), line);
    Object? total = const SNum(0);
    for (final v in list) {
      total = it.binary('+', total, v, line);
    }
    return it.binary('/', total, SNum(list.length.toDouble()), line);
  });

  List<Object?> sorted(List<Object?> list, Map<String, Object?> named, int line) {
    final key = named['kunci'] ?? named['key'];
    final reverse = it.truthy(named['terbalik'] ?? named['reverse']);
    final out = List<Object?>.of(list);
    int compare(Object? a, Object? b) {
      final x = key == null ? a : it.callValue(key, [a], const {}, line);
      final y = key == null ? b : it.callValue(key, [b], const {}, line);
      if (x is SNum && y is SNum) return x.v.compareTo(y.v);
      if (x is String && y is String) return x.compareTo(y);
      it.fail(tr('Tidak bisa mengurutkan ${it.typeName(x)} dengan ${it.typeName(y)}.', '${it.typeName(x)} and ${it.typeName(y)} cannot be sorted together.'), line);
    }

    out.sort(compare);
    return reverse ? out.reversed.toList() : out;
  }

  def(['urutkan', 'sorted'], (args, named, line) => SList(sorted(items(args.single, line, 'urutkan'), named, line)));
  def(['dibalik', 'reversed'], (args, named, line) {
    final v = args.single;
    if (v is String) return v.split('').reversed.join();
    return SList(items(v, line, 'dibalik').reversed.toList());
  });
  def(['enumerasi', 'enumerate'], (args, named, line) {
    final list = items(args.first, line, 'enumerasi');
    final start = args.length > 1 ? it.integer(args[1], line, 'awal') : 0;
    return SList([for (var i = 0; i < list.length; i++) SList([dimless((i + start).toDouble()), list[i]])]);
  });
  def(['pasangkan', 'zip'], (args, named, line) {
    final lists = [for (final a in args) items(a, line, 'pasangkan')];
    if (lists.isEmpty) return SList([]);
    final count = lists.map((l) => l.length).reduce(math.min);
    return SList([for (var i = 0; i < count; i++) SList([for (final l in lists) l[i]])]);
  });
  def(['semua', 'all'], (args, named, line) => items(args.single, line, 'semua').every(it.truthy));
  def(['ada_yang', 'any'], (args, named, line) => items(args.single, line, 'ada_yang').any(it.truthy));
  def(['peta', 'map'], (args, named, line) {
    arity(args, 2, 2, 'peta', line);
    return SList([for (final v in items(args[1], line, 'peta')) it.callValue(args[0], [v], const {}, line)]);
  });
  def(['saring', 'filter'], (args, named, line) {
    arity(args, 2, 2, 'saring', line);
    return SList([for (final v in items(args[1], line, 'saring')) if (it.truthy(it.callValue(args[0], [v], const {}, line))) v]);
  });
  def(['kurangi', 'reduce'], (args, named, line) {
    arity(args, 2, 3, 'kurangi', line);
    final list = items(args[1], line, 'kurangi');
    var acc = args.length == 3 ? args[2] : (list.isEmpty ? null : list.first);
    for (final v in args.length == 3 ? list : list.skip(1)) {
      acc = it.callValue(args[0], [acc, v], const {}, line);
    }
    return acc;
  });
  def(['list'], (args, named, line) => SList(args.isEmpty ? [] : List.of(items(args.single, line, 'list'))));
  def(['map_baru', 'dict'], (args, named, line) {
    final m = SMap();
    named.forEach((k, v) => m.map[k] = v);
    return m;
  });

  // -------------------------------------------------------------------------------------------- bits, low level

  int toInt(Object? v, int line) => it.integer(v, line, 'operasi bit');
  def(['hex'], (args, named, line) {
    final x = toInt(args.first, line);
    final width = args.length > 1 ? it.integer(args[1], line, 'lebar') : 0;
    return '0x${x.toRadixString(16).toUpperCase().padLeft(width, '0')}';
  });
  def(['bin'], (args, named, line) {
    final x = toInt(args.first, line);
    final width = args.length > 1 ? it.integer(args[1], line, 'lebar') : 0;
    return '0b${x.toRadixString(2).padLeft(width, '0')}';
  });
  def(['oct'], (args, named, line) => '0o${toInt(args.single, line).toRadixString(8)}');
  def(['bit'], (args, named, line) {
    arity(args, 2, 2, 'bit', line);
    return (toInt(args[0], line) >> toInt(args[1], line)) & 1 == 1;
  });
  def(['setel_bit', 'set_bit'], (args, named, line) => dimless((toInt(args[0], line) | (1 << toInt(args[1], line))).toDouble()));
  def(['hapus_bit', 'clear_bit'], (args, named, line) => dimless((toInt(args[0], line) & ~(1 << toInt(args[1], line))).toDouble()));
  def(['balik_bit', 'toggle_bit'], (args, named, line) => dimless((toInt(args[0], line) ^ (1 << toInt(args[1], line))).toDouble()));
  for (final (name, bits, signed) in const [('u8', 8, false), ('i8', 8, true), ('u16', 16, false), ('i16', 16, true), ('u32', 32, false), ('i32', 32, true)]) {
    def([name], (args, named, line) {
      var x = toInt(args.single, line) & ((1 << bits) - 1);
      if (signed && x >= (1 << (bits - 1))) x -= 1 << bits;
      return dimless(x.toDouble());
    });
  }

  // ------------------------------------------------------------------------------------------------------ errors

  def(['galat', 'error'], (args, named, line) => throw SaktiThrow(args.isEmpty ? 'galat' : args.single, line));

  // ------------------------------------------------------------------------------------- methods of built-in values

  final listMethods = <String, String>{
    'tambah': 'add', 'add': 'add', 'append': 'add',
    'sisip': 'insert', 'insert': 'insert',
    'hapus': 'remove', 'remove': 'remove',
    'hapus_di': 'remove_at', 'remove_at': 'remove_at',
    'ambil': 'pop', 'pop': 'pop',
    'indeks': 'index', 'index': 'index',
    'berisi': 'contains', 'contains': 'contains',
    'salin': 'copy', 'copy': 'copy',
    'urutkan': 'sort', 'sort': 'sort',
    'balik': 'reverse', 'reverse': 'reverse',
    'kosongkan': 'clear', 'clear': 'clear',
    'panjang': 'length', 'length': 'length',
    'gabung': 'join', 'join': 'join',
    'perluas': 'extend', 'extend': 'extend',
    'hitung': 'count', 'count': 'count',
  };
  final mapMethods = <String, String>{
    'kunci': 'keys', 'keys': 'keys',
    'nilai': 'values', 'values': 'values',
    'pasangan': 'items', 'items': 'items',
    'ada': 'has', 'has': 'has',
    'ambil': 'get', 'get': 'get',
    'hapus': 'remove', 'remove': 'remove',
    'salin': 'copy', 'copy': 'copy',
    'panjang': 'length', 'length': 'length',
    'kosongkan': 'clear', 'clear': 'clear',
    'gabung': 'merge', 'merge': 'merge',
  };
  final textMethods = <String, String>{
    'besar': 'upper', 'upper': 'upper',
    'kecil': 'lower', 'lower': 'lower',
    'pisah': 'split', 'split': 'split',
    'ganti': 'replace', 'replace': 'replace',
    'mulai_dengan': 'starts_with', 'starts_with': 'starts_with',
    'berakhir_dengan': 'ends_with', 'ends_with': 'ends_with',
    'rapikan': 'trim', 'trim': 'trim',
    'cari': 'find', 'find': 'find',
    'berisi': 'contains', 'contains': 'contains',
    'panjang': 'length', 'length': 'length',
    'ulang': 'repeat', 'repeat': 'repeat',
    'huruf': 'chars', 'chars': 'chars',
    'gabung': 'join', 'join': 'join',
    'isi_kiri': 'pad_left', 'pad_left': 'pad_left',
    'isi_kanan': 'pad_right', 'pad_right': 'pad_right',
  };

  it.builtinMethod = (target, name, line) {
    SNative method(NativeFn fn) => SNative(name, fn);
    if (target is SList) {
      final m = listMethods[name];
      final list = target.items;
      return switch (m) {
        'add' => method((a, _, l) {
            list.addAll(a);
            return null;
          }),
        'insert' => method((a, _, l) {
            arity(a, 2, 2, name, l);
            var i = it.integer(a[0], l, 'indeks');
            if (i < 0) i += list.length;
            list.insert(i.clamp(0, list.length), a[1]);
            return null;
          }),
        'remove' => method((a, _, l) {
            final i = list.indexWhere((x) => valueEquals(x, a.single));
            if (i < 0) it.fail(tr('${it.repr(a.single)} tidak ada di list.', '${it.repr(a.single)} is not in the list.'), l);
            list.removeAt(i);
            return null;
          }),
        'remove_at' => method((a, _, l) {
            var i = it.integer(a.single, l, 'indeks');
            if (i < 0) i += list.length;
            if (i < 0 || i >= list.length) it.fail(tr('Indeks ${a.single} di luar jangkauan.', 'The index ${a.single} is out of range.'), l);
            return list.removeAt(i);
          }),
        'pop' => method((a, _, l) {
            if (list.isEmpty) it.fail(tr('List kosong.', 'The list is empty.'), l);
            if (a.isEmpty) return list.removeLast();
            var i = it.integer(a.single, l, 'indeks');
            if (i < 0) i += list.length;
            return list.removeAt(i);
          }),
        'index' => method((a, _, l) {
            final i = list.indexWhere((x) => valueEquals(x, a.single));
            return dimless(i.toDouble());
          }),
        'contains' => method((a, _, l) => list.any((x) => valueEquals(x, a.single))),
        'count' => method((a, _, l) => dimless(list.where((x) => valueEquals(x, a.single)).length.toDouble())),
        'copy' => method((a, _, l) => SList(List.of(list))),
        'sort' => method((a, named, l) {
            final s = sorted(list, named, l);
            list
              ..clear()
              ..addAll(s);
            return null;
          }),
        'reverse' => method((a, _, l) {
            final r = list.reversed.toList();
            list
              ..clear()
              ..addAll(r);
            return null;
          }),
        'clear' => method((a, _, l) {
            list.clear();
            return null;
          }),
        'length' => method((a, _, l) => dimless(list.length.toDouble())),
        'join' => method((a, _, l) => list.map(it.text).join(a.isEmpty ? '' : it.text(a.single))),
        'extend' => method((a, _, l) {
            list.addAll(items(a.single, l, name));
            return null;
          }),
        _ => null,
      };
    }
    if (target is SMap) {
      final m = mapMethods[name];
      final map = target.map;
      return switch (m) {
        'keys' => method((a, _, l) => SList(map.keys.toList())),
        'values' => method((a, _, l) => SList(map.values.toList())),
        'items' => method((a, _, l) => SList([for (final e in map.entries) SList([e.key, e.value])])),
        'has' => method((a, _, l) => map.containsKey(a.single)),
        'get' => method((a, _, l) => map.containsKey(a.first) ? map[a.first] : (a.length > 1 ? a[1] : null)),
        'remove' => method((a, _, l) => map.remove(a.single)),
        'copy' => method((a, _, l) => SMap()..map.addAll(map)),
        'length' => method((a, _, l) => dimless(map.length.toDouble())),
        'clear' => method((a, _, l) {
            map.clear();
            return null;
          }),
        'merge' => method((a, _, l) {
            final other = a.single;
            if (other is! SMap) it.fail(tr('gabung butuh map.', 'merge needs a map.'), l);
            map.addAll(other.map);
            return null;
          }),
        _ => null,
      };
    }
    if (target is String) {
      final m = textMethods[name];
      final s = target;
      return switch (m) {
        'upper' => method((a, _, l) => s.toUpperCase()),
        'lower' => method((a, _, l) => s.toLowerCase()),
        'split' => method((a, _, l) => SList(a.isEmpty ? s.trim().split(RegExp(r'\s+')) : s.split(it.text(a.single)))),
        'replace' => method((a, _, l) => s.replaceAll(it.text(a[0]), it.text(a[1]))),
        'starts_with' => method((a, _, l) => s.startsWith(it.text(a.single))),
        'ends_with' => method((a, _, l) => s.endsWith(it.text(a.single))),
        'trim' => method((a, _, l) => s.trim()),
        'find' => method((a, _, l) => dimless(s.indexOf(it.text(a.single)).toDouble())),
        'contains' => method((a, _, l) => s.contains(it.text(a.single))),
        'length' => method((a, _, l) => dimless(s.length.toDouble())),
        'repeat' => method((a, _, l) => s * it.integer(a.single, l, 'jumlah')),
        'chars' => method((a, _, l) => SList(s.split(''))),
        'join' => method((a, _, l) => items(a.single, l, name).map(it.text).join(s)),
        'pad_left' => method((a, _, l) => s.padLeft(it.integer(a[0], l, 'lebar'), a.length > 1 ? it.text(a[1]) : ' ')),
        'pad_right' => method((a, _, l) => s.padRight(it.integer(a[0], l, 'lebar'), a.length > 1 ? it.text(a[1]) : ' ')),
        _ => null,
      };
    }
    return null;
  };
}

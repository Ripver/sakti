import 'dart:math' as math;

import 'ast.dart';
import 'builtins.dart';
import 'errors.dart';
import 'host.dart';
import 'parser.dart';
import 'units.dart';
import 'values.dart';

/// An error that stops the program outright: "coba ... tangkap" cannot catch it (a runaway loop, too deep recursion).
class SaktiFatal extends SaktiError {
  SaktiFatal(super.message, {super.line});
}

/// A value thrown with "lempar".
class SaktiThrow implements Exception {
  SaktiThrow(this.value, this.line);
  final Object? value;
  final int line;
}

class _Break {
  const _Break();
}

class _Continue {
  const _Continue();
}

class _Return {
  _Return(this.value);
  final Object? value;
}

const _thisKey = r'$this';
const _ownerKey = r'$owner';

/// Runs Sakti programs.
class Interpreter {
  Interpreter({SaktiHost? host, this.maxSteps = 20000000, this.english = false, int seed = 42}) : host = host ?? ConsoleHost(), _random = math.Random(seed) {
    _installBuiltins();
    _runPrelude();
  }

  final SaktiHost host;

  /// How many statements one run (or one device step) may execute before it is stopped as a runaway.
  int maxSteps;

  /// Show true/false/none in English rather than benar/salah/kosong.
  final bool english;

  final Env globals = Env();
  final math.Random _random;
  int _steps = 0;
  int _depth = 0;

  // Device state. Null outside a device program.
  List<String> stateNames = const [];
  String? state;
  bool deviceMode = false;

  /// Called when "jadi" changes the state, so the device can run its "saat masuk" handlers.
  void Function(String from, String to)? onBecome;

  /// Called when a device block (saat, setiap) is met; outside a device it is an error.
  void Function(Stmt block)? onDeviceBlock;

  /// Runs a whole program from the top.
  /// Reads and runs a whole program. Errors are written in English when [english] is set.
  void run(String source) => withLanguage(english, () => runProgram(parse(source)));

  void runProgram(Program program) => withLanguage(english, () {
        _steps = 0;
        _top(program.statements);
      });

  /// Runs [statements] in the global scope, counting steps afresh (one device step).
  void runStep(List<Stmt> statements) {
    _steps = 0;
    _top(statements);
  }

  /// Top-level statements. A `kembalikan` (return) here ends the program, or this device step, early; `berhenti`
  /// and `lanjut` outside a loop are mistakes.
  void _top(List<Stmt> statements) {
    for (final s in statements) {
      try {
        exec(s, globals);
      } on _Return {
        return;
      } on _Break {
        _fail(tr('"berhenti" hanya bisa dipakai di dalam perulangan.', '"break" can only be used inside a loop.'), s.line);
      } on _Continue {
        _fail(tr('"lanjut" hanya bisa dipakai di dalam perulangan.', '"continue" can only be used inside a loop.'), s.line);
      }
    }
  }

  /// Simulation time, and the step since the last one, as seen by programs (waktu, dt).
  void setClock(double time, double dt) {
    globals.vars['dt'] = SNum(dt, const Dim(0, 0, 1));
    globals.vars['waktu_simulasi'] = SNum(time, const Dim(0, 0, 1));
    globals.vars['sim_time'] = SNum(time, const Dim(0, 0, 1));
  }

  // ------------------------------------------------------------------------------------------------- statements

  void exec(Stmt s, Env env) {
    if (++_steps > maxSteps) {
      throw SaktiFatal(tr('Program berjalan terlalu lama (lebih dari $maxSteps langkah). Mungkin ada perulangan yang tidak pernah berhenti.', 'The program ran too long (more than $maxSteps steps). There may be a loop that never stops.'), line: s.line);
    }
    switch (s) {
      case ExprStmt():
        eval(s.expr, env);
      case Assign():
        _assignStatement(s, env);
      case VarDecl():
        if (env.constants.contains(s.name)) _fail(tr('"${s.name}" adalah konstanta dan tidak bisa dibuat ulang.', '"${s.name}" is a constant and cannot be created again.'), s.line);
        env.vars[s.name] = eval(s.value, env);
        if (s.constant) env.constants.add(s.name);
      case GlobalDecl():
        env.globals.addAll(s.names);
      case If():
        for (var i = 0; i < s.conditions.length; i++) {
          if (truthy(eval(s.conditions[i], env))) {
            _block(s.blocks[i], env);
            return;
          }
        }
        if (s.otherwise != null) _block(s.otherwise!, env);
      case While():
        while (truthy(eval(s.condition, env))) {
          if (_loopBody(s.body, env)) break;
        }
      case Repeat():
        final count = _int(eval(s.count, env), s.line, 'jumlah ulangan');
        for (var i = 0; i < count; i++) {
          if (_loopBody(s.body, env)) break;
        }
      case ForRange():
        _forRange(s, env);
      case ForEach():
        _forEach(s, env);
      case Break():
        throw const _Break();
      case Continue():
        throw const _Continue();
      case Pass():
        break;
      case Return():
        throw _Return(s.value == null ? null : eval(s.value!, env));
      case FunctionDef():
        _define(env, s.name, SFunc(s.name, s.params, s.body, env), s.line);
      case ClassDef():
        _classDef(s, env);
      case Try():
        _try(s, env);
      case Throw():
        throw SaktiThrow(eval(s.value, env), s.line);
      case Match():
        final subject = eval(s.subject, env);
        for (var i = 0; i < s.cases.length; i++) {
          if (s.cases[i].any((c) => valueEquals(eval(c, env), subject))) {
            _block(s.bodies[i], env);
            return;
          }
        }
        if (s.otherwise != null) _block(s.otherwise!, env);
      case Assert():
        if (!truthy(eval(s.condition, env))) {
          final message = s.message == null ? '' : ': ${text(eval(s.message!, env))}';
          _fail(tr('Pastikan gagal$message', 'Assertion failed$message'), s.line);
        }
      case StatesDecl():
        stateNames = s.names;
        state ??= s.names.first;
      case WhenBlock() || EveryBlock():
        if (onDeviceBlock == null) _fail(tr('"saat" dan "setiap" hanya bisa dipakai di program device.', '"when" and "every" can only be used in a device program.'), s.line);
        onDeviceBlock!(s);
      case Become():
        _become(s, env);
      case Connect():
        final closed = s.condition == null ? true : truthy(eval(s.condition!, env));
        host.connect(s.a, s.b, closed);
      case Output():
        final volts = _plain(eval(s.volts, env), s.line, 'tegangan keluaran');
        final hertz = s.hertz == null ? 0.0 : _plain(eval(s.hertz!, env), s.line, 'frekuensi keluaran');
        host.output(s.terminals, volts, hertz);
      case Show():
        final screen = s.screen == null ? 1 : _int(eval(s.screen!, env), s.line, 'nomor layar');
        host.show(screen, text(eval(s.value, env)));
      case ImageStmt():
        host.image(s.value == null ? (state ?? '') : text(eval(s.value!, env)));
      default:
        _fail(tr('Perintah ini belum didukung.', 'This statement is not supported yet.'), s.line);
    }
  }

  void _block(List<Stmt> body, Env env) {
    for (final s in body) {
      exec(s, env);
    }
  }

  /// Runs a loop body once. Returns true when the loop should stop ("berhenti").
  bool _loopBody(List<Stmt> body, Env env) {
    try {
      _block(body, env);
    } on _Break {
      return true;
    } on _Continue {
      return false;
    }
    return false;
  }

  void _forRange(ForRange s, Env env) {
    final from = _num(eval(s.from, env), s.line, 'nilai awal');
    final to = _num(eval(s.to, env), s.line, 'nilai akhir');
    final dim = from.d.isNone ? to.d : from.d;
    var step = s.step == null ? SNum(from.v <= to.v ? 1 : -1, dim) : _num(eval(s.step!, env), s.line, 'langkah');
    if (step.d.isNone && !dim.isNone) step = SNum(step.v, dim);
    if (step.v == 0) _fail(tr('Langkah perulangan tidak boleh nol.', 'The loop step cannot be zero.'), s.line);
    final count = ((to.v - from.v) / step.v + 1e-9).floor();
    for (var i = 0; i <= count; i++) {
      _assignName(s.name, SNum(from.v + i * step.v, dim), env, s.line);
      if (_loopBody(s.body, env)) break;
    }
  }

  void _forEach(ForEach s, Env env) {
    final source = eval(s.iterable, env);
    Iterable<Object?> items;
    if (source is SList) {
      items = List.of(source.items);
    } else if (source is SMap) {
      items = s.names.length == 2 ? source.map.entries.map((e) => SList([e.key, e.value])).toList() : source.map.keys.toList();
    } else if (source is String) {
      items = source.split('');
    } else {
      _fail(tr('"untuk ... dalam" butuh list, map, atau teks, bukan ${typeName(source)}.', '"for ... in" needs a list, map or text, not ${typeName(source)}.'), s.line);
    }
    for (final item in items) {
      if (s.names.length == 1) {
        _assignName(s.names.single, item, env, s.line);
      } else {
        if (item is! SList || item.items.length != s.names.length) _fail(tr('Setiap elemen harus punya ${s.names.length} nilai untuk ${s.names.join(', ')}.', 'Each item must have ${s.names.length} values for ${s.names.join(', ')}.'), s.line);
        for (var i = 0; i < s.names.length; i++) {
          _assignName(s.names[i], item.items[i], env, s.line);
        }
      }
      if (_loopBody(s.body, env)) break;
    }
  }

  void _try(Try s, Env env) {
    try {
      try {
        _block(s.body, env);
      } on SaktiThrow catch (thrown) {
        if (s.handler == null) rethrow;
        if (s.errorName != null) env.vars[s.errorName!] = thrown.value;
        _block(s.handler!, env);
      } on SaktiFatal {
        rethrow;
      } on SaktiError catch (error) {
        if (s.handler == null) rethrow;
        if (s.errorName != null) env.vars[s.errorName!] = error.message;
        _block(s.handler!, env);
      }
    } finally {
      if (s.finalizer != null) _block(s.finalizer!, env);
    }
  }

  void _classDef(ClassDef s, Env env) {
    SClass? parent;
    if (s.parent != null) {
      final p = eval(s.parent!, env);
      if (p is! SClass) _fail(tr('Kelas induk harus sebuah kelas, bukan ${typeName(p)}.', 'A parent class must be a class, not ${typeName(p)}.'), s.line);
      parent = p;
    }
    final cls = SClass(s.name, parent);
    final classEnv = Env(env);
    for (final member in s.body) {
      switch (member) {
        case FunctionDef():
          cls.methods[member.name] = SFunc(member.name, member.params, member.body, env, owner: cls);
        case Assign() when member.targets.length == 1 && member.targets.single is Name && member.op == '=':
          cls.statics[(member.targets.single as Name).name] = eval(member.values.single, classEnv);
        case VarDecl():
          cls.statics[member.name] = eval(member.value, classEnv);
        case Pass():
          break;
        default:
          _fail(tr('Di dalam kelas hanya boleh ada fungsi (method) dan nilai awal.', 'A class can only hold functions (methods) and starting values.'), member.line);
      }
    }
    _define(env, s.name, cls, s.line);
  }

  void _become(Become s, Env env) {
    final name = _stateNameOf(s.state, env);
    if (stateNames.isNotEmpty && !stateNames.contains(name)) {
      _fail(tr('Keadaan "$name" tidak ada. Keadaan yang ada: ${stateNames.join(', ')}.', 'There is no state "$name". The states are: ${stateNames.join(', ')}.'), s.line);
    }
    final from = state ?? '';
    state = name;
    if (from != name) onBecome?.call(from, name);
  }

  /// The state named by "jadi ...": a bare state name is that name (not "is the device in it"), also inside
  /// "a jika x selain itu b".
  String _stateNameOf(Expr target, Env env) {
    if (target is Name && (stateNames.contains(target.name) || (stateNames.isNotEmpty && env.find(target.name) == null))) return target.name;
    if (target is Ternary) return _stateNameOf(truthy(eval(target.condition, env)) ? target.then : target.otherwise, env);
    return text(eval(target, env));
  }

  void _define(Env env, String name, Object? value, int line) {
    if (env.constants.contains(name)) _fail(tr('"$name" adalah konstanta dan tidak bisa diubah.', '"$name" is a constant and cannot be changed.'), line);
    env.vars[name] = value;
  }

  void _assignName(String name, Object? value, Env env, int line) {
    if (env.globals.contains(name)) {
      final root = env.root;
      if (root.constants.contains(name)) _fail(tr('"$name" adalah konstanta dan tidak bisa diubah.', '"$name" is a constant and cannot be changed.'), line);
      root.vars[name] = value;
      return;
    }
    final owner = env.find(name);
    if (owner != null && owner.constants.contains(name)) _fail(tr('"$name" adalah konstanta dan tidak bisa diubah.', '"$name" is a constant and cannot be changed.'), line);
    (owner ?? env).vars[name] = value;
  }

  void _assignStatement(Assign s, Env env) {
    if (s.op != '=') {
      final target = s.targets.single;
      final current = eval(target, env);
      final value = binary(s.op.substring(0, s.op.length - 1), current, eval(s.values.single, env), s.line);
      _store(target, value, env, s.line);
      return;
    }
    final values = [for (final v in s.values) eval(v, env)];
    if (s.targets.length == values.length) {
      for (var i = 0; i < values.length; i++) {
        _store(s.targets[i], values[i], env, s.line);
      }
      return;
    }
    if (values.length == 1 && values.single is SList && (values.single as SList).items.length == s.targets.length) {
      final items = (values.single as SList).items;
      for (var i = 0; i < items.length; i++) {
        _store(s.targets[i], items[i], env, s.line);
      }
      return;
    }
    _fail(tr('Jumlah variabel (${s.targets.length}) dan nilai (${values.length}) tidak sama.', 'The number of variables (${s.targets.length}) and values (${values.length}) differ.'), s.line);
  }

  void _store(Expr target, Object? value, Env env, int line) {
    switch (target) {
      case Name():
        _assignName(target.name, value, env, line);
      case Member():
        final object = eval(target.target, env);
        if (object is SInstance) {
          object.fields[target.name] = value;
        } else if (object is SClass) {
          object.statics[target.name] = value;
        } else {
          _fail(tr('Atribut hanya bisa diisi pada objek, bukan ${typeName(object)}.', 'Attributes can only be set on objects, not on ${typeName(object)}.'), line);
        }
      case Index():
        final object = eval(target.target, env);
        final key = eval(target.index, env);
        if (object is SList) {
          final i = _index(key, object.items.length, line);
          object.items[i] = value;
        } else if (object is SMap) {
          object.map[key] = value;
        } else {
          _fail(tr('Elemen hanya bisa diisi pada list atau map, bukan ${typeName(object)}.', 'Items can only be set in a list or map, not in ${typeName(object)}.'), line);
        }
      default:
        _fail(tr('Tidak bisa menyimpan nilai ke sini.', 'A value cannot be stored here.'), line);
    }
  }

  // ------------------------------------------------------------------------------------------------ expressions

  Object? eval(Expr e, Env env) {
    switch (e) {
      case NumberLit():
        if (e.unit == null) return SNum(e.value);
        final (factor, dim) = _parseUnit(e.unit!, e.line);
        return SNum(e.value * factor, dim);
      case StringLit():
        if (e.parts.length == 1 && e.parts.single is String) return e.parts.single;
        final buf = StringBuffer();
        for (final part in e.parts) {
          buf.write(part is String ? part : text(eval(part as Expr, env)));
        }
        return buf.toString();
      case BoolLit():
        return e.value;
      case NoneLit():
        return null;
      case Name():
        return _lookup(e, env);
      case ThisExpr():
        final self = env.find(_thisKey);
        if (self == null) _fail(tr('"ini" hanya bisa dipakai di dalam method kelas.', '"this" can only be used inside a class method.'), e.line);
        return self.vars[_thisKey];
      case SuperExpr():
        final selfEnv = env.find(_thisKey);
        final ownerEnv = env.find(_ownerKey);
        if (selfEnv == null || ownerEnv == null) _fail(tr('"induk" hanya bisa dipakai di dalam method kelas.', '"super" can only be used inside a class method.'), e.line);
        final owner = ownerEnv.vars[_ownerKey] as SClass;
        final method = owner.parent?.findMethod(e.member);
        if (method == null) _fail(tr('Kelas induk tidak punya method "${e.member}".', 'The parent class has no method "${e.member}".'), e.line);
        return SBound(selfEnv.vars[_thisKey] as SInstance, method);
      case ListLit():
        return SList([for (final item in e.items) eval(item, env)]);
      case MapLit():
        final map = SMap();
        for (var i = 0; i < e.keys.length; i++) {
          map.map[eval(e.keys[i], env)] = eval(e.values[i], env);
        }
        return map;
      case Unary():
        return _unary(e.op, eval(e.operand, env), e.line);
      case Binary():
        return binary(e.op, eval(e.left, env), eval(e.right, env), e.line);
      case Compare():
        var left = eval(e.operands.first, env);
        for (var i = 0; i < e.ops.length; i++) {
          final right = eval(e.operands[i + 1], env);
          if (!_compare(e.ops[i], left, right, e.line)) return false;
          left = right;
        }
        return true;
      case Logical():
        final left = eval(e.left, env);
        if (e.op == 'and') return truthy(left) ? eval(e.right, env) : left;
        return truthy(left) ? left : eval(e.right, env);
      case Ternary():
        return truthy(eval(e.condition, env)) ? eval(e.then, env) : eval(e.otherwise, env);
      case Call():
        final callee = eval(e.callee, env);
        final args = [for (final a in e.args) eval(a, env)];
        final named = {for (final entry in e.named.entries) entry.key: eval(entry.value, env)};
        return callValue(callee, args, named, e.line);
      case Index():
        return _getIndex(eval(e.target, env), eval(e.index, env), e.line);
      case Slice():
        return _slice(e, env);
      case Member():
        return _getMember(eval(e.target, env), e.name, e.line);
      case Lambda():
        return SFunc('fungsi', e.params, null, env, expr: e.body);
      case Reading():
        return switch (e.kind) {
          'current' => SNum(host.current(e.a, e.b), const Dim(1)),
          'voltage' => SNum(host.voltage(e.a, e.b), const Dim(0, 1)),
          _ => SNum(host.frequency(e.a, e.b), const Dim(0, 0, -1)),
        };
      case DeviceValue():
        final name = text(eval(e.name, env));
        return e.kind == 'input' ? host.input(name) : SNum(host.control(name));
    }
    _fail(tr('Ekspresi ini belum didukung.', 'This expression is not supported yet.'), e.line);
  }

  Object? _lookup(Name e, Env env) {
    final owner = env.find(e.name);
    if (owner != null) return owner.vars[e.name];
    // A state name stands for "the device is in this state".
    if (stateNames.contains(e.name)) return state == e.name;
    if (e.name == 'keadaan' || e.name == 'state') return state;
    final close = _closest(e.name, _visibleNames(env));
    _fail(tr('"${e.name}" belum dibuat.${close == null ? '' : ' Mungkin maksudnya "$close"?'}', '"${e.name}" has not been created.${close == null ? '' : ' Did you mean "$close"?'}'), e.line);
  }

  Iterable<String> _visibleNames(Env env) sync* {
    Env? e = env;
    while (e != null) {
      yield* e.vars.keys.where((k) => !k.startsWith(r'$'));
      e = e.parent;
    }
    yield* stateNames;
  }

  static String? _closest(String name, Iterable<String> names) {
    String? best;
    var bestScore = 3;
    for (final candidate in names) {
      final d = _distance(name.toLowerCase(), candidate.toLowerCase());
      if (d < bestScore) {
        bestScore = d;
        best = candidate;
      }
    }
    return best;
  }

  static int _distance(String a, String b) {
    if ((a.length - b.length).abs() > 2) return 99;
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
      for (var j = 1; j <= b.length; j++) {
        cur[j] = math.min(math.min(cur[j - 1] + 1, prev[j] + 1), prev[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1));
      }
      prev = cur;
    }
    return prev[b.length];
  }

  Object? _slice(Slice e, Env env) {
    final target = eval(e.target, env);
    final length = target is SList ? target.items.length : (target is String ? target.length : -1);
    if (length < 0) _fail(tr('Potongan [a:b] hanya untuk list dan teks, bukan ${typeName(target)}.', 'A slice [a:b] only works on lists and text, not on ${typeName(target)}.'), e.line);
    final step = e.step == null ? 1 : _int(eval(e.step!, env), e.line, 'langkah potongan');
    if (step == 0) _fail(tr('Langkah potongan tidak boleh nol.', 'The slice step cannot be zero.'), e.line);
    int bound(Expr? x, int fallback) {
      if (x == null) return fallback;
      var i = _int(eval(x, env), e.line, 'batas potongan');
      if (i < 0) i += length;
      return step > 0 ? i.clamp(0, length) : i.clamp(-1, length - 1);
    }

    final start = bound(e.start, step > 0 ? 0 : length - 1);
    final end = bound(e.end, step > 0 ? length : -1);
    final indices = <int>[];
    for (var i = start; step > 0 ? i < end : i > end; i += step) {
      indices.add(i);
    }
    if (target is SList) return SList([for (final i in indices) target.items[i]]);
    final s = target as String;
    return indices.map((i) => s[i]).join();
  }

  // ------------------------------------------------------------------------------------------------- operators

  Object? _unary(String op, Object? v, int line) {
    switch (op) {
      case 'not':
        return !truthy(v);
      case '-':
        final n = _num(v, line, 'angka');
        return SNum(-n.v, n.d);
      case '+':
        return _num(v, line, 'angka');
      case '~':
        return SNum((~_int(v, line, 'operasi bit')).toDouble());
    }
    _fail(tr('Operator "$op" tidak dikenal.', 'The operator "$op" is not known.'), line);
  }

  /// Applies a binary operator, checking units.
  Object? binary(String op, Object? a, Object? b, int line) {
    if (op == '+') {
      if (a is String || b is String) return text(a) + text(b);
      if (a is SList && b is SList) return SList([...a.items, ...b.items]);
    }
    if (op == '*') {
      if (a is String && b is SNum) return a * _int(b, line, 'jumlah ulangan teks');
      if (a is SList && b is SNum) return SList([for (var i = 0; i < _int(b, line, 'jumlah ulangan list'); i++) ...a.items]);
    }
    if (op == 'xor' || op == '&' || op == '|' || op == '<<' || op == '>>') {
      final x = _int(a, line, 'operasi bit'), y = _int(b, line, 'operasi bit');
      final r = switch (op) { 'xor' => x ^ y, '&' => x & y, '|' => x | y, '<<' => x << y, _ => x >> y };
      return SNum(r.toDouble());
    }
    if (a is! SNum || b is! SNum) {
      _fail(tr('Operator "${_opName(op)}" tidak bisa dipakai untuk ${typeName(a)} dan ${typeName(b)}.', 'The operator "${_opName(op)}" cannot be used on ${typeName(a)} and ${typeName(b)}.'), line);
    }
    switch (op) {
      case '+' || '-':
        final dim = _sameDim(a, b, op == '+' ? 'menjumlahkan' : 'mengurangkan', line);
        return SNum(op == '+' ? a.v + b.v : a.v - b.v, dim);
      case '*':
        return SNum(a.v * b.v, a.d * b.d);
      case '/':
        if (b.v == 0) _fail(tr('Pembagian dengan nol.', 'Division by zero.'), line);
        return SNum(a.v / b.v, a.d / b.d);
      case '//':
        if (b.v == 0) _fail(tr('Pembagian dengan nol.', 'Division by zero.'), line);
        _sameDim(a, b, 'membagi bulat', line);
        return SNum((a.v / b.v).floorToDouble());
      case 'mod':
        if (b.v == 0) _fail(tr('Sisa bagi dengan nol.', 'Remainder of a division by zero.'), line);
        final dim = _sameDim(a, b, 'mencari sisa bagi', line);
        final r = a.v % b.v;
        return SNum(r, dim);
      case '^':
        if (!b.d.isNone) _fail(tr('Pangkat harus angka tanpa satuan.', 'A power must be a number without a unit.'), line);
        if (a.d.isNone) return SNum(math.pow(a.v, b.v).toDouble());
        if (b.v == 0.5) {
          final root = a.d.sqrt();
          if (root == null) _fail(tr('Akar dari satuan ${a.d} tidak punya satuan yang utuh.', 'The root of ${a.d} has no whole unit.'), line);
          return SNum(math.sqrt(a.v), root);
        }
        if (b.v != b.v.roundToDouble()) _fail(tr('Angka bersatuan hanya bisa dipangkatkan bilangan bulat.', 'A number with a unit can only be raised to a whole power.'), line);
        return SNum(math.pow(a.v, b.v).toDouble(), a.d.pow(b.v.round()));
    }
    _fail(tr('Operator "$op" tidak dikenal.', 'The operator "$op" is not known.'), line);
  }

  static String _opName(String op) => op == 'mod' ? 'mod' : op;

  /// Units of a sum: equal units, or a plain number taking the other's unit (50 is taken as 50 A next to 2 A).
  Dim _sameDim(SNum a, SNum b, String what, int line) {
    if (a.d == b.d) return a.d;
    if (a.d.isNone) return b.d;
    if (b.d.isNone) return a.d;
    _fail(tr('Satuan tidak cocok: tidak bisa $what ${a.d} dengan ${b.d}.', 'The units do not match: cannot ${phrase(what)} ${a.d} and ${b.d}.'), line);
  }

  bool _compare(String op, Object? a, Object? b, int line) {
    switch (op) {
      case '==':
        return valueEquals(a, b);
      case '!=':
        return !valueEquals(a, b);
      case 'in' || 'not in':
        bool inside;
        if (b is SList) {
          inside = b.items.any((x) => valueEquals(x, a));
        } else if (b is SMap) {
          inside = b.map.containsKey(a);
        } else if (b is String) {
          inside = b.contains(text(a));
        } else {
          _fail(tr('"dalam" butuh list, map, atau teks di sebelah kanan, bukan ${typeName(b)}.', '"in" needs a list, map or text on its right, not ${typeName(b)}.'), line);
        }
        return op == 'in' ? inside : !inside;
    }
    int order;
    if (a is SNum && b is SNum) {
      _sameDim(a, b, 'membandingkan', line);
      order = a.v.compareTo(b.v);
    } else if (a is String && b is String) {
      order = a.compareTo(b);
    } else {
      _fail(tr('Tidak bisa membandingkan ${typeName(a)} dengan ${typeName(b)}.', '${typeName(a)} cannot be compared with ${typeName(b)}.'), line);
    }
    return switch (op) { '<' => order < 0, '<=' => order <= 0, '>' => order > 0, _ => order >= 0 };
  }

  // -------------------------------------------------------------------------------------------- calls and access

  /// Calls a function, method, class (to make an object) or built-in.
  Object? callValue(Object? callee, List<Object?> args, Map<String, Object?> named, int line) {
    if (callee is SNative) return callee.fn(args, named, line);
    if (callee is SFunc) return _callFunc(callee, args, named, line, null);
    if (callee is SBound) return _callFunc(callee.func, args, named, line, callee.self);
    if (callee is SClass) {
      final object = SInstance(callee);
      final init = callee.findMethod('buat') ?? callee.findMethod('init');
      if (init != null) {
        _callFunc(init, args, named, line, object);
      } else {
        if (args.isNotEmpty) _fail(tr('Kelas ${callee.name} tidak punya method "buat", jadi hanya bisa dibuat dengan argumen bernama.', 'The class ${callee.name} has no "init" method, so it can only be made with named arguments.'), line);
        object.fields.addAll(named);
      }
      return object;
    }
    _fail(tr('${typeName(callee)} tidak bisa dipanggil seperti fungsi.', '${typeName(callee)} cannot be called like a function.'), line);
  }

  Object? _callFunc(SFunc f, List<Object?> args, Map<String, Object?> named, int line, SInstance? self) {
    if (++_depth > 400) {
      _depth = 0;
      throw SaktiFatal(tr('Rekursi terlalu dalam (fungsi memanggil dirinya lebih dari 400 kali).', 'The recursion went too deep (a function called itself more than 400 times).'), line: line);
    }
    try {
      final env = Env(f.closure);
      if (self != null) {
        env.vars[_thisKey] = self;
        env.vars[_ownerKey] = f.owner;
      }
      if (args.length > f.params.length) _fail(tr('Fungsi ${f.name} menerima paling banyak ${f.params.length} argumen, diberi ${args.length}.', 'The function ${f.name} takes at most ${f.params.length} arguments, and was given ${args.length}.'), line);
      for (var i = 0; i < f.params.length; i++) {
        final p = f.params[i];
        if (i < args.length) {
          if (named.containsKey(p.name)) _fail(tr('Argumen "${p.name}" diberi dua kali.', 'The argument "${p.name}" was given twice.'), line);
          env.vars[p.name] = args[i];
        } else if (named.containsKey(p.name)) {
          env.vars[p.name] = named[p.name];
        } else if (p.defaultValue != null) {
          env.vars[p.name] = eval(p.defaultValue!, env);
        } else {
          _fail(tr('Fungsi ${f.name} butuh argumen "${p.name}".', 'The function ${f.name} needs the argument "${p.name}".'), line);
        }
      }
      for (final key in named.keys) {
        if (!f.params.any((p) => p.name == key)) _fail(tr('Fungsi ${f.name} tidak punya parameter "$key".', 'The function ${f.name} has no parameter "$key".'), line);
      }
      if (f.expr != null) return eval(f.expr!, env);
      try {
        _block(f.body!, env);
      } on _Return catch (r) {
        return r.value;
      } on _Break {
        _fail(tr('"berhenti" hanya bisa dipakai di dalam perulangan.', '"break" can only be used inside a loop.'), line);
      } on _Continue {
        _fail(tr('"lanjut" hanya bisa dipakai di dalam perulangan.', '"continue" can only be used inside a loop.'), line);
      }
      return null;
    } finally {
      _depth--;
    }
  }

  Object? _getIndex(Object? target, Object? key, int line) {
    if (target is SList) return target.items[_index(key, target.items.length, line)];
    if (target is String) return target[_index(key, target.length, line)];
    if (target is SMap) {
      if (!target.map.containsKey(key)) _fail(tr('Kunci ${repr(key)} tidak ada di map.', 'The key ${repr(key)} is not in the map.'), line);
      return target.map[key];
    }
    _fail(tr('${typeName(target)} tidak punya elemen [..].', '${typeName(target)} has no items [..].'), line);
  }

  int _index(Object? key, int length, int line) {
    var i = _int(key, line, 'indeks');
    if (i < 0) i += length;
    if (i < 0 || i >= length) _fail(tr('Indeks ${text(key)} di luar jangkauan (panjangnya $length).', 'The index ${text(key)} is out of range (the length is $length).'), line);
    return i;
  }

  Object? _getMember(Object? target, String name, int line) {
    if (target is SInstance) {
      if (target.fields.containsKey(name)) return target.fields[name];
      final method = target.cls.findMethod(name);
      if (method != null) return SBound(target, method);
      SClass? c = target.cls;
      while (c != null) {
        if (c.statics.containsKey(name)) return c.statics[name];
        c = c.parent;
      }
      _fail(tr('Objek ${target.cls.name} tidak punya "$name".', 'The ${target.cls.name} object has no "$name".'), line);
    }
    if (target is SClass) {
      if (target.statics.containsKey(name)) return target.statics[name];
      final method = target.findMethod(name);
      if (method != null) return method;
      _fail(tr('Kelas ${target.name} tidak punya "$name".', 'The class ${target.name} has no "$name".'), line);
    }
    if (target is SNum) {
      switch (name) {
        case 'nilai' || 'value':
          return SNum(target.v);
        case 'satuan' || 'unit':
          return target.d.isNone ? '' : target.d.symbol;
      }
    }
    final method = builtinMethod(target, name, line);
    if (method != null) return method;
    _fail(tr('${typeName(target)} tidak punya "$name".', '${typeName(target)} has no "$name".'), line);
  }

  // ---------------------------------------------------------------------------------------------------- helpers

  bool truthy(Object? v) => switch (v) {
        null => false,
        bool b => b,
        SNum n => n.v != 0,
        String s => s.isNotEmpty,
        SList l => l.items.isNotEmpty,
        SMap m => m.map.isNotEmpty,
        _ => true,
      };

  Never _fail(String message, int line) => throw SaktiError(message, line: line);

  static String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  Never fail(String message, int line) => _fail(message, line);

  SNum _num(Object? v, int line, String what) {
    if (v is SNum) return v;
    if (v is bool) return SNum(v ? 1 : 0);
    _fail(tr('$what harus angka, bukan ${typeName(v)}.', '${_cap(phrase(what))} must be a number, not ${typeName(v)}.'), line);
  }

  SNum num(Object? v, int line, String what) => _num(v, line, what);

  int _int(Object? v, int line, String what) {
    final n = _num(v, line, what);
    if (!n.d.isNone) _fail(tr('$what harus angka tanpa satuan, bukan ${formatQuantity(n.v, n.d)}.', '${_cap(phrase(what))} must be a number without a unit, not ${formatQuantity(n.v, n.d)}.'), line);
    if (n.v != n.v.roundToDouble()) _fail(tr('$what harus bilangan bulat, bukan ${formatNumber(n.v)}.', '${_cap(phrase(what))} must be a whole number, not ${formatNumber(n.v)}.'), line);
    return n.v.round();
  }

  int integer(Object? v, int line, String what) => _int(v, line, what);

  /// A plain number in base units (for passing to the host).
  double _plain(Object? v, int line, String what) => _num(v, line, what).v;

  (double, Dim) _parseUnit(String unit, int line) {
    var factor = 1.0;
    var dim = Dim.none;
    var op = '*';
    for (final part in RegExp(r'[^*/]+|[*/]').allMatches(unit).map((m) => m.group(0)!)) {
      if (part == '*' || part == '/') {
        op = part;
        continue;
      }
      final def = kUnits[part];
      if (def == null) _fail(tr('Satuan "$part" tidak dikenal.', 'The unit "$part" is not known.'), line);
      if (op == '*') {
        factor *= def.factor;
        dim = dim * def.dim;
      } else {
        factor /= def.factor;
        dim = dim / def.dim;
      }
    }
    return (factor, dim);
  }

  (double, Dim) parseUnit(String unit, int line) => _parseUnit(unit, line);

  /// The name of a value's type, as shown in messages and by jenis().
  String typeName(Object? v) => switch (v) {
        null => english ? 'none' : 'kosong',
        bool _ => 'boolean',
        SNum n => n.d.isNone ? (english ? 'number' : 'angka') : (english ? 'number (${n.d})' : 'angka (${n.d})'),
        String _ => english ? 'text' : 'teks',
        SList _ => 'list',
        SMap _ => 'map',
        SFunc _ || SNative _ || SBound _ => english ? 'function' : 'fungsi',
        SClass c => english ? 'class ${c.name}' : 'kelas ${c.name}',
        SInstance o => o.cls.name,
        _ => '?',
      };

  /// How a value is written by tulis() and in strings.
  String text(Object? v) {
    switch (v) {
      case null:
        return english ? 'none' : 'kosong';
      case bool b:
        return b ? (english ? 'true' : 'benar') : (english ? 'false' : 'salah');
      case SNum n:
        return formatQuantity(n.v, n.d);
      case String s:
        return s;
      case SList l:
        return '[${l.items.map(repr).join(', ')}]';
      case SMap m:
        return '{${m.map.entries.map((e) => '${repr(e.key)}: ${repr(e.value)}').join(', ')}}';
      case SFunc f:
        return '<fungsi ${f.name}>';
      case SNative f:
        return '<fungsi ${f.name}>';
      case SBound b:
        return '<method ${b.func.name}>';
      case SClass c:
        return '<kelas ${c.name}>';
      case SInstance o:
        final custom = o.cls.findMethod('sebagai_teks') ?? o.cls.findMethod('to_text');
        if (custom != null) return text(_callFunc(custom, const [], const {}, 0, o));
        final fields = o.fields.entries.map((e) => '${e.key}=${repr(e.value)}').join(', ');
        return '${o.cls.name}($fields)';
    }
    return '?';
  }

  /// Like [text], but strings are quoted (inside lists and maps).
  String repr(Object? v) => v is String ? '"$v"' : text(v);

  /// Methods of lists, maps, texts and numbers; set up in builtins.dart.
  Object? Function(Object? target, String name, int line) builtinMethod = (target, name, line) => null;

  void _installBuiltins() => installSaktiBuiltins(this);

  void _runPrelude() {
    final program = parse(kPrelude);
    for (final s in program.statements) {
      exec(s, globals);
    }
    setClock(0, 0);
  }

  Object? randomUnit() => SNum(_random.nextDouble());
  int randomInt(int min, int max) => min + _random.nextInt(max - min + 1);
}

/// Parts of the standard library written in Sakti itself.
const kPrelude = '''
kelas PID:
    fungsi buat(kp, ki = 0, kd = 0, min = kosong, max = kosong):
        ini.kp = kp
        ini.ki = ki
        ini.kd = kd
        ini.min = min
        ini.max = max
        ini.integral = 0
        ini.galat_lalu = kosong

    fungsi hitung(target, terukur, selang = kosong):
        h = nilai(selang) jika selang != kosong selain itu nilai(dt)
        galat = nilai(target) - nilai(terukur)
        ini.integral = ini.integral + galat * h
        turunan = 0
        jika ini.galat_lalu != kosong dan h > 0:
            turunan = (galat - ini.galat_lalu) / h
        ini.galat_lalu = galat
        keluaran = ini.kp * galat + ini.ki * ini.integral + ini.kd * turunan
        jika ini.max != kosong dan keluaran > nilai(ini.max):
            ini.integral = ini.integral - galat * h
            keluaran = nilai(ini.max)
        jika ini.min != kosong dan keluaran < nilai(ini.min):
            ini.integral = ini.integral - galat * h
            keluaran = nilai(ini.min)
        kembalikan keluaran

    fungsi compute(target, measured, interval = kosong):
        kembalikan ini.hitung(target, measured, interval)

    fungsi atur_ulang():
        ini.integral = 0
        ini.galat_lalu = kosong

    fungsi reset():
        ini.atur_ulang()
''';

import 'ast.dart';
import 'errors.dart';
import 'host.dart';
import 'interpreter.dart';
import 'parser.dart';

/// A device programmed in Sakti, run step by step by a simulator.
///
/// The top of the program is split three ways:
/// * set-up, run once by [start]: `keadaan`, `simpan`/`tetap` variables, functions and classes;
/// * handlers, run when their moment comes: `saat diklik`, `saat masuk trip`, `saat <kondisi>`, `setiap 100 ms`;
/// * everything else, run on every [step].
class SaktiDevice {
  /// With [english], values print in English and errors are written in English.
  SaktiDevice(String source, {SaktiHost? host, int maxStepsPerTick = 200000, bool english = false})
      : interpreter = Interpreter(host: host, maxSteps: maxStepsPerTick, english: english),
        _program = withLanguage(english, () => parse(source)) {
    interpreter
      ..deviceMode = true
      ..onBecome = _entered
      ..onDeviceBlock = (block) => throw SaktiError(tr('"saat" dan "setiap" ditulis di tingkat paling luar, bukan di dalam blok lain.', '"when" and "every" go at the top level, not inside another block.'), line: block.line);
    for (final s in _program.statements) {
      switch (s) {
        case StatesDecl() || VarDecl(persistent: true) || VarDecl(constant: true) || FunctionDef() || ClassDef() || GlobalDecl():
          _setup.add(s);
        case WhenBlock():
          _handlers.add(s);
        case EveryBlock():
          _timers.add(_Timer(s));
        default:
          _loop.add(s);
      }
    }
  }

  final Interpreter interpreter;
  final Program _program;
  final List<Stmt> _setup = [];
  final List<WhenBlock> _handlers = [];
  final List<_Timer> _timers = [];
  final List<Stmt> _loop = [];
  final Map<WhenBlock, bool> _wasTrue = {};
  bool _started = false;
  double _time = 0;

  SaktiHost get host => interpreter.host;

  /// The current state, or null when the program declares none.
  String? get state => interpreter.state;

  /// The states the program declares.
  List<String> get states => interpreter.stateNames;

  /// Simulation time in seconds since [start].
  double get time => _time;

  /// A variable of the program, for inspection (and tests).
  Object? variable(String name) => interpreter.globals.vars[name];

  /// Runs the set-up and the "saat mulai" handlers.
  void start() => withLanguage(interpreter.english, _start);

  void _start() {
    if (_started) return;
    _started = true;
    interpreter.setClock(0, 0);
    interpreter.runStep(_setup);
    _fire('start');
  }

  /// Advances the device by [dt] seconds: timers, condition handlers, then the main part of the program.
  void step(double dt) => withLanguage(interpreter.english, () => _step(dt));

  void _step(double dt) {
    if (!_started) _start();
    _time += dt;
    interpreter.setClock(_time, dt);
    for (final timer in _timers) {
      timer.elapsed += dt;
      final period = interpreter.num(interpreter.eval(timer.block.period, interpreter.globals), timer.block.line, 'periode "setiap"').v;
      if (period <= 0) throw SaktiError(tr('Periode "setiap" harus lebih dari nol.', 'The "every" period must be more than zero.'), line: timer.block.line);
      var runs = 0;
      while (timer.elapsed + 1e-12 >= period && runs < 1000) {
        timer.elapsed -= period;
        runs++;
        interpreter.runStep(timer.block.body);
      }
    }
    for (final handler in _handlers.where((h) => h.event == 'condition')) {
      final now = interpreter.truthy(interpreter.eval(handler.condition!, interpreter.globals));
      final before = _wasTrue[handler] ?? false;
      _wasTrue[handler] = now;
      if (now && !before) interpreter.runStep(handler.body);
    }
    interpreter.runStep(_loop);
  }

  /// The user clicked the device.
  void click() => withLanguage(interpreter.english, () => _fire('clicked'));

  /// The user pressed (and holds) the device.
  void press() => withLanguage(interpreter.english, () => _fire('pressed'));

  /// The user let go of the device.
  void release() => withLanguage(interpreter.english, () => _fire('released'));

  void _fire(String event) {
    if (!_started && event != 'start') _start();
    for (final handler in _handlers.where((h) => h.event == event)) {
      interpreter.runStep(handler.body);
    }
  }

  void _entered(String from, String to) {
    for (final handler in _handlers.where((h) => h.event == 'enter' && h.argument == to)) {
      for (final s in handler.body) {
        interpreter.exec(s, interpreter.globals);
      }
    }
  }
}

class _Timer {
  _Timer(this.block);
  final EveryBlock block;
  double elapsed = 0;
}

/// Runs a whole Sakti program from the top (not a device) and returns what it printed.
/// With [english], values print in English (`true`, `none`, `text`) instead of Indonesian.
List<String> runSakti(String source, {int maxSteps = 20000000, bool english = false}) {
  final host = ConsoleHost();
  Interpreter(host: host, maxSteps: maxSteps, english: english).run(source);
  return host.printed;
}


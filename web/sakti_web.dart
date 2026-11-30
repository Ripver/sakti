// Sakti for the browser: compiled to JavaScript for the website's playground and demos.
//
//   dart compile js -O2 -o docs/assets/js/sakti.js web/sakti_web.dart
//
// It sets these functions on the page (all take and return JSON text):
//   saktiRun(code, english)             -> {"output": [...], "error": "..."|null}
//   saktiDeviceNew(code, english)       -> {"id": n} or {"error": "..."}
//   saktiDeviceStep(id, dt, inputs)     -> the device's state after one step
//   saktiDeviceClick(id)                -> the device's state after a click
// inputs: {"currents": {"1-2": 12}, "voltages": {...}, "controls": {...}, "inputs": ["RUN"], "watch": ["panas"]}

import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:sakti/sakti.dart';

final _devices = <int, (SaktiDevice, ConsoleHost)>{};
var _nextId = 1;

String _run(String code, bool english) {
  final host = ConsoleHost();
  try {
    Interpreter(host: host, maxSteps: 2000000, english: english).run(code);
    return jsonEncode({'output': host.printed, 'error': null});
  } on SaktiError catch (e) {
    return jsonEncode({'output': host.printed, 'error': e.toString()});
  }
}

String _deviceNew(String code, bool english) {
  try {
    final host = ConsoleHost();
    final device = SaktiDevice(code, host: host, english: english)..start();
    final id = _nextId++;
    _devices[id] = (device, host);
    return jsonEncode({'id': id});
  } on SaktiError catch (e) {
    return jsonEncode({'error': e.toString()});
  }
}

Map<String, Object?> _state(SaktiDevice device, ConsoleHost host, List<String> watch, [String? error]) => {
      'state': device.state,
      'states': device.states,
      'connections': host.connections,
      'screens': host.screens.map((k, v) => MapEntry('$k', v)),
      'outputs': host.outputs.map((k, v) => MapEntry(k, [v.$1, v.$2])),
      'picture': host.picture,
      'time': device.time,
      'vars': {for (final name in watch) name: _plain(device.variable(name))},
      'error': error,
    };

Object? _plain(Object? v) => switch (v) {
      SNum n => n.v,
      bool b => b,
      String s => s,
      null => null,
      _ => v.toString(),
    };

String _deviceStep(int id, double dt, String inputsJson) {
  final entry = _devices[id];
  if (entry == null) return jsonEncode({'error': 'Device tidak ada.'});
  final (device, host) = entry;
  final inputs = jsonDecode(inputsJson) as Map<String, dynamic>;
  void fill(Map<String, double> target, Object? source) {
    target.clear();
    if (source is Map) source.forEach((k, v) => target['$k'] = (v as num).toDouble());
  }

  fill(host.currents, inputs['currents']);
  fill(host.voltages, inputs['voltages']);
  fill(host.controls, inputs['controls']);
  host.inputs
    ..clear()
    ..addAll([for (final i in inputs['inputs'] as List? ?? const []) '$i']);
  final watch = [for (final w in inputs['watch'] as List? ?? const []) '$w'];
  try {
    device.step(dt);
    return jsonEncode(_state(device, host, watch));
  } on SaktiError catch (e) {
    return jsonEncode(_state(device, host, watch, e.toString()));
  }
}

String _deviceClick(int id) {
  final entry = _devices[id];
  if (entry == null) return jsonEncode({'error': 'Device tidak ada.'});
  final (device, host) = entry;
  try {
    device.click();
    return jsonEncode(_state(device, host, const []));
  } on SaktiError catch (e) {
    return jsonEncode(_state(device, host, const [], e.toString()));
  }
}

void main() {
  globalContext
    ..setProperty('saktiRun'.toJS, ((JSString code, JSBoolean? english) => _run(code.toDart, english?.toDart ?? false).toJS).toJS)
    ..setProperty('saktiDeviceNew'.toJS, ((JSString code, JSBoolean? english) => _deviceNew(code.toDart, english?.toDart ?? false).toJS).toJS)
    ..setProperty('saktiDeviceStep'.toJS, ((JSNumber id, JSNumber dt, JSString inputs) => _deviceStep(id.toDartInt, dt.toDartDouble, inputs.toDart).toJS).toJS)
    ..setProperty('saktiDeviceClick'.toJS, ((JSNumber id) => _deviceClick(id.toDartInt).toJS).toJS)
    ..setProperty('saktiVersion'.toJS, '0.1.0'.toJS);
}

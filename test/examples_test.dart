import 'dart:io';

import 'package:sakti/sakti.dart';
import 'package:test/test.dart';

void main() {
  final general = Directory('examples').listSync().whereType<File>().where((f) => f.path.endsWith('.skt')).toList();
  final devices = Directory('examples/device').listSync().whereType<File>().where((f) => f.path.endsWith('.skt')).toList();

  for (final file in general) {
    test('contoh ${file.uri.pathSegments.last} berjalan', () {
      expect(runSakti(file.readAsStringSync()), isNotEmpty);
    });
  }

  for (final file in devices) {
    test('contoh device ${file.uri.pathSegments.last} berjalan 30 detik tanpa error', () {
      final host = ConsoleHost()
        ..controls.addAll({'kecepatan': 40, 'waktu': 3, 'level': 95, 'setpoint': 60})
        ..inputs.addAll({'RUN', 'START'})
        ..voltages.addAll({'L-N': 230, 'A1-A2': 230, 'X1-X2': 24});
      final device = SaktiDevice(file.readAsStringSync(), host: host)..start();
      device.click();
      for (var i = 0; i < 300; i++) {
        device.step(0.1);
      }
    });
  }

  test('the MCB example trips on a short and its English twin behaves the same', () {
    for (final name in ['mcb.skt', 'mcb_english.skt']) {
      final host = ConsoleHost();
      final device = SaktiDevice(File('examples/device/$name').readAsStringSync(), host: host)..start();
      device.click();
      device.step(0.1);
      expect(host.connections['1-2'], isTrue, reason: name);
      host.currents['1-2'] = 80;
      device.step(0.1);
      expect(device.state, anyOf('trip', 'tripped'), reason: name);
    }
  });

  test('the timer example closes 15-18 after its set time', () {
    final host = ConsoleHost()
      ..controls['waktu'] = 3
      ..voltages['A1-A2'] = 230;
    final device = SaktiDevice(File('examples/device/timer_tunda_nyala.skt').readAsStringSync(), host: host)..start();
    for (var i = 0; i < 25; i++) {
      device.step(0.1);
    }
    expect(host.connections['15-18'], isFalse);
    for (var i = 0; i < 10; i++) {
      device.step(0.1);
    }
    expect(host.connections['15-18'], isTrue);
  });

  test('the flasher example toggles its lamp once a second', () {
    final host = ConsoleHost()..voltages['X1-X2'] = 24;
    final device = SaktiDevice(File('examples/device/lampu_kedip.skt').readAsStringSync(), host: host)..start();
    final seen = <String?>[];
    for (var i = 0; i < 40; i++) {
      device.step(0.1);
      seen.add(device.state);
    }
    expect(seen.where((s) => s == 'terang').length, closeTo(20, 2));
  });
}

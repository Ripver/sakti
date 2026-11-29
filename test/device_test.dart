import 'package:sakti/sakti.dart';
import 'package:test/test.dart';

const mcb = '''
# MCB 1 kutub, 10 A
keadaan: mati, nyala, trip
simpan panas = 0

saat diklik:
    jika nyala: jadi mati
    selain itu:
        jadi nyala
        panas = 0

sambung 1 ke 2 saat nyala

jika arus 1-2 > 50 A:
    jadi trip
panas = batasi(panas + (nilai(arus 1-2) ^ 2 - 100) * nilai(dt), 0, 1000)
jika panas > 400:
    jadi trip

gambar ikut keadaan
''';

void main() {
  test('an MCB written in Sakti switches on and off, trips at once on a short and slowly on overload', () {
    final host = ConsoleHost();
    final device = SaktiDevice(mcb, host: host)..start();
    expect(device.state, 'mati');
    device.step(0.1);
    expect(host.connections['1-2'], isFalse);
    expect(host.picture, 'mati');

    device.click();
    device.step(0.1);
    expect(device.state, 'nyala');
    expect(host.connections['1-2'], isTrue);

    // 12 A: 44 per second of heat over the 100 a 10 A breaker can carry; trips after about 9 s.
    host.currents['1-2'] = 12;
    for (var i = 0; i < 80; i++) {
      device.step(0.1);
    }
    expect(device.state, 'nyala', reason: '8 s at 12 A is not enough to trip');
    for (var i = 0; i < 20; i++) {
      device.step(0.1);
    }
    expect(device.state, 'trip');
    device.step(0.1);
    expect(host.connections['1-2'], isFalse, reason: 'a tripped breaker is open');

    // Reset and close again, then a short circuit trips it in one step.
    device.click();
    host.currents['1-2'] = 0;
    device.step(0.1);
    expect(device.state, 'nyala');
    host.currents['1-2'] = 300;
    device.step(0.1);
    expect(device.state, 'trip');
    expect(host.picture, 'trip');
  });

  test('timers, condition handlers and entering a state run at their moment', () {
    final host = ConsoleHost();
    final device = SaktiDevice('''
keadaan: diam, jalan
simpan detak = 0
simpan masuk = 0
simpan naik = 0

setiap 0.5 s:
    detak += 1

saat tegangan A1-A2 > 200 V:
    naik += 1
    jadi jalan

saat masuk jalan:
    masuk += 1

saat mulai:
    tulis("siap")
''', host: host)
      ..start();
    expect(host.printed, ['siap']);
    for (var i = 0; i < 20; i++) {
      device.step(0.1);
    }
    expect(device.variable('detak'), const SNum(4), reason: '2 s at one tick per 0.5 s');
    host.voltages['A1-A2'] = 230;
    device.step(0.1);
    device.step(0.1);
    expect(device.state, 'jalan');
    expect(device.variable('naik'), const SNum(1), reason: 'a condition handler runs when it becomes true, not on every step');
    expect(device.variable('masuk'), const SNum(1));
  });

  test('a VFD ramps its output frequency and voltage and shows it on its screen', () {
    final host = ConsoleHost();
    final device = SaktiDevice('''
simpan freq = 0 Hz

if input RUN:
    freq = ramp(freq, slider "kecepatan" * 1 Hz, 10 Hz/s)
else:
    freq = ramp(freq, 0 Hz, 10 Hz/s)

keluarkan 400 V * freq / 50 Hz, freq di U V W
tampil "F={bulat(freq, 1)}" di layar 1
''', host: host)
      ..start();
    host.inputs.add('RUN');
    host.controls['kecepatan'] = 50;
    for (var i = 0; i < 20; i++) {
      device.step(0.1);
    }
    expect(host.outputs['U']!.$2, closeTo(20, 1e-9), reason: '10 Hz/s for 2 s');
    expect(host.outputs['W']!.$1, closeTo(160, 1e-9));
    expect(host.screens[1], 'F=20 Hz');
    for (var i = 0; i < 50; i++) {
      device.step(0.1);
    }
    expect(host.outputs['V']!.$2, closeTo(50, 1e-9), reason: 'stops at the set speed');
    host.inputs.clear();
    for (var i = 0; i < 10; i++) {
      device.step(0.1);
    }
    expect(host.outputs['U']!.$2, closeTo(40, 1e-9), reason: 'ramps down when RUN goes off');
  });

  test('a PID loop brings a simple heater model to its set point', () {
    final device = SaktiDevice('''
simpan pengatur = PID(2, 0.5, 0, min = 0, max = 100)
simpan suhu = 25
daya = pengatur.hitung(60, suhu)
suhu = suhu + (daya * 0.05 - (suhu - 25) * 0.02) * nilai(dt) * 10
''')
      ..start();
    for (var i = 0; i < 600; i++) {
      device.step(0.1);
    }
    expect((device.variable('suhu') as SNum).v, closeTo(60, 1.0));
  });

  test('the device words work in English too', () {
    final host = ConsoleHost();
    final device = SaktiDevice('''
states: off, on
when clicked:
    if on: become off
    else: become on
connect 13 to 14 while on
show state on screen 2
image follows state
''', host: host)
      ..start();
    device.click();
    device.step(0.1);
    expect(host.connections['13-14'], isTrue);
    expect(host.screens[2], 'on');
    expect(host.picture, 'on');
  });

  test('a device that loops forever is stopped with a clear error, step by step', () {
    final device = SaktiDevice('selama benar:\n    x = 1', maxStepsPerTick: 5000)..start();
    expect(() => device.step(0.1), throwsA(isA<SaktiFatal>()));
  });

  test('becoming a state that does not exist is an error naming the states', () {
    final device = SaktiDevice('keadaan: a, b\njadi c')..start();
    expect(() => device.step(0.1), throwsA(isA<SaktiError>().having((e) => e.message, 'message', contains('a, b'))));
  });

  test('device readings also work as functions', () {
    final host = ConsoleHost()
      ..currents['1-2'] = 3
      ..voltages['L-N'] = 230
      ..inputs.add('RUN')
      ..controls['kecepatan'] = 40;
    final device = SaktiDevice('tampil "{arus("1", "2")} {tegangan("L", "N")} {masukan("RUN")} {slider("kecepatan")}"', host: host)..start();
    device.step(0.1);
    expect(host.screens[1], '3 A 230 V benar 40');
  });
}

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo/sakti-logo-light.svg">
    <img src="assets/logo/sakti-logo.svg" alt="" width="120">
  </picture>
</p>

<h1 align="center">Sakti</h1>

Sakti is a programming language written to read like plain sentences. Its keywords come in Indonesian and English, and the two can be mixed in one program. Numbers can carry units (`230 V`, `10 mA`, `50 Hz`), and Sakti checks them. A device layer lets a program describe how a component of an electrical simulator behaves: its states, which of its contacts are closed, what it reads from the circuit, what it puts out, and what its screen shows.

Sakti was made for [BuildWire](https://github.com/Ripver/buildwire), a simulator for control panels and PLCs, so that its users can program their own devices. The interpreter is a plain Dart package and has no dependency on BuildWire or Flutter.

**Documentation and a live playground (Indonesian): [ripver.github.io/sakti](https://ripver.github.io/sakti/)**

```
# A 10 A circuit breaker: trips at once on a short circuit, and slowly on overload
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
panas = batasi(panas + ((arus 1-2 / 10 A) ^ 2 - 1) * nilai(dt), 0, 100)
jika panas > 30:
    jadi trip

gambar ikut keadaan
```

The same program with English keywords is in [`examples/device/mcb_english.skt`](examples/device/mcb_english.skt).

## What the language has

- Variables, constants, blocks by indentation, comments.
- Numbers (64-bit, with hex, binary and octal literals), text with `{expression}` interpolation, booleans, `kosong`/`none`, lists, maps.
- Units on numbers: ampere, volt, watt, ohm, second, hertz, metre, gram, joule, farad, henry, kelvin, rpm and percent, with SI prefixes. Adding or comparing values with different units is an error.
- `jika`/`if`, `atau jika`/`elif`, `selain itu`/`else`, an inline `a jika x selain itu b`, and `pilih`/`match`.
- `selama`/`while`, `untuk ... dalam`/`for ... in`, `untuk ... dari ... sampai`/`for ... from ... to`, `ulangi n kali`/`repeat n times`, `berhenti`/`break`, `lanjut`/`continue`.
- Functions with default values, named arguments, short functions (`x => x * 2`), closures and recursion.
- Classes with constructors, methods, inheritance and `induk`/`super`.
- `coba`/`try`, `tangkap`/`catch`, `akhirnya`/`finally`, `lempar`/`throw`, `pastikan`/`assert`.
- Bitwise operators, shifts and fixed-width integers (`u8` to `i32`) for low-level work.
- A standard library for maths, text, lists, maps, units, ramps, filters, curve interpolation and a PID controller.
- Device statements: `keadaan`/`states`, `jadi`/`become`, `saat diklik`/`when clicked`, `saat masuk`/`when enter`, edge-triggered `saat <condition>`, `setiap`/`every`, `sambung`/`connect`, current, voltage and frequency readings, digital inputs, sliders, `keluarkan`/`output`, `tampil`/`show`, `gambar`/`image`.

Programs cannot touch files or the network. A program that loops forever, or recurses too deep, is stopped with a clear message.

## Running a program

```
git clone https://github.com/Ripver/sakti
cd sakti
dart pub get
dart run bin/sakti.dart jalankan examples/halo.skt
```

| Command | What it does |
|---|---|
| `sakti jalankan file.skt` (`run`) | runs a program |
| `sakti cek file.skt` (`check`) | checks the syntax without running |
| `sakti device file.skt 5` | runs a device program for 5 simulated seconds without a circuit |

## Using Sakti from Dart

```dart
import 'dart:io';

import 'package:sakti/sakti.dart';

void main() {
  // A whole program
  print(runSakti('tulis(12 V / 470 Ω)'));    // [25.5319 mA]

  // A device, stepped by a simulator
  final host = ConsoleHost();
  final mcb = SaktiDevice(File('examples/device/mcb.skt').readAsStringSync(), host: host)..start();
  mcb.click();
  host.currents['1-2'] = 12;
  mcb.step(0.1);
  print(host.connections['1-2']);            // true
}
```

A simulator implements `SaktiHost` to supply readings and receive what the device connects, outputs and shows.

## The website

The site in `docs/` is built by GitHub Pages. Its playground and demos run the real interpreter, compiled to JavaScript:

```
dart compile js -O2 -o docs/assets/js/sakti.js web/sakti_web.dart
```

## Tests

```
dart test
```

The tests cover the language, the device runtime, every example, and every code sample in the documentation: each ```` ```sakti ```` block in `docs/` is run and its output compared with the ```` ```keluaran ```` block after it.

## License

MIT. See [LICENSE](LICENSE).

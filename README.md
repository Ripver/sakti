<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo/sakti-logo-light.svg">
    <img src="assets/logo/sakti-logo.svg" alt="" width="120">
  </picture>
</p>

<h1 align="center">Sakti</h1>

<p align="center"><b>English</b> · <a href="README.id.md">Bahasa Indonesia</a></p>

Sakti is a programming language written to read like plain sentences. Its keywords come in Indonesian and English, and the two can be mixed in one program. Numbers can carry units (`230 V`, `10 mA`, `50 Hz`), and Sakti checks them. A device layer lets a program describe how a component of an electrical simulator behaves: its states, which of its contacts are closed, what it reads from the circuit, what it puts out, and what its screen shows.

Sakti was made for [BuildWire](https://github.com/Ripver/buildwire), a simulator for control panels and PLCs, so that its users can program their own devices. The interpreter is a plain Dart package and has no dependency on BuildWire or Flutter.

**Documentation and a live playground: [English](https://ripver.github.io/sakti/en/) · [Bahasa Indonesia](https://ripver.github.io/sakti/)**

```
# A 10 A circuit breaker: trips at once on a short circuit, and slowly on overload
states: off, on, tripped
var heat = 0

when clicked:
    if on: become off
    else:
        become on
        heat = 0

connect 1 to 2 while on

if current 1-2 > 50 A:
    become tripped
heat = clamp(heat + ((current 1-2 / 10 A) ^ 2 - 1) * value(dt), 0, 100)
if heat > 30:
    become tripped

image follows state
```

The same program with Indonesian keywords is in [`examples/device/mcb.skt`](examples/device/mcb.skt).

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

Programs cannot touch files or the network. A program that loops forever, or recurses too deep, is stopped with a clear message. Every message comes in Indonesian and in English.

## Running a program

```
git clone https://github.com/Ripver/sakti
cd sakti
dart pub get
dart run bin/sakti.dart run examples/halo.skt
```

| Command | What it does |
|---|---|
| `sakti run file.skt` (`jalankan`) | runs a program |
| `sakti check file.skt` (`cek`) | checks the syntax without running |
| `sakti device file.skt 5` | runs a device program for 5 simulated seconds without a circuit |

Add `--en` to any command for output and error messages in English (`Error on line 2: Division by zero.`). Without it they are in Indonesian (`Error di baris 2: Pembagian dengan nol.`).

## Using Sakti from Dart

```dart
import 'dart:io';

import 'package:sakti/sakti.dart';

void main() {
  // A whole program
  print(runSakti('print(12 V / 470 Ω)'));    // [25.5319 mA]
  print(runSakti('print(1 > 0)', english: true));    // [true]; errors in English too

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

The site in `docs/` is built by GitHub Pages, in Indonesian (`docs/`) and English (`docs/en/`). Its playground and demos run the real interpreter, compiled to JavaScript:

```
dart compile js -O2 -o docs/assets/js/sakti.js web/sakti_web.dart
```

## Tests

```
dart test
```

The tests cover the language, the device runtime, every example, and every code sample in the documentation, in both languages: each ```` ```sakti ```` block in `docs/` is run and its output compared with the ```` ```keluaran ```` or ```` ```output ```` block after it.

## License

MIT. See [LICENSE](LICENSE).

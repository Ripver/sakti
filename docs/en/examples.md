---
title: Examples
ref: examples
lang: en
---

# Examples

All examples are in the [`examples`](https://github.com/Ripver/sakti/tree/main/examples) folder and run as they are. Most use Indonesian keywords; `mcb_english.skt` shows the English ones.

## Programs

| File | Contents |
|---|---|
| [`halo.skt`](https://github.com/Ripver/sakti/blob/main/examples/halo.skt) | a first program: text, variables, Ohm's law with units |
| [`kalkulator_listrik.skt`](https://github.com/Ripver/sakti/blob/main/examples/kalkulator_listrik.skt) | load currents, choosing a breaker rating, cable voltage drop |
| [`kelas_beban.skt`](https://github.com/Ripver/sakti/blob/main/examples/kelas_beban.skt) | classes and inheritance: electrical loads and motors |
| [`bit.skt`](https://github.com/Ripver/sakti/blob/main/examples/bit.skt) | status registers, masks, a checksum, fixed-width integers |

```text
sakti run examples/kalkulator_listrik.skt
```

```text
Lampu ruang tamu: 60 W, arus 306.9 mA
Kulkas: 150 W, arus 767.26 mA
AC 1 PK: 840 W, arus 4.3 A
Pompa air: 250 W, arus 1.28 A
Total 1.3 kW, arus 6.65 A, MCB yang cocok 10 A
Motor 3 fasa 7.5 kW: arus 12.7 A, MCB 16 A
Jatuh tegangan 2.79 V (1.21 %)
```

## Devices

| File | Device | What it shows |
|---|---|---|
| [`mcb.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/mcb.skt) | 10 A circuit breaker | states, clicks, instant and thermal trips |
| [`mcb_english.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/mcb_english.skt) | the same breaker | English keywords |
| [`kontaktor.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/kontaktor.skt) | 3-pole contactor with auxiliary contacts | a coil with hysteresis, NO and NC contacts |
| [`timer_tunda_nyala.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/timer_tunda_nyala.skt) | on-delay timer | timing with `dt`, a slider, a screen |
| [`float_switch.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/float_switch.skt) | tank float switch | a level slider, hysteresis, a changeover contact |
| [`lampu_kedip.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/lampu_kedip.skt) | flashing lamp with two modes | `every`, clicking to change mode |
| [`vfd.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/vfd.skt) | variable frequency drive | `ramp`, constant V/f, forward and reverse, faults |
| [`soft_starter.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/soft_starter.skt) | soft starter | a start curve with `interpolate`, a bypass contact |
| [`pid_pemanas.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/pid_pemanas.skt) | PID temperature controller | `PID`, PWM, a heater model |

```text
sakti device examples/device/lampu_kedip.skt 3
```

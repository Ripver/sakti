---
title: Contoh
ref: examples
---

# Contoh

Semua contoh ada di folder [`examples`](https://github.com/Ripver/sakti/tree/main/examples) dan bisa dijalankan langsung.

## Program biasa

| File | Isi |
|---|---|
| [`halo.skt`](https://github.com/Ripver/sakti/blob/main/examples/halo.skt) | program pertama: teks, variabel, hukum Ohm dengan satuan |
| [`kalkulator_listrik.skt`](https://github.com/Ripver/sakti/blob/main/examples/kalkulator_listrik.skt) | arus beban, memilih rating MCB, jatuh tegangan kabel |
| [`kelas_beban.skt`](https://github.com/Ripver/sakti/blob/main/examples/kelas_beban.skt) | kelas dan pewarisan: beban listrik dan motor |
| [`bit.skt`](https://github.com/Ripver/sakti/blob/main/examples/bit.skt) | register status, masker, checksum, bilangan lebar tetap |

```text
sakti jalankan examples/kalkulator_listrik.skt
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

## Device

| File | Device | Yang dipelajari |
|---|---|---|
| [`mcb.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/mcb.skt) | MCB 10 A | keadaan, klik, trip seketika dan trip termal |
| [`mcb_english.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/mcb_english.skt) | MCB yang sama | kata kunci bahasa Inggris |
| [`kontaktor.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/kontaktor.skt) | kontaktor 3 kutub dengan kontak bantu | koil dengan histeresis, kontak NO dan NC |
| [`timer_tunda_nyala.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/timer_tunda_nyala.skt) | timer on-delay | menghitung waktu dengan `dt`, slider, layar |
| [`float_switch.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/float_switch.skt) | pelampung tandon | slider level, histeresis, kontak changeover |
| [`lampu_kedip.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/lampu_kedip.skt) | lampu kedip dua mode | `setiap`, klik untuk ganti mode |
| [`vfd.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/vfd.skt) | inverter (VFD) | `ramp`, V/f konstan, maju dan mundur, gangguan |
| [`soft_starter.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/soft_starter.skt) | soft starter | kurva start dengan `interpolasi`, kontak bypass |
| [`pid_pemanas.skt`](https://github.com/Ripver/sakti/blob/main/examples/device/pid_pemanas.skt) | pengendali suhu PID | `PID`, PWM, model pemanas |

```text
sakti device examples/device/lampu_kedip.skt 3
```

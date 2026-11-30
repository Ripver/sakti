<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo/sakti-logo-light.svg">
    <img src="assets/logo/sakti-logo.svg" alt="" width="120">
  </picture>
</p>

<h1 align="center">Sakti</h1>

<p align="center"><a href="README.md">English</a> · <b>Bahasa Indonesia</b></p>

Sakti adalah bahasa pemrograman yang dibuat supaya dibaca seperti kalimat biasa. Kata kuncinya ada dalam bahasa Indonesia dan Inggris, dan keduanya boleh dicampur dalam satu program. Angka boleh membawa satuan (`230 V`, `10 mA`, `50 Hz`), dan Sakti memeriksanya. Lapisan device membuat program bisa menjelaskan perilaku sebuah komponen di simulator listrik: keadaannya, kontak mana yang tersambung, apa yang dibaca dari rangkaian, apa yang dikeluarkan, dan apa yang tampil di layarnya.

Sakti dibuat untuk [BuildWire](https://github.com/Ripver/buildwire), simulator panel kontrol dan PLC, supaya penggunanya bisa memprogram device sendiri. Interpreternya paket Dart biasa dan tidak bergantung pada BuildWire atau Flutter.

**Dokumentasi dan playground: [Bahasa Indonesia](https://ripver.github.io/sakti/) · [English](https://ripver.github.io/sakti/en/)**

```
# MCB 10 A: trip seketika saat hubung singkat, dan pelan saat beban lebih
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

Program yang sama dengan kata kunci Inggris ada di [`examples/device/mcb_english.skt`](examples/device/mcb_english.skt).

## Isi bahasanya

- Variabel, konstanta, blok dengan indentasi, komentar.
- Angka (64 bit, dengan bentuk heksadesimal, biner, dan oktal), teks dengan sisipan `{ekspresi}`, boolean, `kosong`/`none`, list, map.
- Satuan pada angka: ampere, volt, watt, ohm, detik, hertz, meter, gram, joule, farad, henry, kelvin, rpm, dan persen, dengan awalan SI. Menjumlahkan atau membandingkan nilai dengan satuan berbeda adalah error.
- `jika`/`if`, `atau jika`/`elif`, `selain itu`/`else`, bentuk singkat `a jika x selain itu b`, dan `pilih`/`match`.
- `selama`/`while`, `untuk ... dalam`/`for ... in`, `untuk ... dari ... sampai`/`for ... from ... to`, `ulangi n kali`/`repeat n times`, `berhenti`/`break`, `lanjut`/`continue`.
- Fungsi dengan nilai bawaan, argumen bernama, fungsi singkat (`x => x * 2`), closure, dan rekursi.
- Kelas dengan konstruktor, method, pewarisan, dan `induk`/`super`.
- `coba`/`try`, `tangkap`/`catch`, `akhirnya`/`finally`, `lempar`/`throw`, `pastikan`/`assert`.
- Operator bit, geser, dan bilangan lebar tetap (`u8` sampai `i32`) untuk pekerjaan tingkat rendah.
- Pustaka standar untuk matematika, teks, list, map, satuan, ramp, filter, interpolasi kurva, dan pengendali PID.
- Perintah device: `keadaan`/`states`, `jadi`/`become`, `saat diklik`/`when clicked`, `saat masuk`/`when enter`, `saat <syarat>` yang berjalan saat syaratnya berubah jadi benar, `setiap`/`every`, `sambung`/`connect`, pembacaan arus, tegangan, dan frekuensi, masukan digital, slider, `keluarkan`/`output`, `tampil`/`show`, `gambar`/`image`.

Program tidak bisa membuka file atau jaringan. Program yang berputar terus atau rekursinya terlalu dalam dihentikan dengan pesan yang jelas.

## Menjalankan program

```
git clone https://github.com/Ripver/sakti
cd sakti
dart pub get
dart run bin/sakti.dart jalankan examples/halo.skt
```

| Perintah | Kegunaan |
|---|---|
| `sakti jalankan file.skt` (`run`) | menjalankan program |
| `sakti cek file.skt` (`check`) | memeriksa tata bahasa tanpa menjalankan |
| `sakti device file.skt 5` | menjalankan program device selama 5 detik simulasi tanpa rangkaian |

Tambahkan `--en` untuk hasil dan pesan error dalam bahasa Inggris.

## Memakai Sakti dari Dart

```dart
import 'dart:io';

import 'package:sakti/sakti.dart';

void main() {
  // Program biasa
  print(runSakti('tulis(12 V / 470 Ω)'));    // [25.5319 mA]

  // Device, dijalankan langkah demi langkah oleh simulator
  final host = ConsoleHost();
  final mcb = SaktiDevice(File('examples/device/mcb.skt').readAsStringSync(), host: host)..start();
  mcb.click();
  host.currents['1-2'] = 12;
  mcb.step(0.1);
  print(host.connections['1-2']);            // true
}
```

Simulator mengimplementasikan `SaktiHost` untuk memberikan pembacaan dan menerima apa yang disambung, dikeluarkan, dan ditampilkan device.

## Situs web

Situs di `docs/` dibangun oleh GitHub Pages, dalam bahasa Indonesia (`docs/`) dan Inggris (`docs/en/`). Playground dan demonya menjalankan interpreter yang asli, yang di-compile ke JavaScript:

```
dart compile js -O2 -o docs/assets/js/sakti.js web/sakti_web.dart
```

## Tes

```
dart test
```

Tesnya mencakup bahasa, runtime device, semua contoh, dan semua contoh kode di dokumentasi dalam dua bahasa: setiap blok ```` ```sakti ```` di `docs/` dijalankan, lalu hasilnya dibandingkan dengan blok ```` ```keluaran ```` atau ```` ```output ```` sesudahnya.

## Lisensi

MIT. Lihat [LICENSE](LICENSE).

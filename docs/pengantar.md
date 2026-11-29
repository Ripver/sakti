---
title: Pengantar
nav_order: 1
permalink: /pengantar.html
---

# Sakti

Sakti adalah bahasa pemrograman yang dibuat supaya **mudah dibaca seperti kalimat biasa**, tanpa mengorbankan kemampuan bahasa pemrograman sungguhan. Kata kuncinya boleh bahasa Indonesia, bahasa Inggris, atau campuran keduanya. Angka boleh membawa satuan (`230 V`, `10 mA`, `50 Hz`), dan Sakti memeriksa satuannya untukmu. Untuk simulator listrik seperti BuildWire, Sakti punya perintah khusus untuk membuat device: keadaan, kontak yang tersambung, pembacaan arus dan tegangan, keluaran, layar, dan timer.

```
# MCB 10 A dengan trip hubung singkat dan beban lebih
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

## Yang bisa dilakukan Sakti

| Bagian | Isi |
|---|---|
| Dasar | variabel, konstanta, komentar, blok dengan indentasi |
| Tipe data | angka (dengan atau tanpa satuan), teks, boolean, list, map, fungsi, objek, kosong |
| Satuan | ampere, volt, watt, ohm, detik, hertz, meter, joule, farad, henry, rpm, persen, dan awalan n µ m k M G |
| Alur | jika / atau jika / selain itu, bentuk singkat, pilih / kasus |
| Perulangan | selama, untuk ... dalam, untuk ... dari ... sampai ... langkah, ulangi ... kali, berhenti, lanjut |
| Fungsi | parameter bawaan, argumen bernama, fungsi singkat `=>`, closure, rekursi |
| Kelas | konstruktor, method, pewarisan, `induk`, cara objek ditampilkan |
| Error | coba / tangkap / akhirnya, lempar, pastikan |
| Tingkat rendah | heksadesimal, biner, operasi bit, geser, bilangan lebar tetap (u8, i16, ...) |
| Device | keadaan, saat diklik, saat masuk, saat (kondisi), setiap, sambung, arus/tegangan/frekuensi, masukan, slider, keluarkan, tampil, gambar |
| Keamanan | program tidak bisa membuka file atau internet; perulangan tanpa akhir dihentikan otomatis |

## Mulai dari mana

1. [Memulai](mulai.md): memasang Sakti dan menjalankan program pertama.
2. [Panduan](panduan/index.md): belajar Sakti dari dasar sampai membuat device, bab demi bab.
3. [Referensi](referensi/index.md): daftar lengkap kata kunci, operator, fungsi bawaan, satuan, dan tata bahasa.
4. [Contoh](contoh.md): program dan device siap pakai.

## Kata kunci dua bahasa

Setiap kata kunci punya bentuk Indonesia dan Inggris dengan arti yang sama, dan keduanya boleh dicampur dalam satu program:

```
jika suhu > 80:
    tulis("panas")
else:
    print("aman")
```

Daftar lengkapnya ada di [Kata kunci](referensi/kata-kunci.md).

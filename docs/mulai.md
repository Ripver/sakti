---
title: Memulai
nav_order: 2
---

# Memulai

## Di BuildWire

Sakti dibuat untuk pembuat device di [BuildWire](https://github.com/Ripver/buildwire), yang sedang dikembangkan. Setelah fitur itu dirilis, program device ditulis langsung di BuildWire tanpa memasang apa pun lagi. Sambil menunggu, program Sakti bisa dicoba lewat command line seperti di bawah.

## Di komputer, lewat command line

Sakti ditulis dengan Dart. Untuk menjalankan program `.skt` dari terminal:

1. Pasang [Dart SDK](https://dart.dev/get-dart) (atau Flutter, yang sudah berisi Dart).
2. Unduh Sakti:

   ```
   git clone https://github.com/Ripver/sakti
   cd sakti
   dart pub get
   ```

3. Jalankan sebuah program:

   ```
   dart run bin/sakti.dart jalankan examples/halo.skt
   ```

Perintah yang tersedia:

| Perintah | Kegunaan |
|---|---|
| `sakti jalankan file.skt` | menjalankan program dari atas ke bawah (`run` juga bisa) |
| `sakti cek file.skt` | memeriksa tata bahasa tanpa menjalankan (`check`) |
| `sakti device file.skt 5` | mensimulasikan program device selama 5 detik tanpa rangkaian, lalu menampilkan kontak, keluaran, dan layar |
| `sakti versi` | versi Sakti (`version`) |

Supaya bisa mengetik `sakti` saja, pasang sebagai perintah global:

```
dart pub global activate --source path .
sakti jalankan examples/halo.skt
```

## Program pertama

Buat file `halo.skt`:

```
tulis("Halo, Sakti!")

nama = "Rifqi"
tulis("Selamat datang, {nama}.")

tegangan = 12 V
hambatan = 470 Ω
arus = tegangan / hambatan
tulis("Arus:", bulat(arus, 2))
```

Jalankan:

```
sakti jalankan halo.skt
```

Hasilnya:

```
Halo, Sakti!
Selamat datang, Rifqi.
Arus: 25.53 mA
```

Perhatikan tiga hal:

- `tulis(...)` menampilkan nilai. Bentuk Inggrisnya `print(...)`.
- Teks di dalam `{...}` pada sebuah string diganti dengan nilainya.
- `12 V / 470 Ω` menghasilkan ampere, dan Sakti otomatis menampilkannya dengan awalan yang pas (`25.53 mA`).

## Kalau ada yang salah

Sakti menjelaskan kesalahannya dengan bahasa biasa, lengkap dengan nomor baris:

```
jika x > 0
    tulis(x)
```

```
Sintaks di baris 1: Di sini seharusnya ada ":" (awal blok), bukan akhir baris.
```

Nama yang salah ketik juga diberi saran:

```
tegangan_masuk = 230 V
tulis(tegangan_msuk)
```

```
Error di baris 2: "tegangan_msuk" belum dibuat. Mungkin maksudnya "tegangan_masuk"?
```

Lanjutkan ke [Panduan](panduan/index.md).

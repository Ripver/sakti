---
title: 11. Error
parent: Panduan
nav_order: 11
---

# Error

## Jenis kesalahan

- **Kesalahan tata bahasa** (`Sintaks`): program tidak bisa dibaca, misalnya titik dua yang lupa ditulis. Program tidak dijalankan sama sekali.
- **Kesalahan saat berjalan** (`Error`): program bisa dibaca, tetapi ada yang salah saat dijalankan, misalnya membagi dengan nol atau indeks di luar jangkauan.

Keduanya menyebutkan nomor baris dan menjelaskan masalahnya.

## coba, tangkap, akhirnya

Kesalahan saat berjalan bisa ditangani sendiri supaya program tidak berhenti.

```sakti
coba:
    hasil = 10 / 0
tangkap pesan:
    tulis("Tidak bisa:", pesan)
akhirnya:
    tulis("selesai mencoba")
```

```keluaran
Tidak bisa: Pembagian dengan nol.
selesai mencoba
```

| Indonesia | Inggris | Arti |
|---|---|---|
| `coba` | `try` | blok yang mungkin gagal |
| `tangkap nama` | `catch` | dijalankan kalau ada kesalahan; `nama` berisi pesannya (boleh tidak ditulis) |
| `akhirnya` | `finally` | selalu dijalankan, gagal atau tidak |

`tangkap` dan `akhirnya` boleh dipakai salah satu saja, atau keduanya.

## lempar

`lempar nilai` (Inggris: `throw`) menghentikan jalannya program dengan sebuah kesalahan buatan sendiri. Nilainya boleh apa saja: teks, angka, map, atau objek. Nilai itulah yang diterima oleh `tangkap`.

```sakti
fungsi pilih_kabel(arus):
    jika arus > 63 A:
        lempar "Arus {arus} terlalu besar untuk tabel ini"
    kembalikan "2.5 mm²" jika arus <= 20 A selain itu "10 mm²"

coba:
    tulis(pilih_kabel(16 A))
    tulis(pilih_kabel(100 A))
tangkap e:
    tulis("Gagal:", e)
```

```keluaran
2.5 mm²
Gagal: Arus 100 A terlalu besar untuk tabel ini
```

Fungsi `galat(pesan)` (Inggris: `error`) sama dengan `lempar pesan`, tetapi bisa dipakai di dalam ekspresi.

## pastikan

`pastikan syarat, pesan` (Inggris: `assert`) menghentikan program kalau syaratnya salah. Gunakan untuk memeriksa hal yang seharusnya selalu benar.

```text
tegangan = 400 V
pastikan tegangan <= 250 V, "tegangan terlalu tinggi untuk lampu ini"
```

```text
Error di baris 2: Pastikan gagal: tegangan terlalu tinggi untuk lampu ini
```

## Kesalahan yang tidak bisa ditangkap

Dua kesalahan selalu menghentikan program, bahkan di dalam `coba`:

- perulangan yang berjalan terlalu lama (kemungkinan tidak pernah berhenti), dan
- rekursi yang terlalu dalam (lebih dari 400 panggilan).

Ini supaya program yang macet tidak bisa membuat BuildWire ikut macet.

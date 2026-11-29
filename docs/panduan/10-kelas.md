---
title: 10. Kelas dan objek
parent: Panduan
nav_order: 10
---

# Kelas dan objek

Kelas adalah cetakan untuk membuat objek yang punya data sendiri (atribut) dan perilaku sendiri (method).

## Membuat kelas

```sakti
kelas Lampu:
    fungsi buat(nama, daya):
        ini.nama = nama
        ini.daya = daya
        ini.menyala = salah

    fungsi nyalakan():
        ini.menyala = benar

    fungsi arus(tegangan = 230 V):
        jika bukan ini.menyala:
            kembalikan 0 A
        kembalikan ini.daya / tegangan

h1 = Lampu("H1", 23 W)
h1.nyalakan()
tulis(h1.nama, h1.menyala, bulat(h1.arus(), 1))
```

```keluaran
H1 benar 100 mA
```

| Indonesia | Inggris | Arti |
|---|---|---|
| `kelas` | `class` | membuat kelas |
| `buat` | `init` | method yang dijalankan saat objek dibuat |
| `ini` | `this` | objek yang sedang dipakai, di dalam method |
| `induk` | `super` | method kelas induk, di dalam method |

- Objek dibuat dengan memanggil kelasnya seperti fungsi: `Lampu("H1", 23 W)`. Argumennya diteruskan ke `buat`.
- Atribut dibuat dengan mengisinya: `ini.nama = nama`. Atribut bisa ditambah kapan saja.
- Method ditulis seperti fungsi biasa di dalam kelas. `ini` tidak perlu ditulis sebagai parameter.

## Kelas tanpa buat

Kelas tanpa method `buat` bisa dibuat dengan argumen bernama, yang langsung menjadi atributnya. Cocok untuk data sederhana.

```sakti
kelas Titik:
    lewati

p = Titik(x = 3, y = 4)
tulis(akar(p.x ^ 2 + p.y ^ 2))
```

```keluaran
5
```

## Nilai milik kelas

Variabel yang diisi langsung di dalam kelas (di luar method) adalah milik kelas, dan bisa dibaca dari setiap objeknya.

```sakti
kelas MCB:
    kutub = 1
    fungsi buat(rating):
        ini.rating = rating

a = MCB(16 A)
tulis(a.kutub, a.rating, MCB.kutub)
```

```keluaran
1 16 A 1
```

## Pewarisan

Kelas boleh mewarisi kelas lain: `kelas Anak(Induk):`. Kelas anak punya semua method induknya, dan boleh menggantinya. Di dalam method, `induk.nama_method(...)` memanggil versi milik kelas induk.

```sakti
kelas Beban:
    fungsi buat(nama, daya):
        ini.nama = nama
        ini.daya = daya
    fungsi arus(tegangan):
        kembalikan ini.daya / tegangan

kelas Motor(Beban):
    fungsi buat(nama, daya, efisiensi):
        induk.buat(nama, daya)
        ini.efisiensi = efisiensi
    fungsi arus(tegangan):
        kembalikan induk.arus(tegangan) / ini.efisiensi

m = Motor("M1", 2.2 kW, 0.88)
tulis(m.nama, m.arus(400 V), jenis(m))
```

```keluaran
M1 6.25 A Motor
```

`jenis(objek)` menghasilkan nama kelasnya.

## Cara objek ditampilkan

Secara bawaan, objek ditampilkan dengan nama kelas dan atributnya. Buat method `sebagai_teks` (Inggris: `to_text`) untuk mengatur tampilannya sendiri.

```sakti
kelas Kabel:
    fungsi buat(luas, warna):
        ini.luas = luas
        ini.warna = warna

kelas KabelBernama:
    fungsi buat(luas, warna):
        ini.luas = luas
        ini.warna = warna
    fungsi sebagai_teks():
        kembalikan "NYA {ini.luas} mm² {ini.warna}"

tulis(Kabel(2.5, "merah"))
tulis(KabelBernama(2.5, "merah"))
```

```keluaran
Kabel(luas=2.5, warna="merah")
NYA 2.5 mm² merah
```

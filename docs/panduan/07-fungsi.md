---
title: 7. Fungsi
parent: Panduan
nav_order: 7
---

# Fungsi

## Membuat fungsi

`fungsi nama(parameter):` (Inggris: `function` atau `def`) membuat fungsi. `kembalikan nilai` (Inggris: `return`) mengakhiri fungsi dan memberikan hasilnya.

```sakti
fungsi daya(tegangan, arus):
    kembalikan tegangan * arus

tulis(daya(230 V, 5 A))
```

```keluaran
1.15 kW
```

Fungsi tanpa `kembalikan`, atau dengan `kembalikan` saja, menghasilkan `kosong`.

## Nilai bawaan

Parameter boleh punya nilai bawaan, dipakai kalau argumennya tidak diberikan. Parameter dengan nilai bawaan ditulis setelah yang tanpa nilai bawaan.

```sakti
fungsi arus_beban(daya, tegangan = 230 V, cos_phi = 1):
    kembalikan daya / (tegangan * cos_phi)

tulis(arus_beban(2300 W))
tulis(arus_beban(2300 W, 115 V))
```

```keluaran
10 A
20 A
```

## Argumen bernama

Argumen bisa diberikan dengan namanya, dalam urutan apa pun. Argumen tanpa nama ditulis lebih dulu.

```sakti
fungsi arus_beban(daya, tegangan = 230 V, cos_phi = 1):
    kembalikan daya / (tegangan * cos_phi)

tulis(arus_beban(2300 W, cos_phi = 0.5))
tulis(arus_beban(cos_phi = 0.8, daya = 1840 W, tegangan = 230 V))
```

```keluaran
20 A
10 A
```

Argumen yang kurang, berlebih, atau salah nama dijelaskan oleh pesan error, misalnya `Fungsi daya butuh argumen "arus".`

## Fungsi singkat

Fungsi yang hanya menghitung satu ekspresi bisa ditulis singkat dengan `=>`:

```sakti
kuadrat = (x) => x * x
tambah = (a, b) => a + b
ganda = x => x * 2
tulis(kuadrat(7), tambah(2, 3), ganda(21))
```

```keluaran
49 5 42
```

Kurung boleh tidak ditulis kalau parameternya cuma satu.

## Fungsi adalah nilai

Fungsi bisa disimpan di variabel, dimasukkan ke list, dan diberikan ke fungsi lain.

```sakti
fungsi terapkan(f, x):
    kembalikan f(x)

tulis(terapkan(x => x + 1, 41))
tulis(peta(x => x * 10, [1, 2, 3]))
tulis(saring(x => x > 2, [1, 2, 3, 4]))
tulis(kurangi((a, b) => a + b, [1, 2, 3, 4]))
```

```keluaran
42
[10, 20, 30]
[3, 4]
10
```

## Variabel di dalam fungsi

- Parameter dan variabel yang **baru dibuat** di dalam fungsi hanya ada di dalam fungsi itu.
- Mengisi variabel yang **sudah ada** di luar fungsi akan mengubah variabel luar itu.
- `global nama` memastikan `nama` adalah variabel paling luar, bahkan kalau belum ada.

```sakti
hitungan = 0
fungsi tambah_satu():
    hitungan = hitungan + 1

tambah_satu()
tambah_satu()
tulis(hitungan)

fungsi buat_total():
    global total
    total = 100
buat_total()
tulis(total)
```

```keluaran
2
100
```

## Closure

Fungsi yang dibuat di dalam fungsi lain tetap ingat variabel di sekitarnya, bahkan setelah fungsi luarnya selesai.

```sakti
fungsi pembuat_penghitung():
    n = 0
    fungsi berikutnya():
        n = n + 1
        kembalikan n
    kembalikan berikutnya

hitung = pembuat_penghitung()
hitung()
hitung()
tulis(hitung())
```

```keluaran
3
```

## Rekursi

Fungsi boleh memanggil dirinya sendiri.

```sakti
fungsi faktorial(n):
    jika n <= 1:
        kembalikan 1
    kembalikan n * faktorial(n - 1)

tulis(faktorial(10))
```

```keluaran
3628800
```

Kedalamannya dibatasi 400 panggilan; lebih dari itu, program dihentikan dengan pesan `Rekursi terlalu dalam`.

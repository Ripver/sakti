---
title: 8. List dan map
parent: Panduan
nav_order: 8
---

# List dan map

## List

List adalah urutan nilai di dalam `[ ]`. Isinya boleh campuran jenis.

```sakti
kontaktor = ["KM1", "KM2", "KM3"]
campur = [1, "dua", 3 A, benar, [4, 5]]
tulis(panjang(kontaktor), campur)
```

```keluaran
3 [1, "dua", 3 A, benar, [4, 5]]
```

### Indeks dan potongan

Elemen pertama ada di indeks `0`. Indeks negatif menghitung dari belakang: `-1` adalah elemen terakhir.

```sakti
a = ["a", "b", "c", "d", "e"]
tulis(a[0], a[2], a[-1])
```

```keluaran
a c e
```

`a[awal:akhir]` mengambil potongan dari `awal` sampai **sebelum** `akhir`. Bagian yang tidak ditulis berarti "dari awal" atau "sampai akhir". `a[::langkah]` meloncat, dan langkah negatif membalik urutan.

```sakti
a = ["a", "b", "c", "d", "e"]
tulis(a[1:3], a[:2], a[3:], a[::2], a[::-1])
```

```keluaran
["b", "c"] ["a", "b"] ["d", "e"] ["a", "c", "e"] ["e", "d", "c", "b", "a"]
```

Elemen bisa diganti lewat indeks:

```sakti
a = [1, 2, 3]
a[1] = 20
tulis(a)
```

```keluaran
[1, 20, 3]
```

### Method list

| Indonesia | Inggris | Kegunaan |
|---|---|---|
| `tambah(x, ...)` | `add`, `append` | menambah di akhir |
| `sisip(i, x)` | `insert` | menyisipkan di indeks `i` |
| `perluas(lain)` | `extend` | menambahkan semua isi list lain |
| `hapus(x)` | `remove` | menghapus elemen pertama yang sama dengan `x` |
| `hapus_di(i)` | `remove_at` | menghapus dan mengembalikan elemen di indeks `i` |
| `ambil()` / `ambil(i)` | `pop` | mengeluarkan elemen terakhir (atau di indeks `i`) |
| `indeks(x)` | `index` | indeks `x`, atau `-1` kalau tidak ada |
| `berisi(x)` | `contains` | apakah ada `x` |
| `hitung(x)` | `count` | berapa kali `x` muncul |
| `urutkan()` | `sort` | mengurutkan list itu sendiri (bisa `kunci=` dan `terbalik=`) |
| `balik()` | `reverse` | membalik urutan list itu sendiri |
| `salin()` | `copy` | salinan list |
| `kosongkan()` | `clear` | menghapus semua isi |
| `panjang()` | `length` | jumlah elemen |
| `gabung(pemisah)` | `join` | menggabung isinya jadi teks |

```sakti
a = [3, 1, 2]
a.tambah(5)
a.urutkan()
tulis(a, a.indeks(5), a.berisi(9))
terakhir = a.ambil()
tulis(terakhir, a, a.gabung("-"))
```

```keluaran
[1, 2, 3, 5] 3 salah
5 [1, 2, 3] 1-2-3
```

### Fungsi untuk list

| Indonesia | Inggris | Kegunaan |
|---|---|---|
| `panjang(a)` | `len` | jumlah elemen |
| `jumlah(a)` | `sum` | total semua elemen |
| `rata_rata(a)` | `average`, `mean` | rata-rata |
| `min(a)`, `max(a)` | | terkecil, terbesar (juga `min(x, y, ...)`) |
| `urutkan(a)` | `sorted` | list baru yang sudah urut (bisa `kunci=` dan `terbalik=`) |
| `dibalik(a)` | `reversed` | list baru dengan urutan terbalik |
| `enumerasi(a)` | `enumerate` | pasangan `[indeks, elemen]` |
| `pasangkan(a, b)` | `zip` | pasangan elemen dari beberapa list |
| `peta(f, a)` | `map` | hasil `f` untuk setiap elemen |
| `saring(f, a)` | `filter` | elemen yang membuat `f` benar |
| `kurangi(f, a, awal)` | `reduce` | menggabung semua elemen dengan `f` |
| `semua(a)` | `all` | apakah semua elemennya benar |
| `ada_yang(a)` | `any` | apakah ada elemen yang benar |

```sakti
arus = [2 A, 5 A, 3 A]
tulis(jumlah(arus), rata_rata(arus), max(arus))

motor = [["M1", 7.5 kW], ["M2", 2.2 kW], ["M3", 15 kW]]
untuk nama, daya dalam urutkan(motor, kunci = m => m[1], terbalik = benar):
    tulis(nama, daya)
```

```keluaran
10 A 3.33333 A 5 A
M3 15 kW
M1 7.5 kW
M2 2.2 kW
```

## Map

Map menyimpan pasangan `kunci: nilai` di dalam `{ }`. Kuncinya biasanya teks, tapi boleh nilai apa pun. Urutannya mengikuti urutan pengisian.

```sakti
rating = {"MCB": 10 A, "MCCB": 100 A}
rating["RCBO"] = 16 A
tulis(rating["MCB"], panjang(rating), "MCCB" dalam rating)
tulis(rating)
```

```keluaran
10 A 3 benar
{"MCB": 10 A, "MCCB": 100 A, "RCBO": 16 A}
```

Membaca kunci yang tidak ada adalah error. Pakai `ambil` dengan nilai cadangan kalau kuncinya mungkin tidak ada:

```sakti
rating = {"MCB": 10 A}
tulis(rating.ambil("ACB", "tidak ada"))
```

```keluaran
tidak ada
```

### Method map

| Indonesia | Inggris | Kegunaan |
|---|---|---|
| `kunci()` | `keys` | list semua kunci |
| `nilai()` | `values` | list semua nilai |
| `pasangan()` | `items` | list pasangan `[kunci, nilai]` |
| `ada(k)` | `has` | apakah kunci `k` ada |
| `ambil(k, cadangan)` | `get` | nilai kunci `k`, atau `cadangan` |
| `hapus(k)` | `remove` | menghapus dan mengembalikan nilai kunci `k` |
| `gabung(lain)` | `merge` | menambahkan isi map lain |
| `salin()` | `copy` | salinan map |
| `kosongkan()` | `clear` | menghapus semua isi |
| `panjang()` | `length` | jumlah pasangan |

```sakti
stok = {"MCB": 12, "kontaktor": 4}
stok.gabung({"TOR": 3})
untuk barang, jumlah_ada dalam stok:
    tulis(barang, jumlah_ada)
tulis(stok.kunci())
```

```keluaran
MCB 12
kontaktor 4
TOR 3
["MCB", "kontaktor", "TOR"]
```

## Salinan dan referensi

List dan map yang disimpan di dua variabel adalah **benda yang sama**. Mengubah lewat satu variabel ikut terlihat di variabel lain. Pakai `salin()` untuk membuat salinan terpisah.

```sakti
a = [1, 2]
b = a
c = a.salin()
a.tambah(3)
tulis(b, c)
```

```keluaran
[1, 2, 3] [1, 2]
```

---
title: 9. Teks
parent: Panduan
nav_order: 9
---

# Teks

## Menulis teks

Teks ditulis di antara `"..."` atau `'...'`. Teks yang panjangnya beberapa baris ditulis di antara tiga tanda kutip `"""..."""`.

```sakti
a = "kutip dua"
b = 'kutip satu, boleh berisi "kutip dua"'
c = """baris pertama
baris kedua"""
tulis(a)
tulis(b)
tulis(c)
```

```keluaran
kutip dua
kutip satu, boleh berisi "kutip dua"
baris pertama
baris kedua
```

## Menyisipkan nilai

Ekspresi apa pun di dalam `{...}` diganti dengan nilainya.

```sakti
V = 230 V
I = 4 A
tulis("Daya {V} x {I} = {V * I}")
```

```keluaran
Daya 230 V x 4 A = 920 W
```

## Karakter khusus

| Tulisan | Hasil |
|---|---|
| `\n` | baris baru |
| `\t` | tab |
| `\\` | garis miring terbalik |
| `\"` dan `\'` | tanda kutip |
| `\{` dan `\}` | kurung kurawal biasa (tidak menyisipkan nilai) |
| `°` atau `\u{1F600}` | karakter Unicode berdasarkan kodenya |

```sakti
tulis("satu\tdua")
tulis("suhu 25°C, kurung \{ ini \}")
```

```keluaran
satu	dua
suhu 25°C, kurung { ini }
```

## Indeks dan potongan

Teks bisa diindeks dan dipotong seperti list.

```sakti
t = "KONTAKTOR"
tulis(t[0], t[-1], t[0:3], t[::-1], panjang(t))
```

```keluaran
K R KON ROTKATNOK 9
```

## Method teks

| Indonesia | Inggris | Kegunaan |
|---|---|---|
| `besar()` | `upper` | huruf besar semua |
| `kecil()` | `lower` | huruf kecil semua |
| `rapikan()` | `trim` | membuang spasi di awal dan akhir |
| `pisah(pemisah)` | `split` | memecah jadi list; tanpa argumen, dipecah di spasi |
| `gabung(list)` | `join` | menggabung isi list dengan teks ini sebagai pemisah |
| `ganti(lama, baru)` | `replace` | mengganti semua `lama` dengan `baru` |
| `cari(x)` | `find` | posisi `x`, atau `-1` |
| `berisi(x)` | `contains` | apakah ada `x` |
| `mulai_dengan(x)` | `starts_with` | apakah diawali `x` |
| `berakhir_dengan(x)` | `ends_with` | apakah diakhiri `x` |
| `ulang(n)` | `repeat` | diulang `n` kali |
| `huruf()` | `chars` | list setiap huruf |
| `isi_kiri(lebar, isi)` | `pad_left` | ditambah di kiri sampai `lebar` |
| `isi_kanan(lebar, isi)` | `pad_right` | ditambah di kanan sampai `lebar` |
| `panjang()` | `length` | jumlah huruf |

```sakti
t = "  MCB 10 A  "
tulis(t.rapikan().kecil(), t.rapikan().pisah(), "L1,L2,L3".pisah(","))
tulis(", ".gabung(["a", "b"]), "KM-1".ganti("-", ""), "7".isi_kiri(3, "0"))
```

```keluaran
mcb 10 a ["MCB", "10", "A"] ["L1", "L2", "L3"]
a, b KM1 007
```

## Angka menjadi teks

`teks(x)` mengubah nilai apa pun menjadi teks. `teks(x, n)` membulatkan angka ke `n` angka di belakang koma, dan `bulat(x, n)` membulatkan tapi tetap angka.

```sakti
pi_kira = 3.14159
tulis(teks(pi_kira, 2), teks(12 V, 1), bulat(pi_kira, 3), bulat(12.3456 mA, 1))
```

```keluaran
3.14 12.0 V 3.142 12.3 mA
```

Untuk angka bersatuan, `bulat` membulatkan dalam satuan yang ditampilkan: `bulat(12.3456 mA, 1)` adalah `12.3 mA`.

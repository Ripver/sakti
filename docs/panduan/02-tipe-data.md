---
title: 2. Tipe data
parent: Panduan
nav_order: 2
---

# Tipe data

Setiap nilai di Sakti punya jenis. `jenis(x)` (Inggris: `type(x)`) memberitahu jenisnya.

| Jenis | Contoh |
|---|---|
| angka | `42`, `3.14`, `-7`, `1.5e3`, `0xFF` |
| angka bersatuan | `230 V`, `10 mA`, `50 Hz` |
| teks | `"halo"`, `'halo'` |
| boolean | `benar`, `salah` (Inggris: `true`, `false`) |
| kosong | `kosong` (Inggris: `none` atau `null`) |
| list | `[1, 2, 3]` |
| map | `{"MCB": 10, "MCCB": 100}` |
| fungsi | fungsi yang kamu buat atau fungsi bawaan |
| kelas dan objek | lihat [Kelas dan objek](10-kelas.md) |

```sakti
tulis(jenis(42), jenis(230 V), jenis("halo"), jenis(benar), jenis(kosong), jenis([1]), jenis({"a": 1}))
```

```keluaran
angka angka (V) teks boolean kosong list map
```

## Angka

Semua angka di Sakti adalah bilangan desimal 64 bit. Bilangan bulat tersimpan tepat sampai 2⁵³ (sekitar 9 kuadriliun), dan ditampilkan tanpa `.0`.

```sakti
tulis(7, 7.0, 7 / 2, 1.5e3, 2.5e-3)
tulis(1_000_000, 0xFF, 0b1010, 0o17)
```

```keluaran
7 7 3.5 1500 0.0025
1000000 255 10 15
```

- `1_000_000`: garis bawah boleh dipakai sebagai pemisah ribuan supaya mudah dibaca.
- `0xFF`, `0b1010`, `0o17`: heksadesimal, biner, dan oktal. Lihat [Tingkat rendah](12-tingkat-rendah.md).
- Angka di belakang koma ditampilkan sampai enam angka penting.

## Teks

Teks (string) ditulis di antara tanda kutip dua `"..."` atau kutip satu `'...'`. Bagian `{...}` di dalam teks diganti dengan nilai ekspresinya.

```sakti
panel = "PP-1"
tulis("Panel {panel} punya {2 + 3} MCB")
```

```keluaran
Panel PP-1 punya 5 MCB
```

Selengkapnya di bab [Teks](09-teks.md).

## Boolean

`benar` dan `salah` adalah hasil perbandingan dan pemeriksaan.

```sakti
tulis(5 > 3, 5 == 3, bukan benar)
```

```keluaran
benar salah salah
```

## kosong

`kosong` berarti "tidak ada nilai". Fungsi yang tidak mengembalikan apa-apa menghasilkan `kosong`.

```sakti
x = kosong
tulis(x, x == kosong)
```

```keluaran
kosong benar
```

## List dan map

List adalah urutan nilai. Map adalah pasangan kunci dan nilai.

```sakti
fasa = ["L1", "L2", "L3"]
rating = {"MCB": 10, "MCCB": 100}
tulis(fasa[0], rating["MCCB"])
```

```keluaran
L1 100
```

Selengkapnya di bab [List dan map](08-koleksi.md).

## Benar atau salah dalam kondisi

Di dalam `jika`, `selama`, dan operator logika, setiap nilai dianggap benar atau salah:

| Dianggap salah | Dianggap benar |
|---|---|
| `salah`, `kosong`, `0` (dengan atau tanpa satuan), teks kosong `""`, list kosong `[]`, map kosong `{}` | semua yang lain |

```sakti
daftar = []
jika bukan daftar:
    tulis("daftar masih kosong")
```

```keluaran
daftar masih kosong
```

## Mengubah jenis

| Fungsi | Hasil |
|---|---|
| `angka(x)` / `number(x)` | angka dari teks atau boolean; teks boleh membawa satuan: `angka("10 mA")` |
| `teks(x)` / `text(x)` | teks dari nilai apa pun; `teks(x, 2)` membulatkan ke 2 angka di belakang koma |
| `list(x)` | list dari teks (per huruf), map (kuncinya), atau list lain (salinan) |

```sakti
tulis(angka("12.5") + 1, angka("10 mA"), teks(3.14159, 2), list("abc"))
```

```keluaran
13.5 10 mA 3.14 ["a", "b", "c"]
```

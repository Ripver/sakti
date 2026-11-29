---
title: Fungsi bawaan
parent: Referensi
nav_order: 2
---

# Fungsi bawaan

Setiap fungsi bisa dipanggil dengan nama Indonesia atau Inggrisnya. Argumen dalam `[ ]` boleh tidak diberikan.

## Masukan dan keluaran

| Indonesia | Inggris | Kegunaan |
|---|---|---|
| `tulis(nilai, ..., [pemisah = " "])` | `print(..., [sep])` | menampilkan nilai |

## Jenis dan konversi

| Indonesia | Inggris | Kegunaan |
|---|---|---|
| `jenis(x)` | `type` | nama jenis nilai |
| `angka(x)` | `number` | angka dari teks (boleh bersatuan) atau boolean |
| `teks(x, [desimal])` | `text`, `str` | teks dari nilai; dengan `desimal`, dibulatkan |
| `list(x)` | `list` | list dari teks, map, atau list |
| `map_baru(k = v, ...)` | `dict` | map dari argumen bernama |

## Matematika

| Indonesia | Inggris | Kegunaan |
|---|---|---|
| `mutlak(x)` | `abs` | nilai mutlak |
| `bulat(x, [desimal])` | `round` | pembulatan (dalam satuan yang ditampilkan) |
| `bawah(x)` | `floor` | pembulatan ke bawah |
| `atas(x)` | `ceil` | pembulatan ke atas |
| `min(...)`, `max(...)` | | terkecil, terbesar dari argumen atau sebuah list |
| `batasi(x, bawah, atas)` | `clamp` | menjaga `x` di rentang |
| `akar(x)` | `sqrt` | akar kuadrat (satuan ikut diakar kalau bisa) |
| `pangkat(x, n)` | `pow` | `x ^ n` |
| `sin(x)`, `cos(x)`, `tan(x)` | | trigonometri, `x` dalam radian |
| `asin(x)`, `acos(x)`, `atan(x)`, `atan2(y, x)` | | invers trigonometri |
| `derajat(x)` | `degrees` | radian ke derajat |
| `radian(x)` | `radians` | derajat ke radian |
| `ln(x)` | | logaritma natural |
| `log(x, [basis])` | | logaritma, basis 10 kalau tidak disebut |
| `log2(x)` | | logaritma basis 2 |
| `exp(x)` | | e pangkat x |
| `acak()`, `acak(maks)`, `acak(min, maks)` | `random` | angka acak 0 sampai 1, atau bilangan bulat dari `min` sampai `maks` |
| `pi`, `e` | | konstanta π dan e |
| `tak_hingga` | `infinity` | tak hingga |

## Satuan

| Indonesia | Inggris | Kegunaan |
|---|---|---|
| `nilai(x)` | `value` | angka tanpa satuan, dalam satuan dasar |
| `satuan(x)` | `unit` | nama satuan, sebagai teks |
| `dalam_satuan(x, "satuan")` | `in_unit` | angka dalam satuan tertentu |
| `dengan_satuan(x, "satuan")` | `with_unit` | memberi satuan pada angka polos |

## List dan kumpulan

| Indonesia | Inggris | Kegunaan |
|---|---|---|
| `panjang(x)` | `len`, `length` | jumlah elemen atau huruf |
| `rentang([awal,] akhir, [langkah])` | `range` | list bilangan bulat sampai sebelum `akhir` |
| `jumlah(a)` | `sum` | total |
| `rata_rata(a)` | `average`, `mean` | rata-rata |
| `urutkan(a, [kunci], [terbalik])` | `sorted` | list baru yang urut |
| `dibalik(a)` | `reversed` | list (atau teks) baru yang terbalik |
| `enumerasi(a, [awal])` | `enumerate` | pasangan `[indeks, elemen]` |
| `pasangkan(a, b, ...)` | `zip` | pasangan elemen dari beberapa list |
| `peta(f, a)` | `map` | `f` diterapkan pada setiap elemen |
| `saring(f, a)` | `filter` | elemen yang membuat `f` benar |
| `kurangi(f, a, [awal])` | `reduce` | menggabung semua elemen dengan `f` |
| `semua(a)` | `all` | semua elemen benar |
| `ada_yang(a)` | `any` | ada elemen yang benar |

Method list, map, dan teks dijelaskan di [List dan map](../panduan/08-koleksi.md) dan [Teks](../panduan/09-teks.md).

## Bit dan tingkat rendah

| Indonesia | Inggris | Kegunaan |
|---|---|---|
| `hex(x, [lebar])` | | teks heksadesimal |
| `bin(x, [lebar])` | | teks biner |
| `oct(x)` | | teks oktal |
| `bit(x, n)` | | apakah bit ke-`n` bernilai 1 |
| `setel_bit(x, n)` | `set_bit` | bit ke-`n` dijadikan 1 |
| `hapus_bit(x, n)` | `clear_bit` | bit ke-`n` dijadikan 0 |
| `balik_bit(x, n)` | `toggle_bit` | bit ke-`n` dibalik |
| `u8`, `i8`, `u16`, `i16`, `u32`, `i32` | | memotong ke lebar register |

## Error

| Indonesia | Inggris | Kegunaan |
|---|---|---|
| `galat(pesan)` | `error` | sama dengan `lempar pesan` |

## Device dan simulasi

| Indonesia | Inggris | Kegunaan |
|---|---|---|
| `arus(a, b)` | `current` | arus antara terminal `a` dan `b` (sama dengan `arus a-b`) |
| `tegangan(a, b)` | `voltage` | tegangan antara `a` dan `b` |
| `frekuensi(a, b)` | `frequency` | frekuensi antara `a` dan `b` |
| `masukan(nama)` | `input` | masukan digital |
| `slider(nama)`, `kontrol(nama)` | `control` | nilai slider atau dial |
| `waktu()` | `time` | waktu simulasi sejak device mulai |
| `dt` | | lamanya satu langkah simulasi (variabel, bukan fungsi) |
| `ramp(sekarang, target, laju, [selang])` | | bergerak ke `target` paling cepat `laju` per detik |
| `tapis(sebelumnya, baru, tau, [selang])` | `lowpass` | filter orde satu |
| `interpolasi(tabel, x)` | `interpolate` | membaca kurva `[[x, y], ...]` |

## Kelas bawaan

### PID

`PID(kp, [ki], [kd], [min], [max])` membuat pengendali PID.

| Method | Inggris | Kegunaan |
|---|---|---|
| `hitung(target, terukur, [selang])` | `compute(target, measured, [interval])` | keluaran PID untuk langkah ini (memakai `dt` kalau `selang` tidak diberikan) |
| `atur_ulang()` | `reset()` | menghapus integral dan galat sebelumnya |

PID bekerja dengan angka polos: satuan target dan nilai terukur dibuang. Kalau `min` atau `max` diberikan, keluaran dibatasi dan integralnya tidak menumpuk saat terbatas (anti-windup).

```sakti
p = PID(2, 0.5, 0, min = 0, max = 100)
tulis(p.hitung(60, 25, 0.1))
```

```keluaran
71.75
```

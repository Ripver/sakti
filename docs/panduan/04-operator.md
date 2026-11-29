---
title: 4. Operator
parent: Panduan
nav_order: 4
---

# Operator

## Hitungan

| Operator | Arti | Contoh | Hasil |
|---|---|---|---|
| `+` | tambah | `7 + 2` | `9` |
| `-` | kurang | `7 - 2` | `5` |
| `*` | kali | `7 * 2` | `14` |
| `/` | bagi (selalu desimal) | `7 / 2` | `3.5` |
| `//` | bagi dibulatkan ke bawah | `7 // 2` | `3` |
| `mod` | sisa bagi | `7 mod 2` | `1` |
| `^` atau `**` | pangkat | `2 ^ 10` | `1024` |
| `-x` | negatif | `-7` | `-7` |

```sakti
tulis(7 + 2, 7 - 2, 7 * 2, 7 / 2, 7 // 2, 7 mod 2, 2 ^ 10, 2 ** 3)
tulis(-7 mod 3, 10 mod 2.5)
```

```keluaran
9 5 14 3.5 3 1 1024 8
2 0
```

Hasil `mod` selalu positif (atau nol) kalau pembaginya positif: `-7 mod 3` adalah `2`. Membagi dengan nol adalah error.

`+` juga menyambung teks dan list, dan `*` mengulang teks dan list:

```sakti
tulis("KM" + "1", "ab" * 3, [1, 2] + [3], [0] * 4)
tulis("Arus: " + 5)
```

```keluaran
KM1 ababab [1, 2, 3] [0, 0, 0, 0]
Arus: 5
```

Kalau salah satu sisi `+` adalah teks, sisi yang lain diubah jadi teks.

## Perbandingan

| Operator | Arti |
|---|---|
| `==` | sama dengan |
| `!=` | tidak sama dengan |
| `<`, `<=`, `>`, `>=` | lebih kecil, lebih kecil atau sama, lebih besar, lebih besar atau sama |
| `dalam` / `in` | ada di dalam list, map (kuncinya), atau teks |
| `bukan dalam` / `not in` | tidak ada di dalamnya |

Perbandingan boleh disambung, seperti di matematika:

```sakti
x = 15
tulis(10 < x <= 20, 1 == 1.0, "a" < "b")
tulis("L2" dalam ["L1", "L2", "L3"], "N" bukan dalam ["L1", "L2"], "MCB" dalam "MCB 10 A")
```

```keluaran
benar benar benar
benar benar benar
```

`==` membandingkan isi: dua list dengan isi yang sama dianggap sama.

## Logika

| Operator | Arti |
|---|---|
| `dan` / `and` | benar kalau keduanya benar |
| `atau` / `or` | benar kalau salah satunya benar |
| `bukan` / `not` | kebalikannya |

```sakti
suhu = 70
arus_lebih = salah
tulis(suhu > 60 dan bukan arus_lebih, suhu > 90 atau arus_lebih)
```

```keluaran
benar salah
```

`dan` dan `atau` berhenti menghitung begitu hasilnya sudah pasti, dan mengembalikan nilai terakhir yang dihitung. Ini berguna untuk nilai cadangan:

```sakti
nama = kosong
tulis(nama atau "tanpa nama")
```

```keluaran
tanpa nama
```

## Operator bit

`&` (AND), `|` (OR), `xor`, `~` (NOT), `<<` dan `>>` (geser) bekerja pada bit bilangan bulat. Lihat [Tingkat rendah](12-tingkat-rendah.md).

## Urutan pengerjaan

Dari yang dikerjakan **paling akhir** ke **paling awal**:

| Urutan | Operator |
|---|---|
| 1 | fungsi singkat `=>` |
| 2 | bentuk singkat `a jika syarat selain itu b` |
| 3 | `atau` |
| 4 | `dan` |
| 5 | `bukan` |
| 6 | perbandingan: `==` `!=` `<` `<=` `>` `>=` `dalam` `bukan dalam` |
| 7 | `|` |
| 8 | `xor` |
| 9 | `&` |
| 10 | `<<` `>>` |
| 11 | `+` `-` |
| 12 | `*` `/` `//` `mod` |
| 13 | tanda depan: `-x` `+x` `~x` |
| 14 | `^` (dikerjakan dari kanan: `2 ^ 3 ^ 2` adalah `2 ^ 9`) |
| 15 | panggilan `f(x)`, indeks `a[i]`, atribut `a.b` |

Kalau ragu, pakai kurung.

```sakti
tulis(2 + 3 * 4, (2 + 3) * 4, 2 ^ 3 ^ 2, -2 ^ 2)
```

```keluaran
14 20 512 -4
```

---
title: 6. Perulangan
parent: Panduan
nav_order: 6
---

# Perulangan

## selama

`selama syarat:` (Inggris: `while`) mengulang isinya selama syaratnya benar.

```sakti
tegangan = 0 V
selama tegangan < 12 V:
    tegangan += 4 V
    tulis(tegangan)
```

```keluaran
4 V
8 V
12 V
```

## untuk ... dalam

`untuk x dalam kumpulan:` (Inggris: `for x in ...`) menjalankan isinya sekali untuk setiap elemen.

```sakti
untuk fasa dalam ["L1", "L2", "L3"]:
    tulis("Fasa", fasa)
```

```keluaran
Fasa L1
Fasa L2
Fasa L3
```

Yang bisa diulang:

| Kumpulan | Yang didapat setiap putaran |
|---|---|
| list | setiap elemen |
| teks | setiap huruf |
| map | setiap kunci; dengan dua variabel, kunci dan nilainya |
| list berisi pasangan | dengan beberapa variabel, isi setiap pasangan |

```sakti
rating = {"MCB": 10 A, "MCCB": 100 A}
untuk nama, arus dalam rating:
    tulis(nama, arus)

untuk i, x dalam enumerasi(["a", "b"]):
    tulis(i, x)
```

```keluaran
MCB 10 A
MCCB 100 A
0 a
1 b
```

## untuk ... dari ... sampai

`untuk i dari a sampai b:` (Inggris: `for i from a to b`) menghitung dari `a` sampai `b`, **termasuk** `b`. Tambahkan `langkah` (Inggris: `step`) untuk loncatan selain 1. Kalau `a` lebih besar dari `b`, hitungannya mundur.

```sakti
untuk i dari 1 sampai 5:
    tulis(i)
untuk i dari 10 sampai 0 langkah -5:
    tulis(i)
```

```keluaran
1
2
3
4
5
10
5
0
```

Batas dan langkahnya boleh bersatuan:

```sakti
untuk v dari 0 V sampai 10 V langkah 5 V:
    tulis(v, v / 1 kΩ)
```

```keluaran
0 V 0 A
5 V 5 mA
10 V 10 mA
```

## ulangi ... kali

`ulangi n kali:` (Inggris: `repeat n times`) mengulang tepat `n` kali.

```sakti
ulangi 3 kali:
    tulis("bip")
```

```keluaran
bip
bip
bip
```

## berhenti dan lanjut

`berhenti` (Inggris: `break`) keluar dari perulangan sekarang juga. `lanjut` (Inggris: `continue`) langsung ke putaran berikutnya.

```sakti
untuk n dalam rentang(1, 20):
    jika n mod 2 == 0:
        lanjut
    jika n > 9:
        berhenti
    tulis(n)
```

```keluaran
1
3
5
7
9
```

## lewati

`lewati` (Inggris: `pass`) tidak melakukan apa-apa. Pakai saat sebuah blok harus ada isinya tapi belum ingin diisi.

```sakti
untuk x dalam [1, 2]:
    lewati
tulis("selesai")
```

```keluaran
selesai
```

## rentang

`rentang(akhir)`, `rentang(awal, akhir)`, dan `rentang(awal, akhir, langkah)` (Inggris: `range`) membuat list bilangan bulat dari `awal` sampai **sebelum** `akhir`.

```sakti
tulis(rentang(5), rentang(2, 6), rentang(10, 0, -3))
```

```keluaran
[0, 1, 2, 3, 4] [2, 3, 4, 5] [10, 7, 4, 1]
```

## Perulangan tanpa akhir

Program yang berputar terus tanpa berhenti dihentikan otomatis dengan pesan:

```text
Error di baris 2: Program berjalan terlalu lama (lebih dari 20000000 langkah). Mungkin ada perulangan yang tidak pernah berhenti.
```

Di program device batasnya 200.000 langkah untuk setiap langkah simulasi, supaya simulatornya tidak macet.

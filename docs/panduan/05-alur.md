---
title: 5. Alur
parent: Panduan
nav_order: 5
---

# Alur

## jika, atau jika, selain itu

```sakti
suhu = 65

jika suhu > 80:
    tulis("bahaya")
atau jika suhu > 60:
    tulis("hangat")
selain itu:
    tulis("normal")
```

```keluaran
hangat
```

| Indonesia | Inggris |
|---|---|
| `jika` | `if` |
| `atau jika` | `elif` atau `else if` |
| `selain itu` (atau `selainnya`) | `else` |

`atau jika` dan `selain itu` boleh muncul berapa kali saja (`selain itu` paling akhir dan hanya sekali). Yang dijalankan hanya cabang pertama yang syaratnya benar.

## Bentuk singkat

Untuk memilih satu dari dua nilai, pakai `nilai1 jika syarat selain itu nilai2` (Inggris: `nilai1 if syarat else nilai2`):

```sakti
arus = 12
status = "beban lebih" jika arus > 10 selain itu "normal"
tulis(status)
```

```keluaran
beban lebih
```

## pilih dan kasus

Untuk membandingkan satu nilai dengan banyak kemungkinan, `pilih` lebih rapi daripada deretan `atau jika`:

```sakti
fungsi warna_kabel(fasa):
    pilih fasa:
        kasus "L1":
            kembalikan "coklat"
        kasus "L2":
            kembalikan "hitam"
        kasus "L3":
            kembalikan "abu-abu"
        kasus "N":
            kembalikan "biru"
        kasus "PE", "G":
            kembalikan "hijau-kuning"
        lainnya:
            kembalikan "tidak diketahui"

tulis(warna_kabel("L2"), warna_kabel("PE"), warna_kabel("X"))
```

```keluaran
hitam hijau-kuning tidak diketahui
```

| Indonesia | Inggris |
|---|---|
| `pilih` | `match` |
| `kasus` | `case` |
| `lainnya` | `default` (atau `else`) |

Satu `kasus` boleh berisi beberapa nilai dipisah koma. Nilainya dibandingkan dengan `==`, jadi `kasus 5 A` cocok dengan `5 A`. `lainnya` dijalankan kalau tidak ada kasus yang cocok, dan boleh tidak ditulis.

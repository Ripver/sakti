---
title: 3. Satuan
parent: Panduan
nav_order: 3
---

# Satuan

Angka di Sakti boleh membawa satuan. Satuan ditulis langsung setelah angka, dipisah spasi atau tidak.

```sakti
V = 230 V
I = 10 mA
R = 4.7 kΩ
tulis(V, I, R)
```

```keluaran
230 V 10 mA 4.7 kΩ
```

## Satuan ikut dihitung

Saat dikalikan atau dibagi, satuannya ikut berubah. Hasilnya otomatis ditampilkan dengan awalan yang membuat angkanya mudah dibaca.

```sakti
tulis(10 mA * 4.7 kΩ)        # volt
tulis(230 V * 16 A)          # watt
tulis(12 V / 470 Ω)          # ampere
tulis(1 / 50 Hz)             # detik
tulis(2 kW * 3 h)            # joule
```

```keluaran
47 V
3.68 kW
25.5319 mA
20 ms
21.6 MJ
```

## Satuan diperiksa

Menjumlahkan, mengurangkan, atau membandingkan nilai dengan satuan yang berbeda adalah kesalahan, dan Sakti menolaknya:

```text
x = 5 A + 3 V
```

```text
Error di baris 1: Satuan tidak cocok: tidak bisa menjumlahkan A dengan V.
```

Ini menangkap kesalahan yang sering terjadi, misalnya membandingkan arus dengan tegangan.

## Angka tanpa satuan

Angka polos yang dijumlahkan atau dibandingkan dengan angka bersatuan dianggap memakai satuan pasangannya. `arus > 50` berarti `arus > 50 A` kalau `arus` dalam ampere.

```sakti
arus = 2 A
tulis(arus + 3, arus < 50)
```

```keluaran
5 A benar
```

Angka polos sebaiknya tetap diberi satuan supaya jelas dibaca, tetapi aturan ini membuat rumus yang ditulis cepat tetap jalan.

## Daftar satuan

| Besaran | Satuan |
|---|---|
| arus | `A` |
| tegangan | `V` |
| daya | `W`, `VA` |
| hambatan | `Ω`, `ohm` |
| konduktansi | `S` |
| waktu | `s`, `ms`, `min`, `menit`, `detik`, `h`, `jam` |
| frekuensi | `Hz`, `rpm` |
| energi | `J`, `Wh` |
| kapasitansi | `F` |
| induktansi | `H` |
| muatan | `C` |
| panjang | `m` (dan `cm`, `mm`, `km`) |
| massa | `g` (dan `kg`, `mg`) |
| suhu | `K`, `°C`, `degC` |
| persen | `%` |

Awalan yang bisa dipakai di depan `A`, `V`, `W`, `VA`, `Ω`, `ohm`, `S`, `s`, `Hz`, `m`, `g`, `J`, `Wh`, `F`, dan `H`:

| Awalan | Arti |
|---|---|
| `n` | nano, 10⁻⁹ |
| `u` atau `µ` | mikro, 10⁻⁶ |
| `m` | mili, 10⁻³ |
| `k` | kilo, 10³ |
| `M` | mega, 10⁶ |
| `G` | giga, 10⁹ |

Contoh: `mA`, `µF`, `kΩ`, `MW`, `kWh`, `mH`, `GHz`. Awalan `c` (senti) hanya untuk meter: `cm`.

Beberapa hal yang perlu diketahui:

- `%` berarti dikali 0,01: `60 % * 200 V` adalah `120 V`.
- `rpm` adalah putaran per menit, disimpan sebagai frekuensi: `1500 rpm` sama dengan `25 Hz`.
- `°C` dihitung sebagai selisih suhu (kenaikan 1 °C sama dengan kenaikan 1 K), tanpa geseran 273,15. Untuk suhu mutlak, pakai angka polos dan hitung sendiri.

## Satuan gabungan

Satuan boleh digabung dengan `/` dan `*`, misalnya untuk laju perubahan:

```sakti
laju = 10 Hz/s
tulis(laju * 3 s)
```

```keluaran
30 Hz
```

## Fungsi untuk satuan

| Fungsi | Kegunaan | Contoh |
|---|---|---|
| `nilai(x)` / `value(x)` | angka tanpa satuan, dalam satuan dasar | `nilai(3 kV)` → `3000` |
| `satuan(x)` / `unit(x)` | nama satuannya, sebagai teks | `satuan(5 kW)` → `"W"` |
| `dalam_satuan(x, "mA")` / `in_unit` | angka dalam satuan tertentu | `dalam_satuan(1.5 A, "mA")` → `1500` |
| `dengan_satuan(5, "kW")` / `with_unit` | memberi satuan pada angka polos | `5 kW` |

Angka bersatuan juga punya atribut `.nilai` dan `.satuan` (Inggris: `.value`, `.unit`).

```sakti
P = 2.2 kW
tulis(nilai(P), satuan(P), dalam_satuan(P, "W"), P.nilai)
```

```keluaran
2200 W 2200 2200
```

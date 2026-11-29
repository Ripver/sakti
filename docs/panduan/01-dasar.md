---
title: 1. Dasar
parent: Panduan
nav_order: 1
---

# Dasar

## Komentar

Teks setelah `#` sampai akhir baris adalah komentar. Sakti mengabaikannya.

```sakti
# Ini komentar satu baris
tulis("halo")   # komentar juga boleh di akhir baris
```

```keluaran
halo
```

## Satu perintah per baris

Setiap baris berisi satu perintah. Kalau ingin beberapa perintah dalam satu baris, pisahkan dengan titik koma `;`.

```sakti
a = 1; b = 2; tulis(a + b)
```

```keluaran
3
```

Baris yang terlalu panjang bisa dilanjutkan ke baris berikutnya dengan `\` di ujung baris. Di dalam kurung `( )`, `[ ]`, dan `{ }`, baris boleh dipecah tanpa `\`.

```sakti
total = 1 + 2 + 3 + \
        4 + 5
daftar = [
    "MCB",
    "kontaktor",
]
tulis(total, daftar)
```

```keluaran
15 ["MCB", "kontaktor"]
```

## Blok dan indentasi

Perintah yang punya isi (seperti `jika`, `selama`, `fungsi`) diakhiri titik dua `:`. Isinya ditulis di baris-baris berikutnya dan **menjorok ke dalam** (indentasi). Blok berakhir saat baris kembali sejajar dengan perintahnya.

```sakti
suhu = 85
jika suhu > 80:
    tulis("terlalu panas")
    tulis("matikan pemanas")
tulis("selesai")
```

```keluaran
terlalu panas
matikan pemanas
selesai
```

Aturannya:

- Indentasi boleh berapa spasi saja (disarankan 4), asal sama dalam satu blok. Tab dihitung 4 spasi.
- Baris kosong dan baris komentar tidak memengaruhi blok.
- Kalau isinya hanya satu perintah pendek, boleh langsung ditulis setelah titik dua di baris yang sama.

```sakti
x = 3
jika x > 0: tulis("positif")
```

```keluaran
positif
```

## Variabel

Variabel dibuat saat pertama kali diberi nilai dengan `=`. Nilainya bisa diganti kapan saja, bahkan dengan jenis nilai yang lain.

```sakti
tegangan = 230
tegangan = tegangan + 10
nama_panel = "Panel Utama"
tulis(tegangan, nama_panel)
```

```keluaran
240 Panel Utama
```

Nama variabel boleh berisi huruf, angka, dan garis bawah `_`, dan tidak boleh diawali angka. Huruf besar dan kecil dibedakan: `Arus` dan `arus` adalah dua variabel berbeda. Nama tidak boleh sama dengan [kata kunci](../referensi/kata-kunci.md) seperti `jika`, `untuk`, atau `berhenti`.

Beberapa variabel bisa diisi sekaligus, dan nilainya bisa ditukar dalam satu baris:

```sakti
a, b = 1, 2
a, b = b, a
tulis(a, b)
```

```keluaran
2 1
```

### Mengubah nilai dengan singkat

`x += 5` sama dengan `x = x + 5`. Bentuk yang sama ada untuk `-=`, `*=`, `/=`, `//=`, `^=`, `&=`, `|=`, `<<=`, dan `>>=`.

```sakti
hitung = 10
hitung += 5
hitung *= 2
tulis(hitung)
```

```keluaran
30
```

## Konstanta

Nilai yang tidak boleh berubah dibuat dengan `tetap` (Inggris: `const`). Mengubahnya menghasilkan error.

```sakti
tetap TEGANGAN_NOMINAL = 230
tulis(TEGANGAN_NOMINAL)
```

```keluaran
230
```

## simpan

`simpan x = nilai` (Inggris: `var`) membuat variabel seperti biasa. Bedanya baru terasa di program device: di sana variabel `simpan` hanya diisi sekali saat device mulai, lalu nilainya bertahan dari satu langkah simulasi ke langkah berikutnya. Lihat [Membuat device](13-device.md).

## Menampilkan nilai

`tulis(...)` (Inggris: `print(...)`) menampilkan satu nilai atau lebih, dipisah spasi. Pemisah lain bisa dipilih dengan `pemisah`:

```sakti
tulis("L1", "L2", "L3")
tulis("L1", "L2", "L3", pemisah = " - ")
```

```keluaran
L1 L2 L3
L1 - L2 - L3
```

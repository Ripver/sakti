---
title: 12. Tingkat rendah
parent: Panduan
nav_order: 12
---

# Tingkat rendah

Bab ini untuk pekerjaan yang biasa dilakukan dengan assembly atau di mikrokontroler: membaca dan mengubah bit, register status, masker, checksum, dan bilangan dengan lebar tetap.

## Menulis bilangan dalam basis lain

| Awalan | Basis | Contoh | Nilai |
|---|---|---|---|
| `0x` | heksadesimal (16) | `0xFF` | 255 |
| `0b` | biner (2) | `0b1010` | 10 |
| `0o` | oktal (8) | `0o17` | 15 |

Garis bawah boleh dipakai untuk mengelompokkan digit: `0b1111_0000`, `0xFFFF_FFFF`.

## Menampilkan dalam basis lain

| Fungsi | Hasil |
|---|---|
| `hex(x)`, `hex(x, lebar)` | teks heksadesimal, diisi nol sampai `lebar` digit |
| `bin(x)`, `bin(x, lebar)` | teks biner |
| `oct(x)` | teks oktal |

```sakti
tulis(hex(255), hex(10, 4), bin(5), bin(5, 8), oct(8))
```

```keluaran
0xFF 0x000A 0b101 0b00000101 0o10
```

## Operator bit

Operator bit bekerja pada bilangan bulat tanpa satuan.

| Operator | Arti | Contoh | Hasil |
|---|---|---|---|
| `&` | AND | `0b1100 & 0b1010` | `8` (`0b1000`) |
| `|` | OR | `0b1100 | 0b0001` | `13` (`0b1101`) |
| `xor` | XOR | `0b1100 xor 0b1111` | `3` (`0b0011`) |
| `~` | NOT | `~0` | `-1` |
| `<<` | geser kiri | `1 << 4` | `16` |
| `>>` | geser kanan | `0x80 >> 7` | `1` |

```sakti
x = 0b1100
tulis(x & 0b1010, x | 1, x xor 0b1111, ~0, 1 << 4, 0x80 >> 7)
```

```keluaran
8 13 3 -1 16 1
```

## Membaca dan mengubah satu bit

| Fungsi | Inggris | Kegunaan |
|---|---|---|
| `bit(x, n)` | | apakah bit ke-`n` (dari 0) bernilai 1 |
| `setel_bit(x, n)` | `set_bit` | `x` dengan bit ke-`n` dijadikan 1 |
| `hapus_bit(x, n)` | `clear_bit` | `x` dengan bit ke-`n` dijadikan 0 |
| `balik_bit(x, n)` | `toggle_bit` | `x` dengan bit ke-`n` dibalik |

```sakti
tetap RUN = 0
tetap FAULT = 1
tetap READY = 2

status = 0
status = setel_bit(status, READY)
status = setel_bit(status, RUN)
tulis(bin(status, 8), bit(status, RUN), bit(status, FAULT))
status = balik_bit(status, RUN)
tulis(bin(status, 8))
```

```keluaran
0b00000101 benar salah
0b00000100
```

## Masker dan geser

```sakti
nilai_register = 0xA7
atas = (nilai_register >> 4) & 0x0F
bawah = nilai_register & 0x0F
tulis(hex(atas), hex(bawah))
```

```keluaran
0xA 0x7
```

## Checksum

```sakti
data = [0x02, 0x31, 0x45, 0x7F]
cek = 0
untuk b dalam data:
    cek = cek xor b
tulis(hex(cek, 2))
```

```keluaran
0x09
```

## Bilangan lebar tetap

Angka di Sakti tidak pernah meluap sendiri. Fungsi berikut memotong angka ke lebar register tertentu, persis seperti register di mikrokontroler: nilai yang terlalu besar akan "berputar".

| Fungsi | Lebar | Rentang |
|---|---|---|
| `u8(x)` | 8 bit tanpa tanda | 0 sampai 255 |
| `i8(x)` | 8 bit bertanda | -128 sampai 127 |
| `u16(x)` | 16 bit tanpa tanda | 0 sampai 65 535 |
| `i16(x)` | 16 bit bertanda | -32 768 sampai 32 767 |
| `u32(x)` | 32 bit tanpa tanda | 0 sampai 4 294 967 295 |
| `i32(x)` | 32 bit bertanda | -2 147 483 648 sampai 2 147 483 647 |

```sakti
tulis(u8(255 + 1), i8(127 + 1), u16(-1), i16(0xFFFF), u8(0x1234))
```

```keluaran
0 -128 65535 -1 52
```

## Hal yang perlu diingat

- Semua angka di Sakti disimpan sebagai bilangan desimal 64 bit. Bilangan bulat tepat sampai 2⁵³; operasi bit memakai bilangan bulat 64 bit.
- Operasi bit pada angka pecahan (`3.5 & 1`) atau angka bersatuan adalah error.

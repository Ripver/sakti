---
title: 12. Low-level work
ref: g12
lang: en
---

# Low-level work

This chapter is for work usually done in assembly or on a microcontroller: reading and changing bits, status registers, masks, checksums and fixed-width integers.

## Numbers in other bases

| Prefix | Base | Example | Value |
|---|---|---|---|
| `0x` | hexadecimal (16) | `0xFF` | 255 |
| `0b` | binary (2) | `0b1010` | 10 |
| `0o` | octal (8) | `0o17` | 15 |

Underscores can group digits: `0b1111_0000`, `0xFFFF_FFFF`.

## Printing in other bases

| Function | Result |
|---|---|
| `hex(x)`, `hex(x, width)` | hexadecimal text, padded with zeros to `width` digits |
| `bin(x)`, `bin(x, width)` | binary text |
| `oct(x)` | octal text |

```sakti
print(hex(255), hex(10, 4), bin(5), bin(5, 8), oct(8))
```

```output
0xFF 0x000A 0b101 0b00000101 0o10
```

## Bit operators

Bit operators work on whole numbers without units.

| Operator | Meaning | Example | Result |
|---|---|---|---|
| `&` | AND | `0b1100 & 0b1010` | `8` (`0b1000`) |
| `|` | OR | `0b1100 | 0b0001` | `13` (`0b1101`) |
| `xor` | XOR | `0b1100 xor 0b1111` | `3` (`0b0011`) |
| `~` | NOT | `~0` | `-1` |
| `<<` | shift left | `1 << 4` | `16` |
| `>>` | shift right | `0x80 >> 7` | `1` |

```sakti
x = 0b1100
print(x & 0b1010, x | 1, x xor 0b1111, ~0, 1 << 4, 0x80 >> 7)
```

```output
8 13 3 -1 16 1
```

## Reading and changing one bit

| English | Indonesian | What it does |
|---|---|---|
| `bit(x, n)` | `bit` | whether bit `n` (from 0) is 1 |
| `set_bit(x, n)` | `setel_bit` | `x` with bit `n` set to 1 |
| `clear_bit(x, n)` | `hapus_bit` | `x` with bit `n` set to 0 |
| `toggle_bit(x, n)` | `balik_bit` | `x` with bit `n` flipped |

```sakti
const RUN = 0
const FAULT = 1
const READY = 2

status = 0
status = set_bit(status, READY)
status = set_bit(status, RUN)
print(bin(status, 8), bit(status, RUN), bit(status, FAULT))
status = toggle_bit(status, RUN)
print(bin(status, 8))
```

```output
0b00000101 true false
0b00000100
```

## Masks and shifts

```sakti
register = 0xA7
high = (register >> 4) & 0x0F
low = register & 0x0F
print(hex(high), hex(low))
```

```output
0xA 0x7
```

## Checksums

```sakti
data = [0x02, 0x31, 0x45, 0x7F]
check = 0
for b in data:
    check = check xor b
print(hex(check, 2))
```

```output
0x09
```

## Fixed-width integers

Numbers in Sakti never overflow on their own. These functions cut a number down to the width of a register, exactly like a microcontroller register: a value that is too large wraps around.

| Function | Width | Range |
|---|---|---|
| `u8(x)` | 8 bits, unsigned | 0 to 255 |
| `i8(x)` | 8 bits, signed | -128 to 127 |
| `u16(x)` | 16 bits, unsigned | 0 to 65 535 |
| `i16(x)` | 16 bits, signed | -32 768 to 32 767 |
| `u32(x)` | 32 bits, unsigned | 0 to 4 294 967 295 |
| `i32(x)` | 32 bits, signed | -2 147 483 648 to 2 147 483 647 |

```sakti
print(u8(255 + 1), i8(127 + 1), u16(-1), i16(0xFFFF), u8(0x1234))
```

```output
0 -128 65535 -1 52
```

## Worth remembering

- Every number in Sakti is stored as a 64-bit floating-point number. Whole numbers are exact up to 2⁵³; bit operations use 64-bit integers.
- Bit operations on fractions (`3.5 & 1`) or on numbers with units are errors.

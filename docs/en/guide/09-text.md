---
title: 9. Text
ref: g09
lang: en
---

# Text

## Writing text

Text goes between `"..."` or `'...'`. Text over several lines goes between triple quotes `"""..."""`.

```sakti
a = "double quotes"
b = 'single quotes, which may hold "double quotes"'
c = """first line
second line"""
print(a)
print(b)
print(c)
```

```output
double quotes
single quotes, which may hold "double quotes"
first line
second line
```

## Inserting values

Any expression inside `{...}` is replaced by its value.

```sakti
V = 230 V
I = 4 A
print("Power {V} x {I} = {V * I}")
```

```output
Power 230 V x 4 A = 920 W
```

## Special characters

| Written | Gives |
|---|---|
| `\n` | a new line |
| `\t` | a tab |
| `\\` | a backslash |
| `\"` and `\'` | a quote |
| `\{` and `\}` | a plain brace (no value inserted) |
| `°` or `\u{1F600}` | a Unicode character by its code |

```sakti
print("one\ttwo")
print("25°C, braces \{ like these \}")
```

```output
one	two
25°C, braces { like these }
```

## Indexes and slices

Text can be indexed and sliced like a list.

```sakti
t = "CONTACTOR"
print(t[0], t[-1], t[0:3], t[::-1], len(t))
```

```output
C R CON ROTCATNOC 9
```

## Text methods

| English | Indonesian | What it does |
|---|---|---|
| `upper()` | `besar` | all capitals |
| `lower()` | `kecil` | all lower case |
| `trim()` | `rapikan` | removes spaces at both ends |
| `split(separator)` | `pisah` | splits into a list; with no argument, at spaces |
| `join(list)` | `gabung` | joins a list with this text between the items |
| `replace(old, new)` | `ganti` | replaces every `old` with `new` |
| `find(x)` | `cari` | the position of `x`, or `-1` |
| `contains(x)` | `berisi` | whether `x` is in it |
| `starts_with(x)` | `mulai_dengan` | whether it starts with `x` |
| `ends_with(x)` | `berakhir_dengan` | whether it ends with `x` |
| `repeat(n)` | `ulang` | repeated `n` times |
| `chars()` | `huruf` | a list of its characters |
| `pad_left(width, fill)` | `isi_kiri` | filled on the left up to `width` |
| `pad_right(width, fill)` | `isi_kanan` | filled on the right up to `width` |
| `length()` | `panjang` | the number of characters |

```sakti
t = "  MCB 10 A  "
print(t.trim().lower(), t.trim().split(), "L1,L2,L3".split(","))
print(", ".join(["a", "b"]), "KM-1".replace("-", ""), "7".pad_left(3, "0"))
```

```output
mcb 10 a ["MCB", "10", "A"] ["L1", "L2", "L3"]
a, b KM1 007
```

## Numbers as text

`text(x)` turns any value into text. `text(x, n)` rounds a number to `n` decimal places, and `round(x, n)` rounds but keeps a number.

```sakti
approx_pi = 3.14159
print(text(approx_pi, 2), text(12 V, 1), round(approx_pi, 3), round(12.3456 mA, 1))
```

```output
3.14 12.0 V 3.142 12.3 mA
```

For numbers with units, `round` rounds in the unit that is shown: `round(12.3456 mA, 1)` is `12.3 mA`.

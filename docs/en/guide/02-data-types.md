---
title: 2. Data types
ref: g02
lang: en
---

# Data types

Every value in Sakti has a type. `type(x)` (Indonesian: `jenis(x)`) tells you which.

| Type | Examples |
|---|---|
| number | `42`, `3.14`, `-7`, `1.5e3`, `0xFF` |
| number with a unit | `230 V`, `10 mA`, `50 Hz` |
| text | `"hello"`, `'hello'` |
| boolean | `true`, `false` (Indonesian: `benar`, `salah`) |
| none | `none` or `null` (Indonesian: `kosong`) |
| list | `[1, 2, 3]` |
| map | `{"MCB": 10, "MCCB": 100}` |
| function | functions you write, and built-in ones |
| classes and objects | see [Classes and objects](10-classes.md) |

```sakti
print(type(42), type(230 V), type("hello"), type(true), type(none), type([1]), type({"a": 1}))
```

```output
number number (V) text boolean none list map
```

## Numbers

Every number in Sakti is a 64-bit floating-point number. Whole numbers are exact up to 2⁵³ (about 9 quadrillion), and print without `.0`.

```sakti
print(7, 7.0, 7 / 2, 1.5e3, 2.5e-3)
print(1_000_000, 0xFF, 0b1010, 0o17)
```

```output
7 7 3.5 1500 0.0025
1000000 255 10 15
```

- `1_000_000`: underscores may group digits to make them easier to read.
- `0xFF`, `0b1010`, `0o17`: hexadecimal, binary and octal. See [Low-level work](12-low-level.md).
- Fractions print with up to six significant digits.

## Text

Text (strings) goes between double quotes `"..."` or single quotes `'...'`. A `{...}` inside text is replaced by the value of the expression in it.

```sakti
panel = "PP-1"
print("Panel {panel} has {2 + 3} breakers")
```

```output
Panel PP-1 has 5 breakers
```

More in the [Text](09-text.md) chapter.

## Booleans

`true` and `false` are the results of comparisons and checks.

```sakti
print(5 > 3, 5 == 3, not true)
```

```output
true false false
```

## none

`none` means "no value". A function that returns nothing gives `none`.

```sakti
x = none
print(x, x == none)
```

```output
none true
```

## Lists and maps

A list is a sequence of values. A map pairs keys with values.

```sakti
phases = ["L1", "L2", "L3"]
rating = {"MCB": 10, "MCCB": 100}
print(phases[0], rating["MCCB"])
```

```output
L1 100
```

More in the [Lists and maps](08-collections.md) chapter.

## True or false in conditions

In `if`, `while` and the logical operators, every value counts as true or false:

| Counts as false | Counts as true |
|---|---|
| `false`, `none`, `0` (with or without a unit), empty text `""`, the empty list `[]`, the empty map `{}` | everything else |

```sakti
items = []
if not items:
    print("the list is still empty")
```

```output
the list is still empty
```

## Converting

| Function | Result |
|---|---|
| `number(x)` / `angka(x)` | a number from text or a boolean; the text may carry a unit: `number("10 mA")` |
| `text(x)` / `teks(x)` | text from any value; `text(x, 2)` rounds to 2 decimal places |
| `list(x)` | a list from text (one item per character), a map (its keys), or another list (a copy) |

```sakti
print(number("12.5") + 1, number("10 mA"), text(3.14159, 2), list("abc"))
```

```output
13.5 10 mA 3.14 ["a", "b", "c"]
```

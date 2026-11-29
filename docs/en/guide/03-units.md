---
title: 3. Units
ref: g03
lang: en
---

# Units

A number in Sakti can carry a unit. Write the unit right after the number, with or without a space.

```sakti
V = 230 V
I = 10 mA
R = 4.7 kΩ
print(V, I, R)
```

```output
230 V 10 mA 4.7 kΩ
```

## Units follow the arithmetic

When values are multiplied or divided, their units change with them. The result prints with whatever prefix makes the figure easy to read.

```sakti
print(10 mA * 4.7 kΩ)        # volts
print(230 V * 16 A)          # watts
print(12 V / 470 Ω)          # amperes
print(1 / 50 Hz)             # seconds
print(2 kW * 3 h)            # joules
```

```output
47 V
3.68 kW
25.5319 mA
20 ms
21.6 MJ
```

## Units are checked

Adding, subtracting or comparing values with different units is a mistake, and Sakti refuses it:

```text
x = 5 A + 3 V
```

```text
Error di baris 1: Satuan tidak cocok: tidak bisa menjumlahkan A dengan V.
```

In English: *error on line 1: the units do not match: A cannot be added to V.* This catches a common slip, such as comparing a current with a voltage.

## Plain numbers

A plain number added to or compared with a number that has a unit takes that unit. `current > 50` means `current > 50 A` when `current` is in amperes.

```sakti
current = 2 A
print(current + 3, current < 50)
```

```output
5 A true
```

Writing the unit is still clearer to read, but this rule keeps quickly written formulas working.

## The units

| Quantity | Units |
|---|---|
| current | `A` |
| voltage | `V` |
| power | `W`, `VA` |
| resistance | `Ω`, `ohm` |
| conductance | `S` |
| time | `s`, `ms`, `min`, `h` (Indonesian: `menit`, `detik`, `jam`) |
| frequency | `Hz`, `rpm` |
| energy | `J`, `Wh` |
| capacitance | `F` |
| inductance | `H` |
| charge | `C` |
| length | `m` (and `cm`, `mm`, `km`) |
| mass | `g` (and `kg`, `mg`) |
| temperature | `K`, `°C`, `degC` |
| percent | `%` |

Prefixes work in front of `A`, `V`, `W`, `VA`, `Ω`, `ohm`, `S`, `s`, `Hz`, `m`, `g`, `J`, `Wh`, `F` and `H`:

| Prefix | Meaning |
|---|---|
| `n` | nano, 10⁻⁹ |
| `u` or `µ` | micro, 10⁻⁶ |
| `m` | milli, 10⁻³ |
| `k` | kilo, 10³ |
| `M` | mega, 10⁶ |
| `G` | giga, 10⁹ |

For example `mA`, `µF`, `kΩ`, `MW`, `kWh`, `mH`, `GHz`. The prefix `c` (centi) is only for metres: `cm`.

Worth knowing:

- `%` multiplies by 0.01: `60 % * 200 V` is `120 V`.
- `rpm` is revolutions per minute, stored as a frequency: `1500 rpm` equals `25 Hz`.
- `°C` counts as a temperature difference (a rise of 1 °C equals a rise of 1 K), with no 273.15 offset. For absolute temperatures, use plain numbers and convert yourself.

## Compound units

Units can be combined with `/` and `*`, for example for a rate of change:

```sakti
rate = 10 Hz/s
print(rate * 3 s)
```

```output
30 Hz
```

## Functions for units

| Function | What it does | Example |
|---|---|---|
| `value(x)` / `nilai(x)` | the number without its unit, in the base unit | `value(3 kV)` → `3000` |
| `unit(x)` / `satuan(x)` | the unit's name, as text | `unit(5 kW)` → `"W"` |
| `in_unit(x, "mA")` / `dalam_satuan` | the number in a given unit | `in_unit(1.5 A, "mA")` → `1500` |
| `with_unit(5, "kW")` / `dengan_satuan` | puts a unit on a plain number | `5 kW` |

Numbers with units also have the attributes `.value` and `.unit` (Indonesian: `.nilai`, `.satuan`).

```sakti
P = 2.2 kW
print(value(P), unit(P), in_unit(P, "W"), P.value)
```

```output
2200 W 2200 2200
```

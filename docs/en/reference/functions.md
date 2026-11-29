---
title: Built-in functions
ref: functions
lang: en
---

# Built-in functions

Every function can be called by its English or its Indonesian name. Arguments in `[ ]` are optional.

## Input and output

| English | Indonesian | What it does |
|---|---|---|
| `print(value, ..., [sep = " "])` | `tulis(..., [pemisah])` | prints values |

## Types and conversion

| English | Indonesian | What it does |
|---|---|---|
| `type(x)` | `jenis` | the name of a value's type |
| `number(x)` | `angka` | a number from text (units allowed) or a boolean |
| `text(x, [decimals])`, `str` | `teks` | text from a value; with `decimals`, rounded |
| `list(x)` | `list` | a list from text, a map or a list |
| `dict(k = v, ...)` | `map_baru` | a map from named arguments |

## Mathematics

| English | Indonesian | What it does |
|---|---|---|
| `abs(x)` | `mutlak` | the absolute value |
| `round(x, [decimals])` | `bulat` | rounding (in the unit that is shown) |
| `floor(x)` | `bawah` | round down |
| `ceil(x)` | `atas` | round up |
| `min(...)`, `max(...)` | | the smallest, the largest of the arguments or of a list |
| `clamp(x, low, high)` | `batasi` | keeps `x` inside the range |
| `sqrt(x)` | `akar` | the square root (the unit too, when it can be) |
| `pow(x, n)` | `pangkat` | `x ^ n` |
| `sin(x)`, `cos(x)`, `tan(x)` | | trigonometry, `x` in radians |
| `asin(x)`, `acos(x)`, `atan(x)`, `atan2(y, x)` | | inverse trigonometry |
| `degrees(x)` | `derajat` | radians to degrees |
| `radians(x)` | `radian` | degrees to radians |
| `ln(x)` | | the natural logarithm |
| `log(x, [base])` | | a logarithm, base 10 unless given |
| `log2(x)` | | the base-2 logarithm |
| `exp(x)` | | e to the power x |
| `random()`, `random(max)`, `random(min, max)` | `acak` | a random number from 0 to 1, or a whole number from `min` to `max` |
| `pi`, `e` | | the constants π and e |
| `infinity` | `tak_hingga` | infinity |

## Units

| English | Indonesian | What it does |
|---|---|---|
| `value(x)` | `nilai` | the number without its unit, in the base unit |
| `unit(x)` | `satuan` | the unit's name, as text |
| `in_unit(x, "unit")` | `dalam_satuan` | the number in a given unit |
| `with_unit(x, "unit")` | `dengan_satuan` | puts a unit on a plain number |

## Lists and collections

| English | Indonesian | What it does |
|---|---|---|
| `len(x)`, `length` | `panjang` | the number of items or characters |
| `range([start,] end, [step])` | `rentang` | whole numbers up to but not including `end` |
| `sum(a)` | `jumlah` | the total |
| `average(a)`, `mean` | `rata_rata` | the average |
| `sorted(a, [key], [reverse])` | `urutkan` | a new, sorted list |
| `reversed(a)` | `dibalik` | a new list (or text) in reverse |
| `enumerate(a, [start])` | `enumerasi` | `[index, item]` pairs |
| `zip(a, b, ...)` | `pasangkan` | pairs of items from several lists |
| `map(f, a)` | `peta` | `f` applied to each item |
| `filter(f, a)` | `saring` | the items for which `f` is true |
| `reduce(f, a, [start])` | `kurangi` | combines every item with `f` |
| `all(a)` | `semua` | every item is true |
| `any(a)` | `ada_yang` | some item is true |

The methods of lists, maps and text are described in [Lists and maps](../guide/08-collections.md) and [Text](../guide/09-text.md).

## Bits and low-level work

| English | Indonesian | What it does |
|---|---|---|
| `hex(x, [width])` | | hexadecimal text |
| `bin(x, [width])` | | binary text |
| `oct(x)` | | octal text |
| `bit(x, n)` | | whether bit `n` is 1 |
| `set_bit(x, n)` | `setel_bit` | bit `n` set to 1 |
| `clear_bit(x, n)` | `hapus_bit` | bit `n` set to 0 |
| `toggle_bit(x, n)` | `balik_bit` | bit `n` flipped |
| `u8`, `i8`, `u16`, `i16`, `u32`, `i32` | | cut down to a register's width |

## Errors

| English | Indonesian | What it does |
|---|---|---|
| `error(message)` | `galat` | the same as `throw message` |

## Devices and simulation

| English | Indonesian | What it does |
|---|---|---|
| `current(a, b)` | `arus` | the current between terminals `a` and `b` (the same as `current a-b`) |
| `voltage(a, b)` | `tegangan` | the voltage between `a` and `b` |
| `frequency(a, b)` | `frekuensi` | the frequency between `a` and `b` |
| `input(name)` | `masukan` | a digital input |
| `control(name)` | `slider`, `kontrol` | the value of a slider or dial |
| `time()` | `waktu` | the simulated time since the device started |
| `dt` | | the length of one simulation step (a variable, not a function) |
| `ramp(now, target, rate, [interval])` | | moves towards `target` by at most `rate` per second |
| `lowpass(previous, new, tau, [interval])` | `tapis` | a first-order filter |
| `interpolate(table, x)` | `interpolasi` | reads a curve `[[x, y], ...]` |

## Built-in classes

### PID

`PID(kp, [ki], [kd], [min], [max])` creates a PID controller.

| Method | Indonesian | What it does |
|---|---|---|
| `compute(target, measured, [interval])` | `hitung(target, terukur, [selang])` | the PID output for this step (uses `dt` when `interval` is not given) |
| `reset()` | `atur_ulang()` | clears the integral and the previous error |

PID works with plain numbers: the units of the target and the measurement are dropped. When `min` or `max` is given, the output is limited and the integral does not build up while it is limited (anti-windup).

```sakti
p = PID(2, 0.5, 0, min = 0, max = 100)
print(p.compute(60, 25, 0.1))
```

```output
71.75
```

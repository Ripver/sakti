---
title: 8. Lists and maps
ref: g08
lang: en
---

# Lists and maps

## Lists

A list is a sequence of values inside `[ ]`. It can mix types.

```sakti
contactors = ["KM1", "KM2", "KM3"]
mixed = [1, "two", 3 A, true, [4, 5]]
print(len(contactors), mixed)
```

```output
3 [1, "two", 3 A, true, [4, 5]]
```

### Indexes and slices

The first item is at index `0`. Negative indexes count from the end: `-1` is the last item.

```sakti
a = ["a", "b", "c", "d", "e"]
print(a[0], a[2], a[-1])
```

```output
a c e
```

`a[start:end]` takes a slice from `start` up to **but not including** `end`. A missing bound means "from the start" or "to the end". `a[::step]` skips, and a negative step reverses.

```sakti
a = ["a", "b", "c", "d", "e"]
print(a[1:3], a[:2], a[3:], a[::2], a[::-1])
```

```output
["b", "c"] ["a", "b"] ["d", "e"] ["a", "c", "e"] ["e", "d", "c", "b", "a"]
```

Items can be replaced by index:

```sakti
a = [1, 2, 3]
a[1] = 20
print(a)
```

```output
[1, 20, 3]
```

### List methods

| English | Indonesian | What it does |
|---|---|---|
| `add(x, ...)`, `append` | `tambah` | adds at the end |
| `insert(i, x)` | `sisip` | inserts at index `i` |
| `extend(other)` | `perluas` | adds every item of another list |
| `remove(x)` | `hapus` | removes the first item equal to `x` |
| `remove_at(i)` | `hapus_di` | removes and returns the item at index `i` |
| `pop()` / `pop(i)` | `ambil` | takes out the last item (or the one at `i`) |
| `index(x)` | `indeks` | the index of `x`, or `-1` when it is absent |
| `contains(x)` | `berisi` | whether `x` is there |
| `count(x)` | `hitung` | how many times `x` appears |
| `sort()` | `urutkan` | sorts the list itself (accepts `key=` and `reverse=`) |
| `reverse()` | `balik` | reverses the list itself |
| `copy()` | `salin` | a copy of the list |
| `clear()` | `kosongkan` | removes everything |
| `length()` | `panjang` | the number of items |
| `join(separator)` | `gabung` | joins the items into text |

```sakti
a = [3, 1, 2]
a.add(5)
a.sort()
print(a, a.index(5), a.contains(9))
last = a.pop()
print(last, a, a.join("-"))
```

```output
[1, 2, 3, 5] 3 false
5 [1, 2, 3] 1-2-3
```

### Functions for lists

| English | Indonesian | What it does |
|---|---|---|
| `len(a)` | `panjang` | the number of items |
| `sum(a)` | `jumlah` | the total |
| `average(a)`, `mean` | `rata_rata` | the average |
| `min(a)`, `max(a)` | | the smallest, the largest (also `min(x, y, ...)`) |
| `sorted(a)` | `urutkan` | a new, sorted list (accepts `key=` and `reverse=`) |
| `reversed(a)` | `dibalik` | a new list in reverse order |
| `enumerate(a)` | `enumerasi` | `[index, item]` pairs |
| `zip(a, b)` | `pasangkan` | pairs of items from several lists |
| `map(f, a)` | `peta` | `f` applied to each item |
| `filter(f, a)` | `saring` | the items for which `f` is true |
| `reduce(f, a, start)` | `kurangi` | combines all items with `f` |
| `all(a)` | `semua` | whether every item is true |
| `any(a)` | `ada_yang` | whether any item is true |

```sakti
currents = [2 A, 5 A, 3 A]
print(sum(currents), average(currents), max(currents))

motors = [["M1", 7.5 kW], ["M2", 2.2 kW], ["M3", 15 kW]]
for name, power in sorted(motors, key = m => m[1], reverse = true):
    print(name, power)
```

```output
10 A 3.33333 A 5 A
M3 15 kW
M1 7.5 kW
M2 2.2 kW
```

## Maps

A map holds `key: value` pairs inside `{ }`. Keys are usually text but can be any value. The order is the order of insertion.

```sakti
rating = {"MCB": 10 A, "MCCB": 100 A}
rating["RCBO"] = 16 A
print(rating["MCB"], len(rating), "MCCB" in rating)
print(rating)
```

```output
10 A 3 true
{"MCB": 10 A, "MCCB": 100 A, "RCBO": 16 A}
```

Reading a key that does not exist is an error. Use `get` with a fallback when the key might be missing:

```sakti
rating = {"MCB": 10 A}
print(rating.get("ACB", "not there"))
```

```output
not there
```

### Map methods

| English | Indonesian | What it does |
|---|---|---|
| `keys()` | `kunci` | a list of the keys |
| `values()` | `nilai` | a list of the values |
| `items()` | `pasangan` | a list of `[key, value]` pairs |
| `has(k)` | `ada` | whether key `k` exists |
| `get(k, fallback)` | `ambil` | the value of key `k`, or `fallback` |
| `remove(k)` | `hapus` | removes key `k` and returns its value |
| `merge(other)` | `gabung` | adds the contents of another map |
| `copy()` | `salin` | a copy of the map |
| `clear()` | `kosongkan` | removes everything |
| `length()` | `panjang` | the number of pairs |

```sakti
stock = {"MCB": 12, "contactor": 4}
stock.merge({"overload relay": 3})
for item, amount in stock:
    print(item, amount)
print(stock.keys())
```

```output
MCB 12
contactor 4
overload relay 3
["MCB", "contactor", "overload relay"]
```

## Copies and references

A list or map stored in two variables is **the same object**. A change made through one variable shows through the other. Use `copy()` to make a separate copy.

```sakti
a = [1, 2]
b = a
c = a.copy()
a.add(3)
print(b, c)
```

```output
[1, 2, 3] [1, 2]
```

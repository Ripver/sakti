---
title: 4. Operators
ref: g04
lang: en
---

# Operators

## Arithmetic

| Operator | Meaning | Example | Result |
|---|---|---|---|
| `+` | add | `7 + 2` | `9` |
| `-` | subtract | `7 - 2` | `5` |
| `*` | multiply | `7 * 2` | `14` |
| `/` | divide (always a fraction) | `7 / 2` | `3.5` |
| `//` | divide and round down | `7 // 2` | `3` |
| `mod` | remainder | `7 mod 2` | `1` |
| `^` or `**` | power | `2 ^ 10` | `1024` |
| `-x` | negate | `-7` | `-7` |

```sakti
print(7 + 2, 7 - 2, 7 * 2, 7 / 2, 7 // 2, 7 mod 2, 2 ^ 10, 2 ** 3)
print(-7 mod 3, 10 mod 2.5)
```

```output
9 5 14 3.5 3 1 1024 8
2 0
```

`mod` always gives a positive result (or zero) when the divisor is positive: `-7 mod 3` is `2`. Dividing by zero is an error.

`+` also joins text and lists, and `*` repeats them:

```sakti
print("KM" + "1", "ab" * 3, [1, 2] + [3], [0] * 4)
print("Current: " + 5)
```

```output
KM1 ababab [1, 2, 3] [0, 0, 0, 0]
Current: 5
```

When one side of `+` is text, the other side is turned into text.

## Comparison

| Operator | Meaning |
|---|---|
| `==` | equal |
| `!=` | not equal |
| `<`, `<=`, `>`, `>=` | less, less or equal, greater, greater or equal |
| `in` / `dalam` | is in a list, a map (its keys) or a text |
| `not in` / `bukan dalam` | is not in it |

Comparisons can be chained, as in mathematics:

```sakti
x = 15
print(10 < x <= 20, 1 == 1.0, "a" < "b")
print("L2" in ["L1", "L2", "L3"], "N" not in ["L1", "L2"], "MCB" in "MCB 10 A")
```

```output
true true true
true true true
```

`==` compares contents: two lists with the same items are equal.

## Logic

| Operator | Meaning |
|---|---|
| `and` / `dan` | true when both are true |
| `or` / `atau` | true when either is true |
| `not` / `bukan` | the opposite |

```sakti
temperature = 70
overcurrent = false
print(temperature > 60 and not overcurrent, temperature > 90 or overcurrent)
```

```output
true false
```

`and` and `or` stop as soon as the result is certain, and give back the last value they looked at. That makes them handy for fallback values:

```sakti
name = none
print(name or "unnamed")
```

```output
unnamed
```

## Bit operators

`&` (AND), `|` (OR), `xor`, `~` (NOT), `<<` and `>>` (shifts) work on the bits of whole numbers. See [Low-level work](12-low-level.md).

## Precedence

From the one done **last** to the one done **first**:

| Order | Operators |
|---|---|
| 1 | short functions `=>` |
| 2 | the inline form `a if condition else b` |
| 3 | `or` |
| 4 | `and` |
| 5 | `not` |
| 6 | comparisons: `==` `!=` `<` `<=` `>` `>=` `in` `not in` |
| 7 | `|` |
| 8 | `xor` |
| 9 | `&` |
| 10 | `<<` `>>` |
| 11 | `+` `-` |
| 12 | `*` `/` `//` `mod` |
| 13 | prefixes: `-x` `+x` `~x` |
| 14 | `^` (from the right: `2 ^ 3 ^ 2` is `2 ^ 9`) |
| 15 | calls `f(x)`, indexing `a[i]`, attributes `a.b` |

When in doubt, use brackets.

```sakti
print(2 + 3 * 4, (2 + 3) * 4, 2 ^ 3 ^ 2, -2 ^ 2)
```

```output
14 20 512 -4
```

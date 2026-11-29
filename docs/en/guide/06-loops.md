---
title: 6. Loops
ref: g06
lang: en
---

# Loops

## while

`while condition:` (Indonesian: `selama`) repeats its body while the condition is true.

```sakti
voltage = 0 V
while voltage < 12 V:
    voltage += 4 V
    print(voltage)
```

```output
4 V
8 V
12 V
```

## for ... in

`for x in collection:` (Indonesian: `untuk x dalam ...`) runs its body once for each item.

```sakti
for phase in ["L1", "L2", "L3"]:
    print("Phase", phase)
```

```output
Phase L1
Phase L2
Phase L3
```

What can be looped over:

| Collection | Each turn gives |
|---|---|
| a list | each item |
| text | each character |
| a map | each key; with two variables, the key and its value |
| a list of pairs | with several variables, the parts of each pair |

```sakti
rating = {"MCB": 10 A, "MCCB": 100 A}
for name, amps in rating:
    print(name, amps)

for i, x in enumerate(["a", "b"]):
    print(i, x)
```

```output
MCB 10 A
MCCB 100 A
0 a
1 b
```

## for ... from ... to

`for i from a to b:` (Indonesian: `untuk i dari a sampai b`) counts from `a` to `b`, **including** `b`. Add `step` (Indonesian: `langkah`) for steps other than 1. When `a` is larger than `b`, it counts down.

```sakti
for i from 1 to 5:
    print(i)
for i from 10 to 0 step -5:
    print(i)
```

```output
1
2
3
4
5
10
5
0
```

The bounds and the step may have units:

```sakti
for v from 0 V to 10 V step 5 V:
    print(v, v / 1 kΩ)
```

```output
0 V 0 A
5 V 5 mA
10 V 10 mA
```

## repeat ... times

`repeat n times:` (Indonesian: `ulangi n kali`) repeats exactly `n` times.

```sakti
repeat 3 times:
    print("beep")
```

```output
beep
beep
beep
```

## break and continue

`break` (Indonesian: `berhenti`) leaves the loop at once. `continue` (Indonesian: `lanjut`) skips to the next turn.

```sakti
for n in range(1, 20):
    if n mod 2 == 0:
        continue
    if n > 9:
        break
    print(n)
```

```output
1
3
5
7
9
```

## pass

`pass` (Indonesian: `lewati`) does nothing. Use it where a block needs a body that you do not want to write yet.

```sakti
for x in [1, 2]:
    pass
print("done")
```

```output
done
```

## range

`range(end)`, `range(start, end)` and `range(start, end, step)` (Indonesian: `rentang`) make a list of whole numbers from `start` up to **but not including** `end`.

```sakti
print(range(5), range(2, 6), range(10, 0, -3))
```

```output
[0, 1, 2, 3, 4] [2, 3, 4, 5] [10, 7, 4, 1]
```

## Endless loops

A program that keeps going without stopping is halted with a message:

```text
Error di baris 2: Program berjalan terlalu lama (lebih dari 20000000 langkah). Mungkin ada perulangan yang tidak pernah berhenti.
```

In English: *error on line 2: the program ran too long (more than 20000000 steps). There may be a loop that never stops.*

In device programs the limit is 200,000 steps for each simulation step, so the simulator never freezes.

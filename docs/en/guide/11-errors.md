---
title: 11. Errors
ref: g11
lang: en
---

# Errors

## Kinds of mistake

- **Grammar mistakes** (`Sintaks`): the program cannot be read, for example because a colon is missing. The program does not run at all.
- **Mistakes while running** (`Error`): the program can be read, but something goes wrong as it runs, such as dividing by zero or an index out of range.

Both give the line number and explain the problem. The messages are in Indonesian for now; the examples below translate them.

## try, catch, finally

A mistake while running can be handled, so the program does not stop.

```sakti
try:
    result = 10 / 0
catch message:
    print("Could not:", message)
finally:
    print("done trying")
```

```output
Could not: Pembagian dengan nol.
done trying
```

(*Pembagian dengan nol* is "division by zero".)

| English | Indonesian | Meaning |
|---|---|---|
| `try` | `coba` | a block that might fail |
| `catch name` | `tangkap` | runs when something fails; `name` holds the message (optional) |
| `finally` | `akhirnya` | always runs, failure or not |

`catch` and `finally` can be used alone or together.

## throw

`throw value` (Indonesian: `lempar`) stops the program with a mistake of your own. The value can be anything: text, a number, a map or an object. That value is what `catch` receives.

```sakti
function choose_cable(current):
    if current > 63 A:
        throw "A current of {current} is too large for this table"
    return "2.5 mm²" if current <= 20 A else "10 mm²"

try:
    print(choose_cable(16 A))
    print(choose_cable(100 A))
catch e:
    print("Failed:", e)
```

```output
2.5 mm²
Failed: A current of 100 A is too large for this table
```

The function `error(message)` (Indonesian: `galat`) does the same as `throw message`, but can be used inside an expression.

## assert

`assert condition, message` (Indonesian: `pastikan`) stops the program when the condition is false. Use it to check things that should always hold.

```text
voltage = 400 V
assert voltage <= 250 V, "voltage too high for this lamp"
```

```text
Error di baris 2: Pastikan gagal: voltage too high for this lamp
```

In English: *error on line 2: assertion failed: voltage too high for this lamp.*

## Mistakes that cannot be caught

Two mistakes always stop the program, even inside `try`:

- a loop that runs too long (it probably never stops), and
- recursion that goes too deep (more than 400 calls).

This way a stuck program cannot make BuildWire freeze with it.

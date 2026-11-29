---
title: 1. Basics
ref: g01
lang: en
---

# Basics

## Comments

Text from `#` to the end of the line is a comment. Sakti ignores it.

```sakti
# A comment on its own line
print("hello")   # a comment can also end a line
```

```output
hello
```

## One statement per line

Each line holds one statement. To put several statements on one line, separate them with a semicolon `;`.

```sakti
a = 1; b = 2; print(a + b)
```

```output
3
```

A long line can continue on the next one with `\` at its end. Inside brackets `( )`, `[ ]` and `{ }`, lines may break without `\`.

```sakti
total = 1 + 2 + 3 + \
        4 + 5
parts = [
    "breaker",
    "contactor",
]
print(total, parts)
```

```output
15 ["breaker", "contactor"]
```

## Blocks and indentation

A statement that has a body (such as `if`, `while`, `function`) ends with a colon `:`. Its body goes on the following lines and is **indented**. The block ends when a line returns to the level of the statement.

```sakti
temperature = 85
if temperature > 80:
    print("too hot")
    print("switch the heater off")
print("done")
```

```output
too hot
switch the heater off
done
```

The rules:

- Indent by any number of spaces (4 is recommended), as long as a block is consistent. A tab counts as 4 spaces.
- Blank lines and comment lines do not affect blocks.
- A body of one short statement may follow the colon on the same line.

```sakti
x = 3
if x > 0: print("positive")
```

```output
positive
```

## Variables

A variable is created the first time it is given a value with `=`. Its value can change at any time, even to a different kind of value.

```sakti
voltage = 230
voltage = voltage + 10
panel_name = "Main panel"
print(voltage, panel_name)
```

```output
240 Main panel
```

Names may contain letters, digits and underscores `_`, and cannot start with a digit. Case matters: `Current` and `current` are two different variables. A name cannot be a [keyword](../reference/keywords.md) such as `if`, `for` or `break`, in either language.

Several variables can be set at once, and values can be swapped in one line:

```sakti
a, b = 1, 2
a, b = b, a
print(a, b)
```

```output
2 1
```

### Updating a value

`x += 5` is the same as `x = x + 5`. The same form exists for `-=`, `*=`, `/=`, `//=`, `^=`, `&=`, `|=`, `<<=` and `>>=`.

```sakti
count = 10
count += 5
count *= 2
print(count)
```

```output
30
```

## Constants

A value that must not change is declared with `const` (Indonesian: `tetap`). Changing it is an error.

```sakti
const NOMINAL_VOLTAGE = 230
print(NOMINAL_VOLTAGE)
```

```output
230
```

## var

`var x = value` (Indonesian: `simpan`) creates a variable as usual. The difference only matters in device programs: there a `var` variable is set once when the device starts, and keeps its value from one simulation step to the next. See [Writing devices](13-devices.md).

## Printing

`print(...)` (Indonesian: `tulis(...)`) prints one or more values separated by spaces. Choose another separator with `sep`:

```sakti
print("L1", "L2", "L3")
print("L1", "L2", "L3", sep = " - ")
```

```output
L1 L2 L3
L1 - L2 - L3
```

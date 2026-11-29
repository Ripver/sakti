---
title: 7. Functions
ref: g07
lang: en
---

# Functions

## Writing a function

`function name(parameters):` (also `def`; Indonesian: `fungsi`) creates a function. `return value` (Indonesian: `kembalikan`) ends the function and hands back its result.

```sakti
function power(voltage, current):
    return voltage * current

print(power(230 V, 5 A))
```

```output
1.15 kW
```

A function without `return`, or with a bare `return`, gives `none`.

## Default values

Parameters can have default values, used when the argument is not given. Parameters with defaults come after the ones without.

```sakti
function load_current(power, voltage = 230 V, cos_phi = 1):
    return power / (voltage * cos_phi)

print(load_current(2300 W))
print(load_current(2300 W, 115 V))
```

```output
10 A
20 A
```

## Named arguments

Arguments can be given by name, in any order. Unnamed arguments come first.

```sakti
function load_current(power, voltage = 230 V, cos_phi = 1):
    return power / (voltage * cos_phi)

print(load_current(2300 W, cos_phi = 0.5))
print(load_current(cos_phi = 0.8, power = 1840 W, voltage = 230 V))
```

```output
20 A
10 A
```

Missing, extra or misspelt arguments are explained by an error message, which names the function and the argument.

## Short functions

A function that only computes one expression can be written with `=>`:

```sakti
square = (x) => x * x
add = (a, b) => a + b
double = x => x * 2
print(square(7), add(2, 3), double(21))
```

```output
49 5 42
```

The brackets can be left out when there is only one parameter.

## Functions are values

Functions can be stored in variables, put in lists and passed to other functions.

```sakti
function apply(f, x):
    return f(x)

print(apply(x => x + 1, 41))
print(map(x => x * 10, [1, 2, 3]))
print(filter(x => x > 2, [1, 2, 3, 4]))
print(reduce((a, b) => a + b, [1, 2, 3, 4]))
```

```output
42
[10, 20, 30]
[3, 4]
10
```

## Variables inside functions

- Parameters and variables **first created** inside a function exist only inside it.
- Assigning to a variable that **already exists** outside the function changes that outer variable.
- `global name` makes `name` refer to the outermost variable, even if it does not exist yet.

```sakti
count = 0
function add_one():
    count = count + 1

add_one()
add_one()
print(count)

function make_total():
    global total
    total = 100
make_total()
print(total)
```

```output
2
100
```

## Closures

A function created inside another function remembers the variables around it, even after the outer function has finished.

```sakti
function make_counter():
    n = 0
    function next_value():
        n = n + 1
        return n
    return next_value

tick = make_counter()
tick()
tick()
print(tick())
```

```output
3
```

## Recursion

A function may call itself.

```sakti
function factorial(n):
    if n <= 1:
        return 1
    return n * factorial(n - 1)

print(factorial(10))
```

```output
3628800
```

The depth is limited to 400 calls; beyond that the program stops with a message that the recursion went too deep.

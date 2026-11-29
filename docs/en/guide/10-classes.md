---
title: 10. Classes and objects
ref: g10
lang: en
---

# Classes and objects

A class is a template for making objects that have their own data (attributes) and their own behaviour (methods).

## Writing a class

```sakti
class Lamp:
    function init(name, power):
        this.name = name
        this.power = power
        this.lit = false

    function switch_on():
        this.lit = true

    function current(voltage = 230 V):
        if not this.lit:
            return 0 A
        return this.power / voltage

h1 = Lamp("H1", 23 W)
h1.switch_on()
print(h1.name, h1.lit, round(h1.current(), 1))
```

```output
H1 true 100 mA
```

| English | Indonesian | Meaning |
|---|---|---|
| `class` | `kelas` | creates a class |
| `init` | `buat` | the method that runs when an object is made |
| `this` | `ini` | the object in use, inside a method |
| `super` | `induk` | the parent class's methods, inside a method |

- An object is made by calling its class like a function: `Lamp("H1", 23 W)`. The arguments go to `init`.
- Attributes are created by assigning them: `this.name = name`. They can be added at any time.
- Methods are written like ordinary functions inside the class. `this` is not written as a parameter.

## Classes without init

A class without an `init` method can be called with named arguments, which become its attributes. Good for simple records.

```sakti
class Point:
    pass

p = Point(x = 3, y = 4)
print(sqrt(p.x ^ 2 + p.y ^ 2))
```

```output
5
```

## Class values

A variable assigned directly in the class body (outside any method) belongs to the class, and can be read from every object.

```sakti
class Breaker:
    poles = 1
    function init(rating):
        this.rating = rating

a = Breaker(16 A)
print(a.poles, a.rating, Breaker.poles)
```

```output
1 16 A 1
```

## Inheritance

A class can inherit from another: `class Child(Parent):`. The child has every method of its parent and can replace them. Inside a method, `super.method_name(...)` calls the parent's version.

```sakti
class Load:
    function init(name, power):
        this.name = name
        this.power = power
    function current(voltage):
        return this.power / voltage

class Motor(Load):
    function init(name, power, efficiency):
        super.init(name, power)
        this.efficiency = efficiency
    function current(voltage):
        return super.current(voltage) / this.efficiency

m = Motor("M1", 2.2 kW, 0.88)
print(m.name, m.current(400 V), type(m))
```

```output
M1 6.25 A Motor
```

`type(object)` gives the name of its class.

## How an object prints

By default an object prints as its class name and attributes. Write a `to_text` method (Indonesian: `sebagai_teks`) to choose how it looks.

```sakti
class Cable:
    function init(area, colour):
        this.area = area
        this.colour = colour

class NamedCable:
    function init(area, colour):
        this.area = area
        this.colour = colour
    function to_text():
        return "NYA {this.area} mm² {this.colour}"

print(Cable(2.5, "red"))
print(NamedCable(2.5, "red"))
```

```output
Cable(area=2.5, colour="red")
NYA 2.5 mm² red
```

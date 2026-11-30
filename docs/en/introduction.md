---
title: Introduction
ref: intro
lang: en
---

# Sakti

Sakti is a programming language made to **read like plain sentences** without giving up what a real programming language can do. Its keywords can be Indonesian, English, or a mix of both. Numbers can carry units (`230 V`, `10 mA`, `50 Hz`), and Sakti checks the units for you. For electrical simulators such as BuildWire, Sakti has statements for writing devices: states, which contacts are closed, current and voltage readings, outputs, screens and timers.

```
# A 10 A breaker that trips on a short circuit and on overload
states: off, on, tripped
var heat = 0

when clicked:
    if on: become off
    else:
        become on
        heat = 0

connect 1 to 2 while on

if current 1-2 > 50 A:
    become tripped
heat = clamp(heat + ((current 1-2 / 10 A) ^ 2 - 1) * value(dt), 0, 100)
if heat > 30:
    become tripped

image follows state
```

## What Sakti has

| Part | Contents |
|---|---|
| Basics | variables, constants, comments, blocks by indentation |
| Data types | numbers (with or without a unit), text, booleans, lists, maps, functions, objects, none |
| Units | ampere, volt, watt, ohm, second, hertz, metre, joule, farad, henry, rpm, percent, and the prefixes n µ m k M G |
| Control flow | if / elif / else, the inline form, match / case |
| Loops | while, for ... in, for ... from ... to ... step, repeat ... times, break, continue |
| Functions | default values, named arguments, short functions with `=>`, closures, recursion |
| Classes | constructors, methods, inheritance, `super`, how an object prints |
| Errors | try / catch / finally, throw, assert |
| Low-level work | hexadecimal, binary, bit operations, shifts, fixed-width integers (u8, i16, ...) |
| Devices | states, when clicked, when enter, when (condition), every, connect, current/voltage/frequency, input, sliders, output, show, image |
| Safety | programs cannot open files or the internet; endless loops are stopped automatically |

## Where to start

1. [Getting started](start.md): install Sakti and run a first program.
2. [Guide](guide/index.md): learn Sakti from the basics up to writing devices, chapter by chapter.
3. [Reference](reference/index.md): every keyword, operator, built-in function, unit and grammar rule.
4. [Examples](examples.md): ready-made programs and devices.

## Keywords in two languages

Every keyword has an Indonesian and an English form with the same meaning, and both may be mixed in one program:

```
if temperature > 80:
    print("hot")
selain itu:
    tulis("fine")
```

The full list is in [Keywords](reference/keywords.md). This English documentation writes its examples with English keywords; the Indonesian documentation uses Indonesian ones.

## Messages in your language

Run a program in English mode (the `--en` option of the `sakti` command, or `english: true` from Dart) and both what it prints and its error messages are in English: `true`, `false`, `none`, and errors such as *Error on line 3: Division by zero.* In Indonesian mode they are `benar`, `salah`, `kosong` and *Error di baris 3: Pembagian dengan nol.* The examples in this documentation run in English mode.

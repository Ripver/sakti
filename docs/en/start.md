---
title: Getting started
ref: start
lang: en
---

# Getting started

## In BuildWire

Sakti was made for the device maker in [BuildWire](https://github.com/Ripver/buildwire), which is still being built. Once that feature ships, device programs are written inside BuildWire with nothing else to install. Until then, Sakti programs can be tried from the command line as shown below, or in the playground on the [home page](index.md).

## On a computer, from the command line

Sakti is written in Dart. To run `.skt` programs from a terminal:

1. Install the [Dart SDK](https://dart.dev/get-dart) (or Flutter, which includes Dart).
2. Get Sakti:

   ```
   git clone https://github.com/Ripver/sakti
   cd sakti
   dart pub get
   ```

3. Run a program:

   ```
   dart run bin/sakti.dart run examples/halo.skt
   ```

The commands:

| Command | What it does |
|---|---|
| `sakti run file.skt` | runs a program from top to bottom (`jalankan` also works) |
| `sakti check file.skt` | checks the grammar without running (`cek`) |
| `sakti device file.skt 5` | simulates a device program for 5 seconds without a circuit, then shows its contacts, outputs and screens |
| `sakti version` | the Sakti version (`versi`) |

To type just `sakti`, install it as a global command:

```
dart pub global activate --source path .
sakti run examples/halo.skt
```

## A first program

Create `hello.skt`:

```
print("Hello, Sakti!")

name = "Rifqi"
print("Welcome, {name}.")

voltage = 12 V
resistance = 470 Ω
current = voltage / resistance
print("Current:", round(current, 2))
```

Run it:

```
sakti run hello.skt
```

The result:

```
Hello, Sakti!
Welcome, Rifqi.
Current: 25.53 mA
```

Three things to notice:

- `print(...)` shows values. Its Indonesian form is `tulis(...)`.
- Text inside `{...}` in a string is replaced by its value.
- `12 V / 470 Ω` gives amperes, and Sakti shows the result with a fitting prefix (`25.53 mA`).

## When something is wrong

Sakti explains mistakes in plain words, with the line number:

```
if x > 0
    print(x)
```

```
Sintaks di baris 1: Di sini seharusnya ada ":" (awal blok), bukan akhir baris.
```

In English: *syntax error on line 1: a ":" (the start of a block) belongs here, not the end of the line.*

A misspelt name gets a suggestion:

```
input_voltage = 230 V
print(input_voltge)
```

```
Error di baris 2: "input_voltge" belum dibuat. Mungkin maksudnya "input_voltage"?
```

In English: *error on line 2: "input_voltge" has not been created. Did you mean "input_voltage"?*

Go on to the [Guide](guide/index.md).

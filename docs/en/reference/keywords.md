---
title: Keywords
ref: keywords
lang: en
---

# Keywords

Keywords are words that already mean something in Sakti, so they **cannot be used as names** of variables, functions, parameters or states. Every keyword has an English and an Indonesian form with the same meaning, and both can be mixed in one program. Both forms are reserved, so `jika` cannot be a variable name in an English program either.

## Control flow and loops

| English | Indonesian | Meaning |
|---|---|---|
| `if` | `jika` | if the condition is true |
| `elif`, `else if` | `atau jika` | if the earlier conditions were false and this one is true |
| `else` | `selain itu`, `selainnya` | if every earlier condition was false |
| `match` | `pilih` | choose by value |
| `case` | `kasus` | one possibility in a `match` |
| `default` | `lainnya` | when no `case` matches |
| `while` | `selama` | repeat while the condition is true |
| `for` | `untuk` | repeat for each item or count |
| `in` | `dalam` | in (loops and membership checks) |
| `from` | `dari` | where a `for` count starts |
| `to` | `sampai`, `ke` | where a `for` count ends; the terminal pair in `connect` |
| `step` | `langkah` | the step of a count |
| `repeat` | `ulangi` | repeat a number of times |
| `times` | `kali` | in `repeat n times` |
| `break` | `berhenti` | leave the loop |
| `continue` | `lanjut` | go to the next turn |
| `pass` | `lewati` | do nothing |

## Functions, classes and variables

| English | Indonesian | Meaning |
|---|---|---|
| `function`, `def` | `fungsi` | create a function |
| `return` | `kembalikan` | end a function with a result |
| `class` | `kelas` | create a class |
| `this` | `ini` | the object in use |
| `super` | `induk` | the parent class's methods |
| `const` | `tetap` | a constant |
| `var` | `simpan` | a variable (in devices: set once, kept between steps) |
| `global` | `global` | the outermost variable |

## Errors

| English | Indonesian | Meaning |
|---|---|---|
| `try` | `coba` | a block that might fail |
| `catch` | `tangkap` | handle the failure |
| `finally` | `akhirnya` | always runs |
| `throw` | `lempar` | raise a failure |
| `assert` | `pastikan` | check a condition that must hold |

## Values and operators

| English | Indonesian | Meaning |
|---|---|---|
| `true` | `benar` | true |
| `false` | `salah` | false |
| `none`, `null` | `kosong` | no value |
| `and` | `dan` | and |
| `or` | `atau` | or |
| `not` | `bukan` | not |
| `mod` | `mod` | remainder |
| `xor` | `xor` | bitwise XOR |

## Device words

These words mean something special at the start of a device statement, but **can still** be used as ordinary variable names (such as `become = 5`), because Sakti recognises them by the shape of the sentence.

| English | Indonesian | Form |
|---|---|---|
| `states:` | `keadaan:` | `states: off, on` |
| `become` | `jadi` | `become on` |
| `when` | `saat` | `when clicked:`, `when enter on:`, `when condition:` |
| `clicked`, `click` | `diklik`, `klik` | the click event |
| `pressed`, `press` | `ditekan`, `tekan` | the button-down event |
| `released`, `release` | `dilepas`, `lepas` | the button-up event |
| `start` | `mulai` | the device-start event |
| `enter` | `masuk` | the event of entering a state |
| `every` | `setiap` | `every 500 ms:` |
| `connect ... to ... while ...` | `sambung ... ke ... saat ...` | `connect 1 to 2 while on` |
| `current a-b` | `arus a-b` | the current between two terminals |
| `voltage a-b` | `tegangan a-b` | the voltage between two terminals |
| `frequency a-b` | `frekuensi a-b` | the frequency between two terminals |
| `input NAME` | `masukan NAME` | a digital input |
| `control "name"` | `slider "name"`, `kontrol "name"` | the value of a slider or dial |
| `output ... at ...` | `keluarkan ... di ...` | `output 230 V, 50 Hz at L N` |
| `show ... on screen n` | `tampil ... di layar n` | `show "OK" on screen 1` |
| `image ...`, `image follows state` | `gambar ...`, `gambar ikut keadaan` | the device's picture |

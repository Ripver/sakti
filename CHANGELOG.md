# Changelog

## Unreleased

- A logo.
- A new home page for the website, with a playground and live demos that run the interpreter compiled to JavaScript (`web/sakti_web.dart`).
- The documentation has its own layout in place of the Just the Docs theme: a sidebar, search, contents for each page, copy buttons and previous/next links.
- The whole site is in English too (`docs/en/`), with a language switch on every page. English pages write their examples with English keywords.
- `runSakti` and the browser build take an `english` option, which prints `true`, `false`, `none` and type names in English.
- `README.id.md`, an Indonesian README.
- Error messages in English. A program run with `english: true` (or `--en` on the command line) gets every message in English; Indonesian stays the default.
- `berhenti`/`break` and `lanjut`/`continue` outside a loop are reported as errors instead of escaping as an internal one, and `kembalikan`/`return` at the top level ends the program (or the device step) early.

## 0.1.0

First release.

- The language: variables, constants, numbers with units, text with interpolation, lists, maps, `jika`/`if`, `pilih`/`match`, loops, functions with defaults and named arguments, short functions, closures, classes with inheritance, `coba`/`try`, bitwise operations and fixed-width integers.
- Indonesian and English keywords, which can be mixed.
- The device layer: states, click, press, release, start and enter handlers, edge-triggered conditions, timers, contacts, readings, inputs, sliders, outputs, screens and pictures.
- A standard library for maths, text, lists, maps, units, ramps, filters, curve interpolation and a PID controller.
- The `sakti` command: run, check, and simulate a device.
- Documentation in Indonesian, with every sample tested.

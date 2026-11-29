---
title: 13. Writing devices
ref: g13
lang: en
---

# Writing devices

This chapter explains how to write a **device program**: a program that decides how a component (a breaker, contactor, timer, sensor, drive and so on) behaves inside a simulator such as BuildWire.

## How the simulator runs a device

The simulator works out the circuit step by step, several times a second. In each step:

1. the simulator calculates the voltages and currents across the whole circuit,
2. the device program reads its currents, voltages, buttons and sliders,
3. the device program decides which contacts are closed, what voltage it puts out and what its screens show,
4. the simulator uses those decisions in the next step.

The important part: **a device program does not push current itself**. It only says "terminals 1 and 2 are connected while the breaker is on". Working out the current through them, lighting the lamp at the end of the wire and the rest is the simulator's job.

## The parts of a device program

A device program is split into three parts automatically:

| Part | What goes in it | When it runs |
|---|---|---|
| Setup | `states:`, `var` and `const` variables, `function`, `class` | once, when the device starts |
| Event handlers | `when ...:` and `every ...:` blocks | when their event happens |
| Main part | every other statement at the top level | every simulation step |

Ordinary variables in the main part are recalculated every step. A variable created with `var` is set only once and keeps its value from step to step. That is how a device "remembers" something, such as the heat in a bimetal or how long a timer has run.

```sakti-device
var step_count = 0     # set once
step_count += 1        # grows every step
show step_count on screen 1
```

## States

`states: a, b, c` (Indonesian: `keadaan:`) names the device's states. The first one is the starting state.

- `become b` (Indonesian: `jadi b`) changes state.
- A state's name can be used as a condition: `if on:` is true while the device is in the `on` state.
- `state` (Indonesian: `keadaan`) holds the current state's name, as text.
- A state's name cannot be a keyword. `break` is a keyword, for example, so use `stopped` or `idle`.

```sakti-device
states: off, on

when clicked:
    if on: become off
    else: become on

show state on screen 1
image follows state
```

`become` also works inside the inline form: `become lit if dark else dark`.

## Contacts: connect

`connect a to b while condition` (Indonesian: `sambung a ke b saat ...`) decides whether terminals `a` and `b` are connected in this step. Without `while`, they are always connected.

```sakti-device
states: released, pulled

if voltage A1-A2 >= 196 V:
    become pulled
elif voltage A1-A2 < 138 V:
    become released

connect 1 to 2 while pulled      # main contact
connect 13 to 14 while pulled    # NO auxiliary contact
connect 21 to 22 while released  # NC auxiliary contact
```

A terminal's name can be a number (`1`, `13`), a name (`A1`, `X2`, `COM`, `NO`) or text (`"L+"`).

Write `connect` at the top level with `while`, as above. When a `connect` sits inside an `if` whose branch does not run, the simulator keeps the last decision for that pair of terminals.

## Reading the circuit

| Form | Indonesian | Gives |
|---|---|---|
| `current a-b` | `arus a-b` | the current through the device between terminals `a` and `b`, in amperes |
| `voltage a-b` | `tegangan a-b` | the voltage between `a` and `b`, in volts (signed for DC, RMS for AC) |
| `frequency a-b` | `frekuensi a-b` | the frequency of the voltage between `a` and `b`, in hertz (0 for DC) |
| `input NAME` | `masukan NAME` | whether the digital input terminal `NAME` has voltage on it |
| `control "name"` | `slider`, `kontrol` | the value of the slider or dial `"name"` on the device body |

Function forms exist too, such as `current("1", "2")`.

```sakti-device
I = current 1-2
V = voltage L-N
if input START and V > 200 V:
    show "{round(I, 1)}" on screen 1
```

Sliders and dials are set up in the device maker (name, range, starting value). The program reads them as plain numbers.

## Putting out a voltage

`output voltage, frequency at terminals...` (Indonesian: `keluarkan ... di ...`) makes the device a voltage source at those terminals. Without a frequency, the output is DC.

```sakti-device
output 24 V at "L+" M
output 400 V, 50 Hz at U V W
```

## Screens and images

- `show value on screen n` (Indonesian: `tampil ... di layar n`) writes to screen number `n`. Without `on screen`, it writes to screen 1.
- `image "name"` (Indonesian: `gambar "name"`) chooses the device's picture.
- `image follows state` (Indonesian: `gambar ikut keadaan`) uses the picture named after the current state.

## Events

| Form | Indonesian | Runs when |
|---|---|---|
| `when clicked:` | `saat diklik:` | the device is clicked |
| `when pressed:` | `saat ditekan:` | the mouse button goes down on the device |
| `when released:` | `saat dilepas:` | the mouse button comes up |
| `when start:` | `saat mulai:` | the device starts (once, after setup) |
| `when enter on:` | `saat masuk nyala:` | the device moves into the `on` state |
| `when condition:` | `saat condition:` | the condition **becomes** true (once, not every step) |
| `every 500 ms:` | `setiap 500 ms:` | repeatedly, with that period |

`when clicked` can also be written `when click`, and `pressed`/`released` as `press`/`release`.

```sakti-device
states: dark, lit
var fast = false

when clicked:
    fast = not fast

every 250 ms:
    if fast:
        become lit if dark else dark

every 1 s:
    if not fast:
        become lit if dark else dark

image follows state
```

`when condition:` runs once each time the condition changes from false to true. For something that must happen the whole time a condition holds, use `if` in the main part.

## Time

- `dt` is the length of one simulation step (in seconds, such as `100 ms`).
- `time()` (Indonesian: `waktu()`) is the simulated time since the device started.

A timer is made by adding `dt` to a `var` variable:

```sakti-device
states: idle, counting, done
var elapsed = 0 s

if voltage A1-A2 < 180 V:
    become idle
    elapsed = 0 s
elif idle:
    become counting

if counting:
    elapsed += dt
    if elapsed >= control "waktu" * 1 s:
        become done

connect 15 to 18 while done
```

## Help with calculations

| Function | What it does |
|---|---|
| `ramp(now, target, rate)` | moves towards `target` by at most `rate` per second; for drive acceleration and soft starts |
| `lowpass(previous, new, tau)` / `tapis` | smooths a jumpy value (a first-order filter with time constant `tau`) |
| `interpolate(table, x)` / `interpolasi` | reads a curve from a table `[[x1, y1], [x2, y2], ...]` with straight lines between points |
| `PID(kp, ki, kd, min, max)` | a PID controller; `.compute(target, measured)` gives its output each step |
| `clamp(x, low, high)` / `batasi` | keeps a value inside a range |

```sakti-device
var freq = 0 Hz
target = control "kecepatan" * 1 Hz
freq = ramp(freq, target, 10 Hz/s)
output 400 V * freq / 50 Hz, freq at U V W
show "{round(freq, 1)} Hz" on screen 1
```

```sakti-device
var controller = PID(4, 0.2, 1, min = 0, max = 100)
var temperature = 25
power = controller.compute(control "setpoint", temperature)
temperature = temperature + (power * 0.02 - (temperature - 25) * 0.01) * value(dt)
show "PV {round(temperature, 1)}" on screen 1
```

## A complete example: a breaker

```sakti-device
# A 1-pole 10 A breaker
states: off, on, tripped
const RATING = 10 A
var heat = 0

when clicked:
    if on:
        become off
    else:
        become on
        heat = 0

connect 1 to 2 while on

I = current 1-2

# Short circuit: trips at once above 5 times the rating.
if I > 5 * RATING:
    become tripped

# Overload: the bimetal heats up with (I / rating)², then trips.
heat = clamp(heat + ((I / RATING) ^ 2 - 1) * value(dt), 0, 100)
if heat > 30:
    become tripped

image follows state
```

How it works:

1. At the start, the breaker is `off` and `heat` is 0.
2. The first click turns it `on`, so terminals 1 and 2 connect and the simulator starts passing current to the load.
3. Every step, the program reads the current. Above 50 A it goes straight to `tripped`.
4. A current a little over 10 A raises `heat` slowly. If that goes on, the breaker trips after some seconds, like a real bimetal.
5. When `tripped`, the contact is open. The next click switches it on again.

## Limits and safety

- A device program cannot open files, the internet, or anything outside its own device.
- Each simulation step may run at most 200,000 statements. A program that takes longer is stopped and the device shows the error, without freezing the simulator.
- The same device program always gives the same results for the same inputs. Even `random()` uses a fixed sequence.

## Trying a device without a simulator

A device program can be tried in a terminal:

```text
sakti device mcb.skt 5
```

The program runs for 5 simulated seconds with no circuit (every current and voltage is 0), then its state, contacts, outputs and screens are shown.

More devices are in [Examples](../examples.md).

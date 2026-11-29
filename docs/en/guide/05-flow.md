---
title: 5. Control flow
ref: g05
lang: en
---

# Control flow

## if, elif, else

```sakti
temperature = 65

if temperature > 80:
    print("danger")
elif temperature > 60:
    print("warm")
else:
    print("normal")
```

```output
warm
```

| English | Indonesian |
|---|---|
| `if` | `jika` |
| `elif` or `else if` | `atau jika` |
| `else` | `selain itu` (or `selainnya`) |

There can be any number of `elif` branches, and at most one `else`, which comes last. Only the first branch whose condition is true runs.

## The inline form

To pick one of two values, write `value1 if condition else value2` (Indonesian: `value1 jika condition selain itu value2`):

```sakti
current = 12
status = "overload" if current > 10 else "normal"
print(status)
```

```output
overload
```

## match and case

To compare one value with many possibilities, `match` reads better than a row of `elif`s:

```sakti
function wire_colour(phase):
    match phase:
        case "L1":
            return "brown"
        case "L2":
            return "black"
        case "L3":
            return "grey"
        case "N":
            return "blue"
        case "PE", "G":
            return "green-yellow"
        default:
            return "unknown"

print(wire_colour("L2"), wire_colour("PE"), wire_colour("X"))
```

```output
black green-yellow unknown
```

| English | Indonesian |
|---|---|
| `match` | `pilih` |
| `case` | `kasus` |
| `default` (or `else`) | `lainnya` |

One `case` can list several values separated by commas. Values are compared with `==`, so `case 5 A` matches `5 A`. `default` runs when no case matches, and can be left out.

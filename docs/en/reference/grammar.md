---
title: Grammar
ref: grammar
lang: en
---

# Grammar

The rules of Sakti in EBNF. `NEWLINE`, `INDENT` and `DEDENT` are the end of a line, the start of an indented block and the end of a block. Keywords are written with their English names; each also has an Indonesian form (see [Keywords](keywords.md)).

## Programs and blocks

```text
program     = { NEWLINE } { statement { NEWLINE } } ;
block       = ":" ( simple NEWLINE
                  | NEWLINE INDENT statement { statement } DEDENT ) ;
statement   = if | while | for | repeat | function | class | try | match
            | device_block | simple NEWLINE ;
```

## Statements

```text
if          = "if" expr block { "elif" expr block } [ "else" block ] ;
while       = "while" expr block ;
for         = "for" NAME { "," NAME } "in" expr block
            | "for" NAME "from" expr "to" expr [ "step" expr ] block ;
repeat      = "repeat" expr "times" block ;
function    = "function" NAME params block ;
params      = "(" [ param { "," param } ] ")" ;
param       = NAME [ "=" expr ] ;
class       = "class" NAME [ "(" expr ")" ] block ;
try         = "try" block [ "catch" [ NAME ] block ] [ "finally" block ] ;
match       = "match" expr ":" NEWLINE INDENT
                { "case" expr { "," expr } block } [ "default" block ] DEDENT ;

simple      = "break" | "continue" | "pass"
            | "return" [ expr ]
            | "throw" expr
            | "assert" expr [ "," expr ]
            | ( "const" | "var" ) NAME "=" expr
            | "global" NAME { "," NAME }
            | device_statement
            | targets assign_op expr { "," expr }
            | expr ;
targets     = target { "," target } ;
target      = NAME | primary "." NAME | primary "[" expr "]" ;
assign_op   = "=" | "+=" | "-=" | "*=" | "/=" | "//=" | "^=" | "&=" | "|=" | "<<=" | ">>=" ;
```

## Device statements

```text
device_block     = "states" ":" NAME { "," NAME } NEWLINE
                 | "when" event block
                 | "every" expr block ;
event            = "clicked" | "pressed" | "released" | "start"
                 | "enter" NAME
                 | expr ;
device_statement = "become" expr
                 | "connect" terminal "to" terminal [ ( "while" | "when" | "if" ) expr ]
                 | "output" expr [ "," expr ] "at" terminal { [ "," ] terminal }
                 | "show" expr [ "on" [ "screen" ] expr ]
                 | "image" ( "follows" [ "state" ] | expr ) ;
terminal         = NUMBER | NAME | STRING ;
```

Each device word above also has an Indonesian form (`keadaan`, `saat`, `setiap`, `jadi`, `sambung`, `keluarkan`, `di`, `tampil`, `layar`, `gambar`, `ikut`, `diklik`, `ditekan`, `dilepas`, `mulai`, `masuk`).

## Expressions

From the one done last to the one done first:

```text
expr        = lambda | ternary ;
lambda      = ( NAME | params ) "=>" expr ;
ternary     = or_expr [ "if" or_expr "else" expr ] ;
or_expr     = and_expr { "or" and_expr } ;
and_expr    = not_expr { "and" not_expr } ;
not_expr    = "not" not_expr | comparison ;
comparison  = bit_or { comp_op bit_or } ;
comp_op     = "==" | "!=" | "<" | "<=" | ">" | ">=" | "in" | "not" "in" ;
bit_or      = bit_xor { "|" bit_xor } ;
bit_xor     = bit_and { "xor" bit_and } ;
bit_and     = shift { "&" shift } ;
shift       = sum { ( "<<" | ">>" ) sum } ;
sum         = product { ( "+" | "-" ) product } ;
product     = unary { ( "*" | "/" | "//" | "mod" ) unary } ;
unary       = ( "-" | "+" | "~" ) unary | power ;
power       = postfix [ ( "^" | "**" ) unary ] ;
postfix     = primary { "(" args ")" | "[" index "]" | "." NAME } ;
args        = [ arg { "," arg } ] ;
arg         = expr | NAME "=" expr ;
index       = expr | [ expr ] ":" [ expr ] [ ":" [ expr ] ] ;
primary     = NUMBER [ unit ] | STRING | "true" | "false" | "none"
            | "this" | "super" "." NAME
            | reading | device_value
            | NAME | "(" expr ")"
            | "[" [ expr { "," expr } [ "," ] ] "]"
            | "{" [ expr ":" expr { "," expr ":" expr } [ "," ] ] "}" ;
unit        = UNIT { ( "/" | "*" ) UNIT } | "%" ;
reading     = ( "current" | "voltage" | "frequency" ) terminal "-" terminal ;
device_value = ( "input" | "control" ) ( NAME | STRING ) ;
```

## Tokens

```text
NAME        = letter_or_underscore { letter | digit | "_" } ;
NUMBER      = digit { digit | "_" } [ "." digit { digit | "_" } ] [ ( "e" | "E" ) [ "+" | "-" ] digit { digit } ]
            | "0x" hex_digit { hex_digit | "_" }
            | "0b" ( "0" | "1" ) { "0" | "1" | "_" }
            | "0o" oct_digit { oct_digit | "_" } ;
STRING      = '"' { character | escape | "{" expr "}" } '"'
            | "'" { character | escape | "{" expr "}" } "'"
            | '"""' { character | NEWLINE | escape | "{" expr "}" } '"""' ;
UNIT        = one of the units in the unit list, written right after a NUMBER on the same line ;
comment     = "#" { character } up to the end of the line ;
```

Letters allowed in names include Unicode letters, `°`, `µ` and `Ω`. A semicolon `;` separates statements on one line, and `\` at the end of a line joins it to the next.

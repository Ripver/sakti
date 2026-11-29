---
title: Tata bahasa
parent: Referensi
nav_order: 3
---

# Tata bahasa

Aturan penulisan Sakti dalam bentuk EBNF. `NEWLINE`, `INDENT`, dan `DEDENT` adalah akhir baris, awal blok yang menjorok, dan akhir blok. Kata kunci ditulis dengan nama Inggrisnya; setiap kata kunci juga punya bentuk Indonesia (lihat [Kata kunci](kata-kunci.md)).

## Program dan blok

```text
program     = { NEWLINE } { statement { NEWLINE } } ;
block       = ":" ( simple NEWLINE
                  | NEWLINE INDENT statement { statement } DEDENT ) ;
statement   = if | while | for | repeat | function | class | try | match
            | device_block | simple NEWLINE ;
```

## Perintah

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

## Perintah device

```text
device_block     = "keadaan" ":" NAME { "," NAME } NEWLINE
                 | "saat" event block
                 | "setiap" expr block ;
event            = "diklik" | "ditekan" | "dilepas" | "mulai"
                 | "masuk" NAME
                 | expr ;
device_statement = "jadi" expr
                 | "sambung" terminal "to" terminal [ ( "saat" | "while" | "if" ) expr ]
                 | "keluarkan" expr [ "," expr ] "di" terminal { [ "," ] terminal }
                 | "tampil" expr [ "di" [ "layar" ] expr ]
                 | "gambar" ( "ikut" [ "keadaan" ] | expr ) ;
terminal         = NUMBER | NAME | STRING ;
```

Setiap kata device di atas juga punya bentuk Inggris (`states`, `when`, `every`, `become`, `connect`, `output`, `at`, `show`, `on`, `screen`, `image`, `follows`, `clicked`, `pressed`, `released`, `start`, `enter`).

## Ekspresi

Dari yang dikerjakan paling akhir ke paling awal:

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
reading     = ( "arus" | "tegangan" | "frekuensi" ) terminal "-" terminal ;
device_value = ( "masukan" | "slider" | "kontrol" ) ( NAME | STRING ) ;
```

## Token

```text
NAME        = huruf_atau_garis_bawah { huruf | angka | "_" } ;
NUMBER      = digit { digit | "_" } [ "." digit { digit | "_" } ] [ ( "e" | "E" ) [ "+" | "-" ] digit { digit } ]
            | "0x" hex_digit { hex_digit | "_" }
            | "0b" ( "0" | "1" ) { "0" | "1" | "_" }
            | "0o" oct_digit { oct_digit | "_" } ;
STRING      = '"' { karakter | escape | "{" expr "}" } '"'
            | "'" { karakter | escape | "{" expr "}" } "'"
            | '"""' { karakter | NEWLINE | escape | "{" expr "}" } '"""' ;
UNIT        = salah satu satuan di daftar satuan, ditulis langsung setelah NUMBER di baris yang sama ;
komentar    = "#" { karakter } sampai akhir baris ;
```

Huruf yang diterima di nama termasuk huruf Unicode, `°`, `µ`, dan `Ω`. Titik koma `;` memisahkan beberapa perintah dalam satu baris, dan `\` di akhir baris menyambung baris itu dengan baris berikutnya.

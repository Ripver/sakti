---
title: Kata kunci
parent: Referensi
nav_order: 1
---

# Kata kunci

Kata kunci adalah kata yang sudah punya arti di Sakti, sehingga **tidak bisa dipakai sebagai nama** variabel, fungsi, parameter, atau keadaan. Setiap kata kunci punya bentuk Indonesia dan Inggris dengan arti yang sama, dan keduanya boleh dicampur dalam satu program.

## Alur dan perulangan

| Indonesia | Inggris | Arti |
|---|---|---|
| `jika` | `if` | jika syarat benar |
| `atau jika` | `elif`, `else if` | jika syarat sebelumnya salah dan syarat ini benar |
| `selain itu`, `selainnya` | `else` | jika semua syarat sebelumnya salah |
| `pilih` | `match` | memilih berdasarkan nilai |
| `kasus` | `case` | satu kemungkinan dalam `pilih` |
| `lainnya` | `default` | kalau tidak ada `kasus` yang cocok |
| `selama` | `while` | mengulang selama syarat benar |
| `untuk` | `for` | mengulang untuk setiap elemen atau hitungan |
| `dalam` | `in` | di dalam (perulangan dan pemeriksaan isi) |
| `dari` | `from` | awal hitungan dalam `untuk` |
| `sampai`, `ke` | `to` | akhir hitungan dalam `untuk`; pasangan terminal dalam `sambung` |
| `langkah` | `step` | loncatan hitungan |
| `ulangi` | `repeat` | mengulang beberapa kali |
| `kali` | `times` | dalam `ulangi n kali` |
| `berhenti` | `break` | keluar dari perulangan |
| `lanjut` | `continue` | ke putaran berikutnya |
| `lewati` | `pass` | tidak melakukan apa-apa |

## Fungsi, kelas, dan variabel

| Indonesia | Inggris | Arti |
|---|---|---|
| `fungsi` | `function`, `def` | membuat fungsi |
| `kembalikan` | `return` | mengakhiri fungsi dengan hasil |
| `kelas` | `class` | membuat kelas |
| `ini` | `this` | objek yang sedang dipakai |
| `induk` | `super` | method kelas induk |
| `tetap` | `const` | konstanta |
| `simpan` | `var` | variabel (di device: diisi sekali, bertahan antar langkah) |
| `global` | `global` | variabel paling luar |

## Error

| Indonesia | Inggris | Arti |
|---|---|---|
| `coba` | `try` | blok yang mungkin gagal |
| `tangkap` | `catch` | menangani kesalahan |
| `akhirnya` | `finally` | selalu dijalankan |
| `lempar` | `throw` | membuat kesalahan |
| `pastikan` | `assert` | memeriksa syarat yang harus benar |

## Nilai dan operator

| Indonesia | Inggris | Arti |
|---|---|---|
| `benar` | `true` | benar |
| `salah` | `false` | salah |
| `kosong` | `none`, `null` | tidak ada nilai |
| `dan` | `and` | dan |
| `atau` | `or` | atau |
| `bukan` | `not` | bukan |
| `mod` | `mod` | sisa bagi |
| `xor` | `xor` | XOR bit |

## Kata khusus device

Kata-kata berikut punya arti khusus di awal sebuah perintah device, tetapi **masih boleh** dipakai sebagai nama variabel biasa (misalnya `jadi = 5`), karena Sakti mengenalinya dari bentuk kalimatnya.

| Indonesia | Inggris | Bentuk |
|---|---|---|
| `keadaan:` | `states:` | `keadaan: mati, nyala` |
| `jadi` | `become` | `jadi nyala` |
| `saat` | `when` | `saat diklik:`, `saat masuk nyala:`, `saat syarat:` |
| `diklik`, `klik` | `clicked`, `click` | kejadian klik |
| `ditekan`, `tekan` | `pressed`, `press` | kejadian tombol ditekan |
| `dilepas`, `lepas` | `released`, `release` | kejadian tombol dilepas |
| `mulai` | `start` | kejadian device mulai |
| `masuk` | `enter` | kejadian masuk ke sebuah keadaan |
| `setiap` | `every` | `setiap 500 ms:` |
| `sambung ... ke ... saat ...` | `connect ... to ... while ...` | `sambung 1 ke 2 saat nyala` |
| `arus a-b` | `current a-b` | arus antara dua terminal |
| `tegangan a-b` | `voltage a-b` | tegangan antara dua terminal |
| `frekuensi a-b` | `frequency a-b` | frekuensi antara dua terminal |
| `masukan NAMA` | `input NAMA` | masukan digital |
| `slider "nama"`, `kontrol "nama"` | `control "nama"` | nilai slider atau dial |
| `keluarkan ... di ...` | `output ... at ...` | `keluarkan 230 V, 50 Hz di L N` |
| `tampil ... di layar n` | `show ... on screen n` | `tampil "OK" di layar 1` |
| `gambar ...`, `gambar ikut keadaan` | `image ...`, `image follows state` | gambar device |

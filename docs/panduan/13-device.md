---
title: 13. Membuat device
parent: Panduan
nav_order: 13
---

# Membuat device

Bab ini menjelaskan cara menulis **program device**: program yang menentukan perilaku sebuah komponen (MCB, kontaktor, timer, sensor, inverter, dan lainnya) di dalam simulator seperti BuildWire.

## Cara simulator menjalankan device

Simulator menghitung rangkaian langkah demi langkah, beberapa kali setiap detik. Di setiap langkah:

1. simulator menghitung tegangan dan arus di seluruh rangkaian,
2. program device membaca arus, tegangan, tombol, dan slider-nya,
3. program device memutuskan kontak mana yang tersambung, tegangan apa yang dikeluarkan, dan apa yang tampil di layarnya,
4. simulator memakai keputusan itu di langkah berikutnya.

Yang penting: **program device tidak mengalirkan arus sendiri**. Program cukup mengatakan "terminal 1 dan 2 tersambung saat MCB menyala". Menghitung arus yang lewat, menyalakan lampu di ujung kabel, dan seterusnya adalah pekerjaan simulator.

## Bagian-bagian program device

Program device dibagi tiga secara otomatis:

| Bagian | Isinya | Kapan dijalankan |
|---|---|---|
| Persiapan | `keadaan:`, variabel `simpan` dan `tetap`, `fungsi`, `kelas` | sekali, saat device mulai |
| Penanganan kejadian | blok `saat ...:` dan `setiap ...:` | saat kejadiannya terjadi |
| Bagian utama | semua perintah lain di tingkat paling luar | setiap langkah simulasi |

Variabel biasa di bagian utama dihitung ulang setiap langkah. Variabel yang dibuat dengan `simpan` hanya diisi sekali, lalu nilainya bertahan dari langkah ke langkah. Itulah cara device "mengingat" sesuatu, misalnya panas bimetal atau lamanya timer berjalan.

```sakti-device
simpan jumlah_langkah = 0     # diisi sekali
jumlah_langkah += 1           # bertambah setiap langkah
tampil jumlah_langkah di layar 1
```

## Keadaan

`keadaan: a, b, c` (Inggris: `states:`) menyebut keadaan-keadaan device. Keadaan pertama adalah keadaan awal.

- `jadi b` (Inggris: `become b`) mengganti keadaan.
- Nama keadaan bisa dipakai sebagai syarat: `jika nyala:` benar saat device dalam keadaan `nyala`.
- `keadaan` (Inggris: `state`) berisi nama keadaan sekarang, sebagai teks.
- Nama keadaan tidak boleh sama dengan kata kunci. Misalnya `berhenti` adalah kata kunci, jadi pakai `diam` atau `stop`.

```sakti-device
keadaan: mati, nyala

saat diklik:
    jika nyala: jadi mati
    selain itu: jadi nyala

tampil keadaan di layar 1
gambar ikut keadaan
```

`jadi` di dalam bentuk singkat juga boleh: `jadi terang jika padam selain itu padam`.

## Kontak: sambung

`sambung a ke b saat syarat` (Inggris: `connect a to b while syarat`) menentukan apakah terminal `a` dan `b` tersambung pada langkah ini. Tanpa `saat`, keduanya selalu tersambung.

```sakti-device
keadaan: lepas, narik

jika tegangan A1-A2 >= 196 V:
    jadi narik
atau jika tegangan A1-A2 < 138 V:
    jadi lepas

sambung 1 ke 2 saat narik      # kontak utama
sambung 13 ke 14 saat narik    # kontak bantu NO
sambung 21 ke 22 saat lepas    # kontak bantu NC
```

Nama terminal boleh angka (`1`, `13`), nama (`A1`, `X2`, `COM`, `NO`), atau teks (`"L+"`).

Tulis `sambung` di tingkat paling luar dengan `saat`, seperti contoh di atas. Kalau sebuah `sambung` ada di dalam `jika` dan baris itu tidak dijalankan, simulator memakai keputusan terakhir untuk pasangan terminal itu.

## Membaca rangkaian

| Bentuk | Inggris | Hasil |
|---|---|---|
| `arus a-b` | `current a-b` | arus yang lewat di device antara terminal `a` dan `b`, dalam ampere |
| `tegangan a-b` | `voltage a-b` | tegangan antara `a` dan `b`, dalam volt (DC bertanda, AC nilai efektif) |
| `frekuensi a-b` | `frequency a-b` | frekuensi tegangan antara `a` dan `b`, dalam hertz (0 untuk DC) |
| `masukan NAMA` | `input NAMA` | apakah terminal masukan digital `NAMA` diberi tegangan |
| `slider "nama"` | `kontrol`, `control` | nilai slider atau dial `"nama"` di badan device |

Bentuk fungsinya juga ada, misalnya `arus("1", "2")`.

```sakti-device
I = arus 1-2
V = tegangan L-N
jika masukan START dan V > 200 V:
    tampil "{bulat(I, 1)}" di layar 1
```

Slider dan dial diatur di pembuat device (nama, rentang, nilai awal). Program membacanya sebagai angka polos.

## Mengeluarkan tegangan

`keluarkan tegangan, frekuensi di terminal...` (Inggris: `output ... at ...`) membuat device menjadi sumber tegangan di terminal-terminal itu. Tanpa frekuensi, keluarannya DC.

```sakti-device
keluarkan 24 V di "L+" M
keluarkan 400 V, 50 Hz di U V W
```

## Layar dan gambar

- `tampil nilai di layar n` (Inggris: `show ... on screen n`) menulis ke layar nomor `n`. Tanpa `di layar`, ke layar 1.
- `gambar "nama"` (Inggris: `image "nama"`) memilih gambar device.
- `gambar ikut keadaan` (Inggris: `image follows state`) memakai gambar yang namanya sama dengan keadaan sekarang.

## Kejadian

| Bentuk | Inggris | Dijalankan saat |
|---|---|---|
| `saat diklik:` | `when clicked:` | device diklik |
| `saat ditekan:` | `when pressed:` | tombol mouse ditekan pada device |
| `saat dilepas:` | `when released:` | tombol mouse dilepas |
| `saat mulai:` | `when start:` | device mulai (sekali, setelah persiapan) |
| `saat masuk nyala:` | `when enter on:` | device berpindah ke keadaan `nyala` |
| `saat syarat:` | `when syarat:` | syaratnya **berubah menjadi** benar (sekali, tidak di setiap langkah) |
| `setiap 500 ms:` | `every 500 ms:` | berulang dengan periode itu |

`saat diklik` juga bisa ditulis `saat klik`, dan `ditekan`/`dilepas` juga `tekan`/`lepas`.

```sakti-device
keadaan: padam, terang
simpan cepat = salah

saat diklik:
    cepat = bukan cepat

setiap 250 ms:
    jika cepat:
        jadi terang jika padam selain itu padam

setiap 1 s:
    jika bukan cepat:
        jadi terang jika padam selain itu padam

gambar ikut keadaan
```

`saat syarat:` hanya berjalan sekali setiap kali syaratnya berubah dari salah ke benar. Untuk sesuatu yang harus terjadi selama syaratnya benar, pakai `jika` di bagian utama.

## Waktu

- `dt` adalah lamanya satu langkah simulasi (bersatuan detik, misalnya `100 ms`).
- `waktu()` (Inggris: `time()`) adalah waktu simulasi sejak device mulai.

Timer dibuat dengan menjumlahkan `dt` ke variabel `simpan`:

```sakti-device
keadaan: diam, menghitung, habis
simpan berjalan = 0 s

jika tegangan A1-A2 < 180 V:
    jadi diam
    berjalan = 0 s
atau jika diam:
    jadi menghitung

jika menghitung:
    berjalan += dt
    jika berjalan >= slider "waktu" * 1 s:
        jadi habis

sambung 15 ke 18 saat habis
```

## Membantu perhitungan

| Fungsi | Kegunaan |
|---|---|
| `ramp(sekarang, target, laju)` | bergerak ke `target` paling cepat `laju` per detik; dipakai untuk akselerasi VFD, soft start |
| `tapis(sebelumnya, baru, tau)` / `lowpass` | menghaluskan nilai yang meloncat (filter orde satu, konstanta waktu `tau`) |
| `interpolasi(tabel, x)` / `interpolate` | membaca kurva dari tabel `[[x1, y1], [x2, y2], ...]` dengan garis lurus di antaranya |
| `PID(kp, ki, kd, min, max)` | pengendali PID; `.hitung(target, terukur)` memberi keluaran setiap langkah |
| `batasi(x, bawah, atas)` / `clamp` | menjaga nilai di dalam rentang |

```sakti-device
simpan freq = 0 Hz
target = slider "kecepatan" * 1 Hz
freq = ramp(freq, target, 10 Hz/s)
keluarkan 400 V * freq / 50 Hz, freq di U V W
tampil "{bulat(freq, 1)} Hz" di layar 1
```

```sakti-device
simpan pengatur = PID(4, 0.2, 1, min = 0, max = 100)
simpan suhu = 25
daya = pengatur.hitung(slider "setpoint", suhu)
suhu = suhu + (daya * 0.02 - (suhu - 25) * 0.01) * nilai(dt)
tampil "PV {bulat(suhu, 1)}" di layar 1
```

## Contoh lengkap: MCB

```sakti-device
# MCB 1 kutub 10 A
keadaan: mati, nyala, trip
tetap RATING = 10 A
simpan panas = 0

saat diklik:
    jika nyala:
        jadi mati
    selain itu:
        jadi nyala
        panas = 0

sambung 1 ke 2 saat nyala

I = arus 1-2

# Hubung singkat: trip seketika di atas 5 kali rating.
jika I > 5 * RATING:
    jadi trip

# Beban lebih: bimetal memanas sebanding (I / rating)², lalu trip.
panas = batasi(panas + ((I / RATING) ^ 2 - 1) * nilai(dt), 0, 100)
jika panas > 30:
    jadi trip

gambar ikut keadaan
```

Cara kerjanya:

1. Saat mulai, MCB dalam keadaan `mati` dan `panas` bernilai 0.
2. Klik pertama membuatnya `nyala`, jadi terminal 1 dan 2 tersambung, dan simulator mulai mengalirkan arus ke beban.
3. Di setiap langkah, program membaca arusnya. Arus di atas 50 A langsung membuatnya `trip`.
4. Arus sedikit di atas 10 A menaikkan `panas` pelan-pelan. Kalau terus berlanjut, MCB `trip` setelah beberapa detik, seperti bimetal sungguhan.
5. Saat `trip`, kontaknya terbuka. Klik berikutnya menyalakannya lagi.

## Batas dan keamanan

- Program device tidak bisa membuka file, internet, atau apa pun di luar device-nya sendiri.
- Setiap langkah simulasi boleh menjalankan paling banyak 200.000 perintah. Program yang lebih lama dari itu dihentikan dan device menampilkan pesan errornya, tanpa membuat simulator macet.
- Program device yang sama selalu memberi hasil yang sama untuk masukan yang sama. `acak()` pun memakai urutan acak yang tetap.

## Mencoba tanpa simulator

Program device bisa dicoba di terminal:

```text
sakti device mcb.skt 5
```

Program dijalankan selama 5 detik simulasi tanpa rangkaian (semua arus dan tegangan 0), lalu keadaan, kontak, keluaran, dan layarnya ditampilkan.

Contoh device lain ada di [Contoh](../contoh.md).

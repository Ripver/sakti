import 'package:sakti/sakti.dart';
import 'package:test/test.dart';

/// Runs a program and returns its printed lines.
List<String> run(String source) => runSakti(source);

/// Runs a program and returns the error it stops with.
SaktiError fails(String source) {
  try {
    runSakti(source);
  } on SaktiError catch (e) {
    return e;
  }
  fail('Program ini seharusnya gagal:\n$source');
}

void main() {
  group('dasar', () {
    test('tulis, variabel dan aritmetika', () {
      expect(run('''
x = 7
y = 2
tulis(x + y, x - y, x * y, x / y)
tulis(x // y, x mod y, 2 ^ 10, -x)
'''), ['9 5 14 3.5', '3 1 1024 -7']);
    });

    test('kata kunci Indonesia dan Inggris bisa dicampur', () {
      expect(run('''
jika 1 < 2:
    print("a")
else:
    tulis("b")
if benar and not false:
    tulis("c")
'''), ['a', 'c']);
    });

    test('prioritas operator dan perbandingan berantai', () {
      expect(run('tulis(2 + 3 * 4 ^ 2, (2 + 3) * 4, 1 < 2 < 3, 3 > 2 > 2)'), ['50 20 benar salah']);
    });

    test('teks dengan interpolasi, escape dan method', () {
      expect(run(r'''
nama = "BuildWire"
tulis("Halo {nama}! {1 + 1}")
tulis("baris\tbaru", "kurung \{ }")
tulis("abc".besar(), "A,B".pisah(","), "  x  ".rapikan(), "halo".panjang())
tulis("ab" * 3, "x" + 1)
'''), ['Halo BuildWire! 2', 'baris\tbaru kurung { }', 'ABC ["A", "B"] x 4', 'ababab x1']);
    });

    test('teks tiga kutip boleh beberapa baris', () {
      expect(run('t = """a\nb"""\ntulis(panjang(t))'), ['3']);
    });

    test('angka hex, biner, oktal, pemisah ribuan dan eksponen', () {
      expect(run('tulis(0xFF, 0b1010, 0o17, 1_000_000, 1.5e3)'), ['255 10 15 1000000 1500']);
    });

    test('konstanta tidak bisa diubah', () {
      final e = fails('tetap PI2 = 6.28\nPI2 = 1');
      expect(e.message, contains('konstanta'));
    });

    test('bentuk singkat jika ... selain itu', () {
      expect(run('x = 5\ntulis("besar" jika x > 3 selain itu "kecil")'), ['besar']);
    });
  });

  group('satuan', () {
    test('angka bersatuan dihitung dan ditampilkan dengan awalan', () {
      expect(run('''
I = 10 mA
R = 2.2 kΩ
tulis(I * R, 230 V * 5 A, 1500 W, 0.5 s, 3 * 50 Hz)
'''), ['22 V 1.15 kW 1.5 kW 500 ms 150 Hz']);
    });

    test('satuan yang tidak cocok ditolak dengan pesan jelas', () {
      final e = fails('x = 5 A + 3 V');
      expect(e.message, contains('Satuan tidak cocok'));
      expect(e.line, 1);
    });

    test('angka polos mengikuti satuan pasangannya, dan perbandingan bekerja', () {
      expect(run('tulis(2 A + 3, 50 mA < 1 A, 60 % * 200 V, 1500 rpm)'), ['5 A benar 120 V 25 Hz']);
    });

    test('konversi satuan dan satuan gabungan', () {
      expect(run('''
tulis(dalam_satuan(1.5 A, "mA"), satuan(10 Hz/s), nilai(3 kV))
tulis(akar(16 V * 4 V), dengan_satuan(5, "kW"))
'''), ['1500 Hz/s 3000', '8 V 5 kW']);
    });
  });

  group('alur', () {
    test('jika, atau jika, selain itu', () {
      expect(run('''
untuk n dalam [5, 15, 25]:
    jika n < 10:
        tulis("kecil")
    atau jika n < 20:
        tulis("sedang")
    selain itu:
        tulis("besar")
'''), ['kecil', 'sedang', 'besar']);
    });

    test('selama, berhenti dan lanjut', () {
      expect(run('''
i = 0
hasil = []
selama benar:
    i += 1
    jika i mod 2 == 0: lanjut
    jika i > 7: berhenti
    hasil.tambah(i)
tulis(hasil)
'''), ['[1, 3, 5, 7]']);
    });

    test('untuk dari ... sampai ... langkah, ulangi ... kali', () {
      expect(run('''
s = []
untuk i dari 10 sampai 1 langkah -3:
    s.tambah(i)
ulangi 3 kali:
    s.tambah("x")
for k from 1 to 3:
    s.add(k)
tulis(s)
'''), ['[10, 7, 4, 1, "x", "x", "x", 1, 2, 3]']);
    });

    test('pilih / kasus / lainnya', () {
      expect(run('''
fungsi nama_hari(h):
    pilih h:
        kasus 1, 7:
            kembalikan "akhir pekan"
        kasus 2:
            kembalikan "senin"
        lainnya:
            kembalikan "hari kerja"
tulis(nama_hari(1), nama_hari(2), nama_hari(4))
'''), ['akhir pekan senin hari kerja']);
    });
  });

  group('fungsi', () {
    test('parameter bawaan, argumen bernama, rekursi', () {
      expect(run('''
fungsi daya(v, i = 1 A, cos_phi = 1):
    kembalikan v * i * cos_phi
fungsi faktorial(n):
    jika n <= 1: kembalikan 1
    kembalikan n * faktorial(n - 1)
tulis(daya(230 V), daya(230 V, 2 A), daya(400 V, cos_phi = 0.8, i = 10 A))
tulis(faktorial(10))
'''), ['230 W 460 W 3.2 kW', '3628800']);
    });

    test('fungsi singkat, fungsi sebagai nilai dan closure', () {
      expect(run('''
kuadrat = (x) => x * x
fungsi pembuat_penghitung():
    hitungan = 0
    fungsi tambah():
        hitungan = hitungan + 1
        kembalikan hitungan
    kembalikan tambah
c = pembuat_penghitung()
c()
c()
tulis(kuadrat(7), c(), peta(x => x * 10, [1, 2]), saring((x) => x > 1, [1, 2, 3]))
'''), ['49 3 [10, 20] [2, 3]']);
    });

    test('argumen yang kurang atau berlebih dijelaskan', () {
      expect(fails('fungsi f(a): kembalikan a\nf()').message, contains('butuh argumen "a"'));
      expect(fails('fungsi f(a): kembalikan a\nf(1, 2)').message, contains('paling banyak 1'));
    });

    test('global mengubah variabel paling luar', () {
      expect(run('''
total = 0
fungsi tambah(x):
    global total
    total = total + x
tambah(5)
tambah(7)
tulis(total)
'''), ['12']);
    });
  });

  group('koleksi', () {
    test('list: indeks negatif, potongan, method', () {
      expect(run('''
a = [3, 1, 4, 1, 5, 9, 2, 6]
tulis(a[0], a[-1], a[2:5], a[::2], a[::-1][0:2])
a.urutkan()
tulis(a, a.indeks(5), a.berisi(9), panjang(a))
b = a.salin()
b.hapus(1)
tulis(b, jumlah(a), min(a), max(3, 8, 2))
'''), ['3 6 [4, 1, 5] [3, 4, 5, 2] [6, 2]', '[1, 1, 2, 3, 4, 5, 6, 9] 5 benar 8', '[1, 2, 3, 4, 5, 6, 9] 31 1 8']);
    });

    test('map: kunci, nilai, perulangan pasangan', () {
      expect(run('''
rating = {"MCB": 10 A, "MCCB": 100 A}
rating["RCBO"] = 16 A
untuk nama, arus dalam rating:
    tulis(nama, arus)
tulis(rating.ada("MCB"), rating.ambil("X", "tidak ada"), panjang(rating))
'''), ['MCB 10 A', 'MCCB 100 A', 'RCBO 16 A', 'benar tidak ada 3']);
    });

    test('isi beberapa variabel sekaligus dan tukar nilai', () {
      expect(run('a, b = 1, 2\na, b = b, a\nx, y = [5, 6]\ntulis(a, b, x, y)'), ['2 1 5 6']);
    });

    test('urutkan dengan kunci, enumerasi, pasangkan', () {
      expect(run('''
data = [["KM1", 3], ["KM2", 1], ["KM3", 2]]
tulis(urutkan(data, kunci = (d) => d[1]))
untuk i, x dalam enumerasi(["a", "b"], 1):
    tulis(i, x)
tulis(pasangkan([1, 2], ["x", "y"]))
'''), ['[["KM2", 1], ["KM3", 2], ["KM1", 3]]', '1 a', '2 b', '[[1, "x"], [2, "y"]]']);
    });
  });

  group('kelas', () {
    test('konstruktor, method, pewarisan dan induk', () {
      expect(run('''
kelas Beban:
    fungsi buat(nama, daya):
        ini.nama = nama
        ini.daya = daya
    fungsi arus(v):
        kembalikan ini.daya / v
    fungsi sebagai_teks():
        kembalikan "{ini.nama} ({ini.daya})"

kelas Motor(Beban):
    fungsi buat(nama, daya, efisiensi):
        induk.buat(nama, daya)
        ini.efisiensi = efisiensi
    fungsi arus(v):
        kembalikan induk.arus(v) / ini.efisiensi

m = Motor("M1", 2.2 kW, 0.88)
tulis(m, m.arus(400 V), jenis(m))
'''), ['M1 (2.2 kW) 6.25 A Motor']);
    });

    test('kelas tanpa konstruktor dibuat dengan argumen bernama', () {
      expect(run('kelas Titik:\n    lewati\np = Titik(x = 1, y = 2)\ntulis(p.x + p.y)'), ['3']);
    });
  });

  group('error', () {
    test('coba, tangkap, akhirnya dan lempar', () {
      expect(run('''
fungsi bagi(a, b):
    jika b == 0:
        lempar "pembagi nol"
    kembalikan a / b
coba:
    bagi(1, 0)
tangkap e:
    tulis("tertangkap:", e)
akhirnya:
    tulis("selesai")
coba:
    x = [1][5]
tangkap pesan:
    tulis(pesan)
'''), ['tertangkap: pembagi nol', 'selesai', 'Indeks 5 di luar jangkauan (panjangnya 1).']);
    });

    test('pastikan gagal menghentikan program dengan pesannya', () {
      expect(fails('pastikan 1 > 2, "harus lebih besar"').message, 'Pastikan gagal: harus lebih besar');
    });

    test('kesalahan tata bahasa menyebut baris dan sarannya', () {
      final e = fails('x = 1\njika x > 0\n    tulis(x)');
      expect(e.kind, 'Sintaks');
      expect(e.line, 2);
      expect(e.message, contains('":"'));
    });

    test('nama yang salah ketik diberi saran', () {
      expect(fails('tegangan_masuk = 230 V\ntulis(tegangan_masuk + tegangan_msuk)').message, contains('Mungkin maksudnya "tegangan_masuk"'));
    });

    test('perulangan tanpa akhir dihentikan, dan tidak bisa ditangkap', () {
      expect(() => runSakti('coba:\n    selama benar:\n        x = 1\ntangkap e:\n    tulis(e)', maxSteps: 10000), throwsA(isA<SaktiFatal>()));
    });

    test('rekursi tanpa akhir dihentikan', () {
      expect(() => runSakti('fungsi f(): kembalikan f()\nf()'), throwsA(isA<SaktiFatal>()));
    });
  });

  group('bit dan tingkat rendah', () {
    test('operasi bit, geser, hex, biner dan lebar tetap', () {
      expect(run('''
x = 0b1100
tulis(x & 0b1010, x | 1, x xor 0b1111, ~0, 1 << 4, 0x80 >> 7)
tulis(hex(255), hex(10, 4), bin(5, 8), bit(0b100, 2), setel_bit(0, 3), hapus_bit(15, 0))
tulis(u8(300), i8(200), u16(-1), i16(40000))
'''), ['8 13 3 -1 16 1', '0xFF 0x000A 0b00000101 benar 8 14', '44 -56 65535 -25536']);
    });

    test('operasi bit pada angka bersatuan atau pecahan ditolak', () {
      expect(fails('x = 5 A & 1').message, contains('tanpa satuan'));
      expect(fails('x = 3.5 & 1').message, contains('bilangan bulat'));
    });
  });

  group('pustaka', () {
    test('matematika', () {
      expect(run('tulis(bulat(pi, 3), akar(2) ^ 2 > 1.99, bulat(sin(pi / 2)), log(1000), mutlak(-3 V), batasi(15, 0, 10))'), ['3.142 benar 1 3 3 V 10']);
    });

    test('interpolasi kurva dan rata-rata', () {
      expect(run('''
kurva = [[0 s, 0 A], [1 s, 10 A], [3 s, 30 A]]
tulis(interpolasi(kurva, 0.5 s), interpolasi(kurva, 2 s), interpolasi(kurva, 9 s), rata_rata([1, 2, 3, 4]))
'''), ['5 A 20 A 30 A 2.5']);
    });

    test('angka dari teks, termasuk satuannya', () {
      expect(run('tulis(angka("12.5") + 1, angka("10 mA"), jenis(angka("3")))'), ['13.5 10 mA angka']);
    });
  });
}

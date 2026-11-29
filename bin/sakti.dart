import 'dart:io';

import 'package:sakti/sakti.dart';

const _usage = '''
Sakti 0.1.0

Pemakaian:
  sakti jalankan <file.skt>        menjalankan program   (run)
  sakti cek <file.skt>             memeriksa tata bahasa (check)
  sakti device <file.skt> [detik]  mensimulasikan program device tanpa rangkaian
  sakti versi                      versi Sakti           (version)
''';

void main(List<String> args) {
  if (args.isEmpty) {
    stdout.write(_usage);
    exit(64);
  }
  final command = args.first;
  switch (command) {
    case 'versi' || 'version' || '--version':
      stdout.writeln('Sakti 0.1.0');
      return;
    case 'jalankan' || 'run' || 'cek' || 'check' || 'device':
      if (args.length < 2) {
        stdout.write(_usage);
        exit(64);
      }
      final file = File(args[1]);
      if (!file.existsSync()) {
        stderr.writeln('File "${args[1]}" tidak ditemukan.');
        exit(66);
      }
      final source = file.readAsStringSync();
      try {
        if (command == 'cek' || command == 'check') {
          parse(source);
          stdout.writeln('${args[1]}: tata bahasa benar.');
        } else if (command == 'device') {
          final seconds = args.length > 2 ? double.parse(args[2]) : 1.0;
          final host = ConsoleHost(stdout.writeln);
          final device = SaktiDevice(source, host: host)..start();
          for (var t = 0.0; t < seconds - 1e-9; t += 0.1) {
            device.step(0.1);
          }
          stdout.writeln('keadaan: ${device.state ?? '-'}');
          host.connections.forEach((k, v) => stdout.writeln('sambung $k: ${v ? 'tersambung' : 'terputus'}'));
          host.outputs.forEach((k, v) => stdout.writeln('keluaran $k: ${formatQuantity(v.$1, const Dim(0, 1))}, ${formatQuantity(v.$2, const Dim(0, 0, -1))}'));
          host.screens.forEach((k, v) => stdout.writeln('layar $k: $v'));
        } else {
          Interpreter(host: ConsoleHost(stdout.writeln)).run(source);
        }
      } on SaktiError catch (error) {
        stderr.writeln('${args[1]}: $error');
        exit(1);
      }
    default:
      stdout.write(_usage);
      exit(64);
  }
}

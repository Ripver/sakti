import 'dart:io';

import 'package:sakti/sakti.dart';

const _usage = '''
Sakti 0.1.0

Pemakaian:
  sakti jalankan <file.skt>        menjalankan program   (run)
  sakti cek <file.skt>             memeriksa tata bahasa (check)
  sakti device <file.skt> [detik]  mensimulasikan program device tanpa rangkaian
  sakti versi                      versi Sakti           (version)

Tambahkan --en untuk hasil dan pesan error dalam bahasa Inggris.
Add --en for output and error messages in English.
''';

void main(List<String> arguments) {
  final english = arguments.contains('--en') || arguments.contains('--english');
  final args = [for (final a in arguments) if (a != '--en' && a != '--english') a];
  String say(String id, String en) => english ? en : id;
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
        stderr.writeln(say('File "${args[1]}" tidak ditemukan.', 'File "${args[1]}" not found.'));
        exit(66);
      }
      final source = file.readAsStringSync();
      try {
        if (command == 'cek' || command == 'check') {
          withLanguage(english, () => parse(source));
          stdout.writeln(say('${args[1]}: tata bahasa benar.', '${args[1]}: the grammar is correct.'));
        } else if (command == 'device') {
          final seconds = args.length > 2 ? double.parse(args[2]) : 1.0;
          final host = ConsoleHost(stdout.writeln);
          final device = SaktiDevice(source, host: host, english: english)..start();
          for (var t = 0.0; t < seconds - 1e-9; t += 0.1) {
            device.step(0.1);
          }
          stdout.writeln('${say('keadaan', 'state')}: ${device.state ?? '-'}');
          host.connections.forEach((k, v) => stdout.writeln('${say('sambung', 'connect')} $k: ${v ? say('tersambung', 'closed') : say('terputus', 'open')}'));
          host.outputs.forEach((k, v) => stdout.writeln('${say('keluaran', 'output')} $k: ${formatQuantity(v.$1, const Dim(0, 1))}, ${formatQuantity(v.$2, const Dim(0, 0, -1))}'));
          host.screens.forEach((k, v) => stdout.writeln('${say('layar', 'screen')} $k: $v'));
        } else {
          Interpreter(host: ConsoleHost(stdout.writeln), english: english).run(source);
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

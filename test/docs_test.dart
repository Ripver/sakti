import 'dart:io';

import 'package:sakti/sakti.dart';
import 'package:test/test.dart';

/// Every ```sakti block in the documentation runs, and when a ```keluaran (or ```output) block follows it, prints exactly that.
/// Pages under docs/en run with English output (`true`, `none`).
/// ```sakti-device blocks are device programs: they must start and run a few steps without an error.
void main() {
  final pages = Directory('docs').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.md')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final fence = RegExp(r'```([\w-]*)\n(.*?)```', dotAll: true);
  for (final page in pages) {
    final blocks = fence.allMatches(page.readAsStringSync().replaceAll('\r\n', '\n')).toList();
    for (var i = 0; i < blocks.length; i++) {
      final lang = blocks[i].group(1);
      final code = blocks[i].group(2)!;
      final path = page.path.replaceAll('\\', '/');
      final english = path.startsWith('docs/en/');
      final name = '$path blok ${i + 1}';
      if (lang == 'sakti') {
        final expected = i + 1 < blocks.length && const ['keluaran', 'output'].contains(blocks[i + 1].group(1)) ? blocks[i + 1].group(2)! : null;
        test(name, () {
          final printed = runSakti(code, english: english);
          if (expected != null) expect(printed.join('\n'), expected.trimRight(), reason: code);
        });
      } else if (lang == 'sakti-device') {
        test(name, () {
          final host = ConsoleHost()
            ..controls.addAll({'kecepatan': 30, 'waktu': 2, 'level': 50, 'setpoint': 50})
            ..voltages.addAll({'A1-A2': 230, 'L-N': 230});
          final device = SaktiDevice(code, host: host)..start();
          device.click();
          for (var s = 0; s < 20; s++) {
            device.step(0.1);
          }
        });
      }
    }
  }
}

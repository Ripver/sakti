import 'errors.dart';

enum T { number, string, ident, kw, op, newline, indent, dedent, eof }

class Token {
  Token(this.type, this.text, this.line, this.column, [this.value]);

  final T type;

  /// For keywords, the canonical (English) name whatever language was written; otherwise the source text.
  final String text;
  final int line;
  final int column;

  /// A number's value, or a string's parts (text pieces and `{expression}` sources).
  final Object? value;

  bool isKw(String name) => type == T.kw && text == name;
  bool isOp(String op) => type == T.op && text == op;
  bool isIdent([String? name]) => type == T.ident && (name == null || text == name);

  @override
  String toString() => '$type($text)@$line:$column';
}

/// A piece of an interpolated string: literal text, or an expression to evaluate.
class StringPart {
  const StringPart(this.text, {this.isExpr = false, this.line = 0, this.column = 0});

  final String text;
  final bool isExpr;
  final int line;
  final int column;
}

/// Reserved words, Indonesian and English, mapped to one canonical name.
const Map<String, String> kKeywords = {
  'jika': 'if', 'if': 'if', 'elif': 'elif',
  'else': 'else',
  'selama': 'while', 'while': 'while',
  'untuk': 'for', 'for': 'for',
  'dalam': 'in', 'in': 'in',
  'dari': 'from', 'from': 'from',
  'sampai': 'to', 'ke': 'to', 'to': 'to',
  'langkah': 'step', 'step': 'step',
  'ulangi': 'repeat', 'repeat': 'repeat',
  'kali': 'times', 'times': 'times',
  'berhenti': 'break', 'break': 'break',
  'lanjut': 'continue', 'continue': 'continue',
  'lewati': 'pass', 'pass': 'pass',
  'fungsi': 'function', 'function': 'function', 'def': 'function',
  'kembalikan': 'return', 'return': 'return',
  'kelas': 'class', 'class': 'class',
  'ini': 'this', 'this': 'this',
  'induk': 'super', 'super': 'super',
  'coba': 'try', 'try': 'try',
  'tangkap': 'catch', 'catch': 'catch',
  'akhirnya': 'finally', 'finally': 'finally',
  'lempar': 'throw', 'throw': 'throw',
  'pilih': 'match', 'match': 'match',
  'kasus': 'case', 'case': 'case',
  'lainnya': 'default', 'default': 'default',
  'benar': 'true', 'true': 'true',
  'salah': 'false', 'false': 'false',
  'kosong': 'none', 'none': 'none', 'null': 'none',
  'dan': 'and', 'and': 'and',
  'atau': 'or', 'or': 'or',
  'bukan': 'not', 'not': 'not',
  'tetap': 'const', 'const': 'const',
  'simpan': 'var', 'var': 'var',
  'global': 'global',
  'pastikan': 'assert', 'assert': 'assert',
  'mod': 'mod',
  'xor': 'xor',
};

const _ops = [
  '//=', '<<=', '>>=', '**',
  '==', '!=', '<=', '>=', '+=', '-=', '*=', '/=', '^=', '//', '<<', '>>', '=>', '&=', '|=',
  '+', '-', '*', '/', '^', '%', '=', '<', '>', '(', ')', '[', ']', '{', '}', ',', ':', '.', '&', '|', '~', ';',
];

bool _isIdentStart(int c) =>
    (c >= 0x41 && c <= 0x5A) || (c >= 0x61 && c <= 0x7A) || c == 0x5F || c == 0xB0 || c == 0xB5 || c == 0x3A9 || c > 0x7F;

bool _isIdentPart(int c) => _isIdentStart(c) || (c >= 0x30 && c <= 0x39);

bool _isDigit(int c) => c >= 0x30 && c <= 0x39;

/// Turns Sakti source into tokens, with INDENT and DEDENT for blocks.
List<Token> tokenize(String source) => _Lexer(source.replaceAll('\r\n', '\n').replaceAll('\r', '\n')).run();

class _Lexer {
  _Lexer(this.src);

  final String src;
  int pos = 0;
  int line = 1;
  int col = 1;
  int depth = 0; // inside (), [] or {}
  final tokens = <Token>[];
  final indents = <int>[0];

  int get c => pos < src.length ? src.codeUnitAt(pos) : -1;
  int peek([int ahead = 1]) => pos + ahead < src.length ? src.codeUnitAt(pos + ahead) : -1;

  void advance([int n = 1]) {
    for (var i = 0; i < n && pos < src.length; i++) {
      if (src.codeUnitAt(pos) == 0x0A) {
        line++;
        col = 1;
      } else {
        col++;
      }
      pos++;
    }
  }

  Never fail(String message, [int? l, int? co]) => throw SaktiError(message, line: l ?? line, column: co ?? col, kind: 'Sintaks');

  List<Token> run() {
    var atLineStart = true;
    while (pos < src.length) {
      if (atLineStart && depth == 0) {
        // A blank or comment-only line is skipped whole; the next line starts afresh.
        if (_indentation()) continue;
        atLineStart = false;
      }
      final ch = c;
      if (ch == 0x0A) {
        if (depth == 0 && tokens.isNotEmpty && tokens.last.type != T.newline) tokens.add(Token(T.newline, '\n', line, col));
        advance();
        // Inside brackets a new line continues the expression; it is not the start of a statement.
        atLineStart = depth == 0;
        continue;
      }
      if (ch == 0x20 || ch == 0x09) {
        advance();
        continue;
      }
      if (ch == 0x23) {
        // A comment runs to the end of the line.
        while (c != -1 && c != 0x0A) {
          advance();
        }
        continue;
      }
      if (ch == 0x5C && peek() == 0x0A) {
        // A backslash at the end of a line joins it to the next.
        advance(2);
        continue;
      }
      if (_isDigit(ch) || (ch == 0x2E && _isDigit(peek()))) {
        _number();
        continue;
      }
      if (ch == 0x22 || ch == 0x27) {
        _string();
        continue;
      }
      if (_isIdentStart(ch)) {
        _word();
        continue;
      }
      _operator();
    }
    if (tokens.isNotEmpty && tokens.last.type != T.newline) tokens.add(Token(T.newline, '\n', line, col));
    while (indents.length > 1) {
      indents.removeLast();
      tokens.add(Token(T.dedent, '', line, col));
    }
    tokens.add(Token(T.eof, '', line, col));
    return _merge(tokens);
  }

  /// Measures a line's indentation and emits INDENT/DEDENT. Returns true when the line was blank or a comment.
  bool _indentation() {
    var width = 0;
    var p = pos;
    while (p < src.length && (src.codeUnitAt(p) == 0x20 || src.codeUnitAt(p) == 0x09)) {
      width += src.codeUnitAt(p) == 0x09 ? 4 : 1;
      p++;
    }
    final next = p < src.length ? src.codeUnitAt(p) : -1;
    if (next == 0x0A || next == 0x23 || next == -1) {
      // Blank or comment-only lines do not change the indentation.
      while (pos < src.length && src.codeUnitAt(pos) != 0x0A) {
        advance();
      }
      if (c == 0x0A) advance();
      return true;
    }
    advance(p - pos);
    if (width > indents.last) {
      indents.add(width);
      tokens.add(Token(T.indent, '', line, 1));
    } else {
      while (width < indents.last) {
        indents.removeLast();
        tokens.add(Token(T.dedent, '', line, 1));
      }
      if (width != indents.last) fail(tr('Indentasi tidak sejajar dengan baris-baris sebelumnya.', 'The indentation does not line up with the lines before.'));
    }
    return false;
  }

  void _number() {
    final l = line, co = col;
    final start = pos;
    double value;
    if (c == 0x30 && (peek() == 0x78 || peek() == 0x58 || peek() == 0x62 || peek() == 0x42 || peek() == 0x6F || peek() == 0x4F)) {
      final kind = String.fromCharCode(peek()).toLowerCase();
      advance(2);
      final digits = StringBuffer();
      while (c != -1 && (_isIdentPart(c))) {
        if (c != 0x5F) digits.writeCharCode(c);
        advance();
      }
      final radix = kind == 'x' ? 16 : (kind == 'b' ? 2 : 8);
      final parsed = int.tryParse(digits.toString(), radix: radix);
      if (parsed == null) fail(tr('Angka "${src.substring(start, pos)}" tidak valid.', 'The number "${src.substring(start, pos)}" is not valid.'), l, co);
      value = parsed.toDouble();
    } else {
      final digits = StringBuffer();
      while (_isDigit(c) || c == 0x5F) {
        if (c != 0x5F) digits.writeCharCode(c);
        advance();
      }
      if (c == 0x2E && _isDigit(peek())) {
        digits.write('.');
        advance();
        while (_isDigit(c) || c == 0x5F) {
          if (c != 0x5F) digits.writeCharCode(c);
          advance();
        }
      }
      if ((c == 0x65 || c == 0x45) && (_isDigit(peek()) || ((peek() == 0x2D || peek() == 0x2B) && _isDigit(peek(2))))) {
        digits.write('e');
        advance();
        if (c == 0x2D || c == 0x2B) {
          digits.writeCharCode(c);
          advance();
        }
        while (_isDigit(c)) {
          digits.writeCharCode(c);
          advance();
        }
      }
      value = double.parse(digits.toString());
    }
    tokens.add(Token(T.number, src.substring(start, pos), l, co, value));
  }

  void _string() {
    final l = line, co = col;
    final quote = c;
    final triple = peek() == quote && peek(2) == quote;
    advance(triple ? 3 : 1);
    final parts = <StringPart>[];
    final buf = StringBuffer();
    void flush() {
      if (buf.isNotEmpty) parts.add(StringPart(buf.toString()));
      buf.clear();
    }

    while (true) {
      if (c == -1) fail(tr('String belum ditutup.', 'The string is not closed.'), l, co);
      if (!triple && c == 0x0A) fail(tr('String belum ditutup sebelum akhir baris.', 'The string is not closed before the end of the line.'), l, co);
      if (c == quote && (!triple || (peek() == quote && peek(2) == quote))) {
        advance(triple ? 3 : 1);
        break;
      }
      if (c == 0x5C) {
        advance();
        final e = c;
        advance();
        switch (e) {
          case 0x6E:
            buf.write('\n');
          case 0x74:
            buf.write('\t');
          case 0x72:
            buf.write('\r');
          case 0x30:
            buf.write('\x00');
          case 0x7B:
            buf.write('{');
          case 0x7D:
            buf.write('}');
          case 0x75:
            // \u{1F600} or °
            if (c == 0x7B) {
              advance();
              final hex = StringBuffer();
              while (c != 0x7D && c != -1) {
                hex.writeCharCode(c);
                advance();
              }
              advance();
              buf.writeCharCode(int.tryParse(hex.toString(), radix: 16) ?? 0x3F);
            } else {
              final hex = src.substring(pos, (pos + 4).clamp(0, src.length));
              advance(4);
              buf.writeCharCode(int.tryParse(hex, radix: 16) ?? 0x3F);
            }
          default:
            buf.writeCharCode(e);
        }
        continue;
      }
      if (c == 0x7B) {
        // {expression} inside a string.
        flush();
        final el = line, ec = col + 1;
        advance();
        final expr = StringBuffer();
        var nest = 0;
        while (true) {
          if (c == -1 || (!triple && c == 0x0A)) fail(tr('"{" di dalam string belum ditutup dengan "}".', 'A "{" inside the string is not closed with "}".'), el, ec);
          if (c == 0x7B) nest++;
          if (c == 0x7D) {
            if (nest == 0) break;
            nest--;
          }
          expr.writeCharCode(c);
          advance();
        }
        advance();
        if (expr.toString().trim().isEmpty) fail(tr('"{}" di dalam string kosong.', 'The "{}" inside the string is empty.'), el, ec);
        parts.add(StringPart(expr.toString(), isExpr: true, line: el, column: ec));
        continue;
      }
      buf.writeCharCode(c);
      advance();
    }
    flush();
    tokens.add(Token(T.string, src.substring(0, 0), l, co, parts));
  }

  void _word() {
    final l = line, co = col;
    final start = pos;
    while (c != -1 && _isIdentPart(c)) {
      advance();
    }
    final word = src.substring(start, pos);
    final kw = kKeywords[word];
    tokens.add(kw != null ? Token(T.kw, kw, l, co, word) : Token(T.ident, word, l, co));
  }

  void _operator() {
    final l = line, co = col;
    for (final op in _ops) {
      if (src.startsWith(op, pos)) {
        advance(op.length);
        if (op == '(' || op == '[' || op == '{') depth++;
        if (op == ')' || op == ']' || op == '}') depth = depth > 0 ? depth - 1 : 0;
        if (op == ';') {
          // A semicolon separates statements on one line.
          if (depth == 0) tokens.add(Token(T.newline, ';', l, co));
          return;
        }
        tokens.add(Token(T.op, op == '**' ? '^' : op, l, co));
        return;
      }
    }
    fail(tr('Karakter "${String.fromCharCode(c)}" tidak dikenal.', 'The character "${String.fromCharCode(c)}" is not known.'), l, co);
  }

  /// Joins two-word keywords: "selain itu" (else), "atau jika" and "else if" (elif).
  static List<Token> _merge(List<Token> input) {
    final out = <Token>[];
    for (var i = 0; i < input.length; i++) {
      final t = input[i];
      final next = i + 1 < input.length ? input[i + 1] : null;
      if (t.isIdent('selain') && next != null && next.isIdent('itu')) {
        out.add(Token(T.kw, 'else', t.line, t.column, 'selain itu'));
        i++;
        continue;
      }
      if (t.isIdent('selainnya')) {
        out.add(Token(T.kw, 'else', t.line, t.column, t.text));
        continue;
      }
      if (t.isKw('if') && out.isNotEmpty && out.last.line == t.line && (out.last.isKw('else') || (out.last.isKw('or') && _startsLine(out)))) {
        final prev = out.removeLast();
        out.add(Token(T.kw, 'elif', prev.line, prev.column, '${prev.value} ${t.value}'));
        continue;
      }
      out.add(t);
    }
    return out;
  }

  /// Whether the last token is the first on its line (so "atau jika" starts an elif, not an expression).
  static bool _startsLine(List<Token> out) {
    if (out.length < 2) return true;
    final before = out[out.length - 2];
    return before.type == T.newline || before.type == T.indent || before.type == T.dedent;
  }
}

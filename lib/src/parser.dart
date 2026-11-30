import 'ast.dart';
import 'errors.dart';
import 'lexer.dart';
import 'units.dart';

/// Reads a Sakti program into a syntax tree.
Program parse(String source) => _Parser(tokenize(source)).program();

/// Words that start device statements, in both languages, by meaning.
const _states = {'keadaan', 'states', 'state'};
const _when = {'saat', 'when'};
const _every = {'setiap', 'every'};
const _become = {'jadi', 'become'};
const _connect = {'sambung', 'connect'};
const _output = {'keluarkan', 'output'};
const _show = {'tampil', 'show'};
const _image = {'gambar', 'image'};
const _at = {'di', 'at', 'on'};
const _screen = {'layar', 'screen'};
const _follows = {'ikut', 'follows'};
const _clicked = {'diklik', 'klik', 'clicked', 'click'};
const _pressed = {'ditekan', 'tekan', 'pressed', 'press'};
const _released = {'dilepas', 'lepas', 'released', 'release'};
const _start = {'mulai', 'start'};
const _enter = {'masuk', 'enter'};
const _readings = {'arus': 'current', 'current': 'current', 'tegangan': 'voltage', 'voltage': 'voltage', 'frekuensi': 'frequency', 'frequency': 'frequency'};
const _inputs = {'masukan': 'input', 'input': 'input', 'slider': 'control', 'kontrol': 'control', 'control': 'control'};

class _Parser {
  _Parser(this.tokens);

  final List<Token> tokens;
  int pos = 0;

  Token get t => tokens[pos];
  Token peek([int ahead = 1]) => tokens[(pos + ahead).clamp(0, tokens.length - 1)];

  Token next() => tokens[pos++];

  Never fail(String message, [Token? at]) {
    final token = at ?? t;
    throw SaktiError(message, line: token.line, column: token.column, kind: 'Sintaks');
  }

  bool acceptOp(String op) {
    if (t.isOp(op)) {
      pos++;
      return true;
    }
    return false;
  }

  bool acceptKw(String kw) {
    if (t.isKw(kw)) {
      pos++;
      return true;
    }
    return false;
  }

  void expectOp(String op, String what) {
    if (!acceptOp(op)) fail(tr('Di sini seharusnya ada "$op" (${phrase(what)}), bukan ${_describe(t)}.', '"$op" (${phrase(what)}) belongs here, not ${_describe(t)}.'));
  }

  String expectName(String what) {
    if (t.type == T.kw) fail(tr('"${t.value}" adalah kata kunci Sakti, jadi tidak bisa dipakai sebagai nama $what. Pilih nama lain.', '"${t.value}" is a Sakti keyword, so it cannot be the name of a ${phrase(what)}. Choose another name.'));
    if (t.type != T.ident) fail(tr('Di sini seharusnya ada nama $what, bukan ${_describe(t)}.', 'A ${phrase(what)} name belongs here, not ${_describe(t)}.'));
    return next().text;
  }

  static String _describe(Token t) => switch (t.type) {
        T.newline => phrase('akhir baris'),
        T.eof => phrase('akhir program'),
        T.indent => phrase('indentasi baru'),
        T.dedent => phrase('akhir blok'),
        T.string => phrase('teks'),
        T.kw => tr('kata kunci "${t.value}"', 'the keyword "${t.value}"'),
        _ => '"${t.text}"',
      };

  bool get atLineEnd => t.type == T.newline || t.type == T.eof || t.type == T.dedent;

  void endLine() {
    if (t.type == T.newline) {
      pos++;
      return;
    }
    if (t.type == T.eof || t.type == T.dedent) return;
    fail(tr('Satu baris hanya boleh berisi satu perintah; ${_describe(t)} tidak diharapkan di sini.', 'A line holds one statement; ${_describe(t)} is not expected here.'));
  }

  Program program() {
    final statements = <Stmt>[];
    while (t.type == T.newline) {
      pos++;
    }
    while (t.type != T.eof) {
      if (t.type == T.indent) fail(tr('Indentasi tidak diharapkan di sini.', 'Indentation is not expected here.'));
      statements.add(statement());
      while (t.type == T.newline) {
        pos++;
      }
    }
    return Program(statements);
  }

  /// ":" followed by an indented block, or by one statement on the same line.
  List<Stmt> block() {
    expectOp(':', 'awal blok');
    if (t.type != T.newline) {
      final single = simpleStatement();
      endLine();
      return [single];
    }
    pos++;
    while (t.type == T.newline) {
      pos++;
    }
    if (t.type != T.indent) fail(tr('Isi blok harus menjorok ke dalam (indentasi) di baris berikutnya.', 'The body of a block goes on the next lines, indented.'));
    pos++;
    final body = <Stmt>[];
    while (t.type != T.dedent && t.type != T.eof) {
      body.add(statement());
      while (t.type == T.newline) {
        pos++;
      }
    }
    if (t.type == T.dedent) pos++;
    return body;
  }

  Stmt statement() {
    final token = t;
    if (token.type == T.kw) {
      switch (token.text) {
        case 'if':
          return ifStatement();
        case 'while':
          pos++;
          final condition = expression();
          return While(token.line, condition, block());
        case 'for':
          return forStatement();
        case 'repeat':
          pos++;
          final count = expression();
          if (!acceptKw('times')) fail(tr('Setelah jumlah ulangan tulis "kali" (atau "times"), contoh: ulangi 5 kali:', 'After the count write "times" (or "kali"), for example: repeat 5 times:'));
          return Repeat(token.line, count, block());
        case 'function':
          return functionDef();
        case 'class':
          return classDef();
        case 'try':
          return tryStatement();
        case 'match':
          return matchStatement();
      }
    }
    if (token.type == T.ident) {
      final device = deviceBlock();
      if (device != null) return device;
    }
    final s = simpleStatement();
    endLine();
    return s;
  }

  /// Statements that fit on one line (and so can follow "jika x:" directly).
  Stmt simpleStatement() {
    final token = t;
    if (token.type == T.kw) {
      switch (token.text) {
        case 'break':
          pos++;
          return Break(token.line);
        case 'continue':
          pos++;
          return Continue(token.line);
        case 'pass':
          pos++;
          return Pass(token.line);
        case 'return':
          pos++;
          return Return(token.line, atLineEnd ? null : expression());
        case 'throw':
          pos++;
          return Throw(token.line, expression());
        case 'assert':
          pos++;
          final condition = expression();
          final message = acceptOp(',') ? expression() : null;
          return Assert(token.line, condition, message);
        case 'const' || 'var':
          pos++;
          final name = expectName('variabel');
          expectOp('=', 'nilai awal');
          return VarDecl(token.line, name, expression(), constant: token.text == 'const', persistent: token.text == 'var');
        case 'global':
          pos++;
          final names = [expectName('variabel')];
          while (acceptOp(',')) {
            names.add(expectName('variabel'));
          }
          return GlobalDecl(token.line, names);
      }
    }
    if (token.type == T.ident) {
      final device = deviceStatement();
      if (device != null) return device;
    }
    final first = expression();
    final targets = [first];
    while (acceptOp(',')) {
      targets.add(expression());
    }
    const assignOps = {'=', '+=', '-=', '*=', '/=', '//=', '^=', '&=', '|=', '<<=', '>>='};
    if (t.type == T.op && assignOps.contains(t.text)) {
      final op = next().text;
      for (final target in targets) {
        if (target is! Name && target is! Member && target is! Index) fail(tr('Nilai hanya bisa disimpan ke variabel, atribut, atau elemen list.', 'A value can only be stored in a variable, an attribute or a list item.'), token);
      }
      final values = [expression()];
      while (acceptOp(',')) {
        values.add(expression());
      }
      if (op != '=' && (targets.length > 1 || values.length > 1)) fail(tr('"$op" hanya untuk satu variabel.', '"$op" works on one variable only.'), token);
      return Assign(token.line, targets, op, values);
    }
    if (targets.length > 1) fail(tr('Beberapa nilai dipisah koma hanya boleh di sebelah kiri "=".', 'Several values separated by commas are only allowed left of "=".'), token);
    return ExprStmt(token.line, first);
  }

  If ifStatement() {
    final line = t.line;
    pos++;
    final conditions = [expression()];
    final blocks = [block()];
    List<Stmt>? otherwise;
    while (true) {
      if (t.isKw('elif')) {
        pos++;
        conditions.add(expression());
        blocks.add(block());
        continue;
      }
      if (t.isKw('else')) {
        pos++;
        otherwise = block();
      }
      break;
    }
    return If(line, conditions, blocks, otherwise);
  }

  Stmt forStatement() {
    final line = t.line;
    pos++;
    final names = [expectName('variabel perulangan')];
    while (acceptOp(',')) {
      names.add(expectName('variabel perulangan'));
    }
    if (acceptKw('from')) {
      if (names.length > 1) fail(tr('"untuk ... dari ... sampai" hanya memakai satu variabel.', '"for ... from ... to" uses one variable only.'));
      final from = expression();
      if (!acceptKw('to')) fail(tr('Setelah nilai awal tulis "sampai" (atau "to"), contoh: untuk i dari 1 sampai 10:', 'After the starting value write "to" (or "sampai"), for example: for i from 1 to 10:'));
      final to = expression();
      final step = acceptKw('step') ? expression() : null;
      return ForRange(line, names.single, from, to, step, block());
    }
    if (!acceptKw('in')) fail(tr('Tulis "dalam" (atau "in") atau "dari ... sampai", contoh: untuk x dalam daftar:', 'Write "in" (or "dalam") or "from ... to", for example: for x in items:'));
    final iterable = expression();
    return ForEach(line, names, iterable, block());
  }

  FunctionDef functionDef() {
    final line = t.line;
    pos++;
    final name = expectName('fungsi');
    return FunctionDef(line, name, params(), block());
  }

  List<Param> params() {
    expectOp('(', 'daftar parameter');
    final list = <Param>[];
    while (!t.isOp(')')) {
      final name = expectName('parameter');
      final value = acceptOp('=') ? expression() : null;
      if (value == null && list.any((p) => p.defaultValue != null)) fail(tr('Parameter tanpa nilai bawaan harus ditulis sebelum yang punya nilai bawaan.', 'Parameters without a default value come before the ones with one.'));
      list.add(Param(name, value));
      if (!acceptOp(',')) break;
    }
    expectOp(')', 'akhir daftar parameter');
    return list;
  }

  ClassDef classDef() {
    final line = t.line;
    pos++;
    final name = expectName('kelas');
    Expr? parent;
    if (acceptOp('(')) {
      parent = expression();
      expectOp(')', 'akhir nama kelas induk');
    }
    return ClassDef(line, name, parent, block());
  }

  Try tryStatement() {
    final line = t.line;
    pos++;
    final body = block();
    String? errorName;
    List<Stmt>? handler;
    List<Stmt>? finalizer;
    if (acceptKw('catch')) {
      if (t.type == T.ident) errorName = next().text;
      handler = block();
    }
    if (acceptKw('finally')) finalizer = block();
    if (handler == null && finalizer == null) fail(tr('"coba" perlu "tangkap" atau "akhirnya" setelahnya.', '"try" needs a "catch" or "finally" after it.'));
    return Try(line, body, errorName, handler, finalizer);
  }

  Match matchStatement() {
    final line = t.line;
    pos++;
    final subject = expression();
    expectOp(':', 'awal daftar kasus');
    if (t.type != T.newline) fail(tr('Setiap "kasus" ditulis di baris sendiri di bawah "pilih".', 'Each "case" goes on its own line under "match".'));
    pos++;
    while (t.type == T.newline) {
      pos++;
    }
    if (t.type != T.indent) fail(tr('Daftar "kasus" harus menjorok ke dalam.', 'The "case" lines must be indented.'));
    pos++;
    final cases = <List<Expr>>[];
    final bodies = <List<Stmt>>[];
    List<Stmt>? otherwise;
    while (t.type != T.dedent && t.type != T.eof) {
      if (acceptKw('case')) {
        final values = [expression()];
        while (acceptOp(',')) {
          values.add(expression());
        }
        cases.add(values);
        bodies.add(block());
      } else if (acceptKw('default') || acceptKw('else')) {
        otherwise = block();
      } else {
        fail(tr('Di dalam "pilih" hanya boleh ada "kasus" dan "lainnya".', 'Only "case" and "default" can go inside "match".'));
      }
      while (t.type == T.newline) {
        pos++;
      }
    }
    if (t.type == T.dedent) pos++;
    return Match(line, subject, cases, bodies, otherwise);
  }

  // ------------------------------------------------------------------------------------------- device statements

  /// Is the identifier at [pos] used as a plain name (followed by "=", "(", "." or "[")?
  bool get _usedAsName {
    final n = peek();
    return n.type == T.op && const {'=', '(', '.', '[', '+=', '-=', '*=', '/=', ','}.contains(n.text);
  }

  Stmt? deviceBlock() {
    final token = t;
    final word = token.text;
    if (_usedAsName) return null;
    if (_states.contains(word) && peek().isOp(':')) {
      pos += 2;
      final names = [expectName('keadaan')];
      while (acceptOp(',')) {
        names.add(expectName('keadaan'));
      }
      endLine();
      return StatesDecl(token.line, names);
    }
    if (_when.contains(word)) {
      pos++;
      final e = t;
      if (e.type == T.ident && peek().isOp(':')) {
        final event = _clicked.contains(e.text)
            ? 'clicked'
            : _pressed.contains(e.text)
                ? 'pressed'
                : _released.contains(e.text)
                    ? 'released'
                    : _start.contains(e.text)
                        ? 'start'
                        : null;
        if (event != null) {
          pos++;
          return WhenBlock(token.line, event, null, null, block());
        }
      }
      if (e.type == T.ident && _enter.contains(e.text) && peek().type == T.ident && peek(2).isOp(':')) {
        pos++;
        final state = next().text;
        return WhenBlock(token.line, 'enter', state, null, block());
      }
      final condition = expression();
      return WhenBlock(token.line, 'condition', null, condition, block());
    }
    if (_every.contains(word)) {
      pos++;
      final period = expression();
      return EveryBlock(token.line, period, block());
    }
    return null;
  }

  Stmt? deviceStatement() {
    final token = t;
    final word = token.text;
    if (_usedAsName) return null;
    if (_become.contains(word) && !peek().isOp('=')) {
      pos++;
      return Become(token.line, expression());
    }
    if (_connect.contains(word)) {
      pos++;
      final a = terminal();
      if (!acceptKw('to')) fail(tr('Tulis "ke" (atau "to") di antara dua terminal, contoh: sambung 1 ke 2 saat nyala', 'Write "to" (or "ke") between the two terminals, for example: connect 1 to 2 while on'));
      final b = terminal();
      Expr? condition;
      if (t.isKw('while') || (t.type == T.ident && _when.contains(t.text))) {
        pos++;
        condition = expression();
      } else if (t.isKw('if')) {
        pos++;
        condition = expression();
      }
      return Connect(token.line, a, b, condition);
    }
    if (_output.contains(word)) {
      pos++;
      final volts = expression();
      final hertz = acceptOp(',') ? expression() : null;
      if (!(t.type == T.ident && _at.contains(t.text))) fail(tr('Tulis terminal keluarannya dengan "di", contoh: keluarkan 230 V, 50 Hz di L N', 'Name the output terminals after "at", for example: output 230 V, 50 Hz at L N'));
      pos++;
      final terminals = <String>[];
      while (!atLineEnd) {
        terminals.add(terminal());
        acceptOp(',');
      }
      if (terminals.isEmpty) fail(tr('Sebutkan minimal satu terminal keluaran.', 'Name at least one output terminal.'));
      return Output(token.line, volts, hertz, terminals);
    }
    if (_show.contains(word)) {
      pos++;
      final value = expression();
      Expr? screen;
      if (t.type == T.ident && _at.contains(t.text)) {
        pos++;
        if (t.type == T.ident && _screen.contains(t.text)) pos++;
        screen = expression();
      }
      return Show(token.line, value, screen);
    }
    if (_image.contains(word)) {
      pos++;
      if (t.type == T.ident && _follows.contains(t.text)) {
        pos++;
        if (t.type == T.ident && _states.contains(t.text)) pos++;
        return ImageStmt(token.line, null);
      }
      return ImageStmt(token.line, expression());
    }
    return null;
  }

  /// A terminal name: 1, A1, X2, U, "13".
  String terminal() {
    final token = t;
    if (token.type == T.number || token.type == T.ident) {
      pos++;
      return token.text;
    }
    if (token.type == T.string) {
      pos++;
      return (token.value as List<StringPart>).map((p) => p.text).join();
    }
    if (token.type == T.kw) {
      pos++;
      return token.value as String;
    }
    fail(tr('Di sini seharusnya ada nama terminal (misalnya 1, A1, X2), bukan ${_describe(token)}.', 'A terminal name (such as 1, A1, X2) belongs here, not ${_describe(token)}.'));
  }

  // --------------------------------------------------------------------------------------------------- expressions

  Expr expression() {
    if (_lambdaAhead()) return lambda();
    final value = orExpr();
    // a jika kondisi selain itu b
    if (t.isKw('if')) {
      final line = t.line;
      pos++;
      final condition = orExpr();
      if (!acceptKw('else')) fail(tr('Bentuk singkat perlu "selain itu": nilai1 jika kondisi selain itu nilai2', 'The inline form needs "else": value1 if condition else value2'));
      return Ternary(line, condition, value, expression());
    }
    return value;
  }

  bool _lambdaAhead() {
    if (t.type == T.ident && peek().isOp('=>')) return true;
    if (!t.isOp('(')) return false;
    var depth = 0;
    for (var i = pos; i < tokens.length; i++) {
      final k = tokens[i];
      if (k.isOp('(')) depth++;
      if (k.isOp(')')) {
        depth--;
        if (depth == 0) return i + 1 < tokens.length && tokens[i + 1].isOp('=>');
      }
      if (k.type == T.newline || k.type == T.eof) return false;
    }
    return false;
  }

  Lambda lambda() {
    final line = t.line;
    List<Param> list;
    if (t.type == T.ident) {
      list = [Param(next().text, null)];
    } else {
      list = params();
    }
    expectOp('=>', 'fungsi singkat');
    return Lambda(line, list, expression());
  }

  Expr orExpr() {
    var left = andExpr();
    while (t.isKw('or')) {
      final line = next().line;
      left = Logical(line, 'or', left, andExpr());
    }
    return left;
  }

  Expr andExpr() {
    var left = notExpr();
    while (t.isKw('and')) {
      final line = next().line;
      left = Logical(line, 'and', left, notExpr());
    }
    return left;
  }

  Expr notExpr() {
    if (t.isKw('not') && !peek().isKw('in')) {
      final line = next().line;
      return Unary(line, 'not', notExpr());
    }
    return comparison();
  }

  Expr comparison() {
    final first = bitOr();
    final operands = [first];
    final ops = <String>[];
    while (true) {
      String? op;
      if (t.type == T.op && const {'==', '!=', '<', '<=', '>', '>='}.contains(t.text)) {
        op = next().text;
      } else if (t.isKw('in')) {
        pos++;
        op = 'in';
      } else if (t.isKw('not') && peek().isKw('in')) {
        pos += 2;
        op = 'not in';
      }
      if (op == null) break;
      ops.add(op);
      operands.add(bitOr());
    }
    return ops.isEmpty ? first : Compare(first.line, operands, ops);
  }

  Expr bitOr() {
    var left = bitXor();
    while (t.isOp('|')) {
      final line = next().line;
      left = Binary(line, '|', left, bitXor());
    }
    return left;
  }

  Expr bitXor() {
    var left = bitAnd();
    while (t.isKw('xor')) {
      final line = next().line;
      left = Binary(line, 'xor', left, bitAnd());
    }
    return left;
  }

  Expr bitAnd() {
    var left = shift();
    while (t.isOp('&')) {
      final line = next().line;
      left = Binary(line, '&', left, shift());
    }
    return left;
  }

  Expr shift() {
    var left = additive();
    while (t.isOp('<<') || t.isOp('>>')) {
      final op = next();
      left = Binary(op.line, op.text, left, additive());
    }
    return left;
  }

  Expr additive() {
    var left = multiplicative();
    while (t.isOp('+') || t.isOp('-')) {
      final op = next();
      left = Binary(op.line, op.text, left, multiplicative());
    }
    return left;
  }

  Expr multiplicative() {
    var left = unary();
    while (t.isOp('*') || t.isOp('/') || t.isOp('//') || t.isKw('mod')) {
      final op = next();
      left = Binary(op.line, op.type == T.kw ? 'mod' : op.text, left, unary());
    }
    return left;
  }

  Expr unary() {
    if (t.isOp('-') || t.isOp('+') || t.isOp('~')) {
      final op = next();
      return Unary(op.line, op.text, unary());
    }
    return power();
  }

  Expr power() {
    final base = postfix();
    if (t.isOp('^')) {
      final op = next();
      return Binary(op.line, '^', base, unary());
    }
    return base;
  }

  Expr postfix() {
    var e = primary();
    while (true) {
      if (t.isOp('(')) {
        e = call(e);
      } else if (t.isOp('[')) {
        e = index(e);
      } else if (t.isOp('.')) {
        pos++;
        final nameToken = t;
        if (nameToken.type != T.ident && nameToken.type != T.kw) fail(tr('Setelah "." tulis nama atribut atau method.', 'After "." write the name of an attribute or method.'));
        pos++;
        e = Member(nameToken.line, e, nameToken.type == T.kw ? nameToken.value as String : nameToken.text);
      } else {
        return e;
      }
    }
  }

  Call call(Expr callee) {
    final line = t.line;
    pos++;
    final args = <Expr>[];
    final named = <String, Expr>{};
    while (!t.isOp(')')) {
      if (t.type == T.ident && peek().isOp('=')) {
        final name = next().text;
        pos++;
        named[name] = expression();
      } else {
        if (named.isNotEmpty) fail(tr('Argumen tanpa nama harus ditulis sebelum argumen bernama.', 'Unnamed arguments come before named ones.'));
        args.add(expression());
      }
      if (!acceptOp(',')) break;
    }
    expectOp(')', 'akhir argumen');
    return Call(line, callee, args, named);
  }

  Expr index(Expr target) {
    final line = t.line;
    pos++;
    Expr? start, end, step;
    var isSlice = false;
    if (!t.isOp(':')) start = expression();
    if (acceptOp(':')) {
      isSlice = true;
      if (!t.isOp(']') && !t.isOp(':')) end = expression();
      if (acceptOp(':') && !t.isOp(']')) step = expression();
    }
    expectOp(']', 'akhir indeks');
    if (isSlice) return Slice(line, target, start, end, step);
    if (start == null) fail(tr('Indeks kosong.', 'The index is empty.'));
    return Index(line, target, start);
  }

  Expr primary() {
    final token = t;
    switch (token.type) {
      case T.number:
        pos++;
        return NumberLit(token.line, token.value as double, _unitAfterNumber(token));
      case T.string:
        pos++;
        return _stringLiteral(token);
      case T.kw:
        switch (token.text) {
          case 'true':
            pos++;
            return BoolLit(token.line, true);
          case 'false':
            pos++;
            return BoolLit(token.line, false);
          case 'none':
            pos++;
            return NoneLit(token.line);
          case 'this':
            pos++;
            return ThisExpr(token.line);
          case 'super':
            pos++;
            expectOp('.', 'nama method induk');
            return SuperExpr(token.line, expectName('method'));
        }
        fail(tr('Kata kunci "${token.value}" tidak bisa dipakai di sini.', 'The keyword "${token.value}" cannot be used here.'));
      case T.ident:
        final reading = _readings[token.text];
        if (reading != null && _terminalPairAhead()) {
          pos++;
          final a = terminal();
          expectOp('-', 'pemisah dua terminal');
          final b = terminal();
          return Reading(token.line, reading, a, b);
        }
        final input = _inputs[token.text];
        if (input != null && (peek().type == T.ident || peek().type == T.string) && !peek(2).isOp('(')) {
          pos++;
          final nameToken = next();
          final nameExpr = nameToken.type == T.string ? _stringLiteral(nameToken) : StringLit(nameToken.line, [nameToken.text]);
          return DeviceValue(token.line, input, nameExpr);
        }
        pos++;
        return Name(token.line, token.text);
      case T.op:
        if (token.text == '(') {
          pos++;
          final inner = expression();
          expectOp(')', 'penutup kurung');
          return inner;
        }
        if (token.text == '[') {
          pos++;
          final items = <Expr>[];
          while (!t.isOp(']')) {
            items.add(expression());
            if (!acceptOp(',')) break;
          }
          expectOp(']', 'akhir list');
          return ListLit(token.line, items);
        }
        if (token.text == '{') {
          pos++;
          final keys = <Expr>[], values = <Expr>[];
          while (!t.isOp('}')) {
            keys.add(expression());
            expectOp(':', 'pemisah kunci dan nilai');
            values.add(expression());
            if (!acceptOp(',')) break;
          }
          expectOp('}', 'akhir map');
          return MapLit(token.line, keys, values);
        }
      default:
    }
    fail(tr('Ekspresi tidak lengkap: ${_describe(token)} tidak diharapkan di sini.', 'The expression is not complete: ${_describe(token)} is not expected here.'));
  }

  /// arus 1-2: a terminal, "-", a terminal, after a reading word.
  bool _terminalPairAhead() {
    final a = peek(), dash = peek(2), b = peek(3);
    bool isTerminal(Token k) => k.type == T.number || k.type == T.ident || k.type == T.string;
    return isTerminal(a) && dash.isOp('-') && isTerminal(b) && a.line == b.line;
  }

  /// The unit right after a number on the same line: 10 mA, 50 Hz, 10 Hz/s, 80 %.
  String? _unitAfterNumber(Token number) {
    if (t.isOp('%') && t.line == number.line) {
      pos++;
      return '%';
    }
    if (t.type != T.ident || t.line != number.line || !kUnits.containsKey(t.text)) return null;
    // "5 A (" would be a call; a unit is never followed by "(" or "=".
    if (peek().isOp('(') || peek().isOp('=')) return null;
    final unit = StringBuffer(next().text);
    while ((t.isOp('/') || t.isOp('*')) && peek().type == T.ident && kUnits.containsKey(peek().text) && !peek(2).isOp('(')) {
      unit.write(next().text);
      unit.write(next().text);
    }
    return unit.toString();
  }

  StringLit _stringLiteral(Token token) {
    final parts = <Object>[];
    for (final part in token.value as List<StringPart>) {
      if (!part.isExpr) {
        parts.add(part.text);
        continue;
      }
      try {
        final inner = _Parser(tokenize(part.text));
        final e = inner.expression();
        if (inner.t.type != T.newline && inner.t.type != T.eof) inner.fail(tr('Isi "{...}" di dalam string harus satu ekspresi.', 'What is inside "{...}" in a string must be one expression.'));
        parts.add(e);
      } on SaktiError catch (error) {
        throw SaktiError(error.message, line: part.line, column: part.column, kind: 'Sintaks');
      }
    }
    return StringLit(token.line, parts);
  }
}

// The syntax tree of a Sakti program.

abstract class Node {
  Node(this.line);
  final int line;
}

// ------------------------------------------------------------------------------------------------------ expressions

abstract class Expr extends Node {
  Expr(super.line);
}

class NumberLit extends Expr {
  NumberLit(super.line, this.value, this.unit);
  final double value;

  /// The unit written after the number ('mA', 'Hz/s'), or null.
  final String? unit;
}

class StringLit extends Expr {
  StringLit(super.line, this.parts);

  /// Literal text (String) and embedded expressions (Expr), in order.
  final List<Object> parts;
}

class BoolLit extends Expr {
  BoolLit(super.line, this.value);
  final bool value;
}

class NoneLit extends Expr {
  NoneLit(super.line);
}

class Name extends Expr {
  Name(super.line, this.name);
  final String name;
}

class ThisExpr extends Expr {
  ThisExpr(super.line);
}

class SuperExpr extends Expr {
  SuperExpr(super.line, this.member);
  final String member;
}

class ListLit extends Expr {
  ListLit(super.line, this.items);
  final List<Expr> items;
}

class MapLit extends Expr {
  MapLit(super.line, this.keys, this.values);
  final List<Expr> keys;
  final List<Expr> values;
}

class Unary extends Expr {
  Unary(super.line, this.op, this.operand);
  final String op;
  final Expr operand;
}

class Binary extends Expr {
  Binary(super.line, this.op, this.left, this.right);
  final String op;
  final Expr left;
  final Expr right;
}

/// a < b <= c, compared pairwise.
class Compare extends Expr {
  Compare(super.line, this.operands, this.ops);
  final List<Expr> operands;
  final List<String> ops;
}

class Logical extends Expr {
  Logical(super.line, this.op, this.left, this.right);
  final String op; // 'and' | 'or'
  final Expr left;
  final Expr right;
}

/// a jika kondisi selain itu b
class Ternary extends Expr {
  Ternary(super.line, this.condition, this.then, this.otherwise);
  final Expr condition;
  final Expr then;
  final Expr otherwise;
}

class Call extends Expr {
  Call(super.line, this.callee, this.args, this.named);
  final Expr callee;
  final List<Expr> args;
  final Map<String, Expr> named;
}

class Index extends Expr {
  Index(super.line, this.target, this.index);
  final Expr target;
  final Expr index;
}

class Slice extends Expr {
  Slice(super.line, this.target, this.start, this.end, this.step);
  final Expr target;
  final Expr? start;
  final Expr? end;
  final Expr? step;
}

class Member extends Expr {
  Member(super.line, this.target, this.name);
  final Expr target;
  final String name;
}

class Lambda extends Expr {
  Lambda(super.line, this.params, this.body);
  final List<Param> params;
  final Expr body;
}

/// arus 1-2, tegangan A1-A2, frekuensi U-V: a reading between two terminals of the device.
class Reading extends Expr {
  Reading(super.line, this.kind, this.a, this.b);
  final String kind; // 'current' | 'voltage' | 'frequency'
  final String a;
  final String b;
}

/// masukan RUN, slider "kecepatan": a value from the device's terminals or controls.
class DeviceValue extends Expr {
  DeviceValue(super.line, this.kind, this.name);
  final String kind; // 'input' | 'control'
  final Expr name;
}

class Param {
  Param(this.name, this.defaultValue);
  final String name;
  final Expr? defaultValue;
}

// ------------------------------------------------------------------------------------------------------- statements

abstract class Stmt extends Node {
  Stmt(super.line);
}

class ExprStmt extends Stmt {
  ExprStmt(super.line, this.expr);
  final Expr expr;
}

class Assign extends Stmt {
  Assign(super.line, this.targets, this.op, this.values);
  final List<Expr> targets;
  final String op; // '=', '+=', ...
  final List<Expr> values;
}

class VarDecl extends Stmt {
  VarDecl(super.line, this.name, this.value, {required this.constant, required this.persistent});
  final String name;
  final Expr value;
  final bool constant;

  /// Declared with simpan/var: in a device, set once and kept between steps.
  final bool persistent;
}

class GlobalDecl extends Stmt {
  GlobalDecl(super.line, this.names);
  final List<String> names;
}

class If extends Stmt {
  If(super.line, this.conditions, this.blocks, this.otherwise);
  final List<Expr> conditions;
  final List<List<Stmt>> blocks;
  final List<Stmt>? otherwise;
}

class While extends Stmt {
  While(super.line, this.condition, this.body);
  final Expr condition;
  final List<Stmt> body;
}

class ForEach extends Stmt {
  ForEach(super.line, this.names, this.iterable, this.body);
  final List<String> names;
  final Expr iterable;
  final List<Stmt> body;
}

class ForRange extends Stmt {
  ForRange(super.line, this.name, this.from, this.to, this.step, this.body);
  final String name;
  final Expr from;
  final Expr to;
  final Expr? step;
  final List<Stmt> body;
}

class Repeat extends Stmt {
  Repeat(super.line, this.count, this.body);
  final Expr count;
  final List<Stmt> body;
}

class Break extends Stmt {
  Break(super.line);
}

class Continue extends Stmt {
  Continue(super.line);
}

class Pass extends Stmt {
  Pass(super.line);
}

class Return extends Stmt {
  Return(super.line, this.value);
  final Expr? value;
}

class FunctionDef extends Stmt {
  FunctionDef(super.line, this.name, this.params, this.body);
  final String name;
  final List<Param> params;
  final List<Stmt> body;
}

class ClassDef extends Stmt {
  ClassDef(super.line, this.name, this.parent, this.body);
  final String name;
  final Expr? parent;
  final List<Stmt> body;
}

class Try extends Stmt {
  Try(super.line, this.body, this.errorName, this.handler, this.finalizer);
  final List<Stmt> body;
  final String? errorName;
  final List<Stmt>? handler;
  final List<Stmt>? finalizer;
}

class Throw extends Stmt {
  Throw(super.line, this.value);
  final Expr value;
}

class Match extends Stmt {
  Match(super.line, this.subject, this.cases, this.bodies, this.otherwise);
  final Expr subject;
  final List<List<Expr>> cases;
  final List<List<Stmt>> bodies;
  final List<Stmt>? otherwise;
}

class Assert extends Stmt {
  Assert(super.line, this.condition, this.message);
  final Expr condition;
  final Expr? message;
}

// -------------------------------------------------------------------------------------------- device statements

/// keadaan: mati, nyala, trip
class StatesDecl extends Stmt {
  StatesDecl(super.line, this.names);
  final List<String> names;
}

/// `saat diklik:`, `saat masuk trip:`, `saat kondisi:`
class WhenBlock extends Stmt {
  WhenBlock(super.line, this.event, this.argument, this.condition, this.body);

  /// 'clicked', 'pressed', 'released', 'start', 'enter', or 'condition'.
  final String event;

  /// The state for 'enter'.
  final String? argument;
  final Expr? condition;
  final List<Stmt> body;
}

/// setiap 100 ms:
class EveryBlock extends Stmt {
  EveryBlock(super.line, this.period, this.body);
  final Expr period;
  final List<Stmt> body;
}

/// jadi nyala
class Become extends Stmt {
  Become(super.line, this.state);
  final Expr state;
}

/// sambung 1 ke 2 saat nyala
class Connect extends Stmt {
  Connect(super.line, this.a, this.b, this.condition);
  final String a;
  final String b;
  final Expr? condition;
}

/// keluarkan 400 V, 50 Hz di U V W
class Output extends Stmt {
  Output(super.line, this.volts, this.hertz, this.terminals);
  final Expr volts;
  final Expr? hertz;
  final List<String> terminals;
}

/// tampil "teks" di layar 1
class Show extends Stmt {
  Show(super.line, this.value, this.screen);
  final Expr value;
  final Expr? screen;
}

/// gambar ikut keadaan / gambar "nama"
class ImageStmt extends Stmt {
  ImageStmt(super.line, this.value);

  /// Null means "follows the state".
  final Expr? value;
}

class Program {
  Program(this.statements);
  final List<Stmt> statements;
}

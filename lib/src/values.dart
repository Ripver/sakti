import 'dart:collection';

import 'ast.dart';
import 'units.dart';

/// A number with its unit. Values are kept in base units (0.01 A, not 10 mA).
class SNum {
  const SNum(this.v, [this.d = Dim.none]);

  final double v;
  final Dim d;

  bool get isInt => d.isNone && v == v.roundToDouble() && v.abs() < 9007199254740992;

  @override
  bool operator ==(Object other) => other is SNum && other.v == v && other.d == d;

  @override
  int get hashCode => Object.hash(v, d);
}

class SList {
  SList(this.items);
  final List<Object?> items;
}

class SMap {
  SMap([Map<Object?, Object?>? map]) : map = map ?? LinkedHashMap<Object?, Object?>(equals: valueEquals, hashCode: valueHash);
  final Map<Object?, Object?> map;
}

/// A function written in Sakti.
class SFunc {
  SFunc(this.name, this.params, this.body, this.closure, {this.expr, this.owner});

  final String name;
  final List<Param> params;
  final List<Stmt>? body;

  /// The body of a short function: (x) => x * 2.
  final Expr? expr;
  final Env closure;

  /// The class a method belongs to, so "induk" finds the parent's method.
  final SClass? owner;
}

typedef NativeFn = Object? Function(List<Object?> args, Map<String, Object?> named, int line);

/// A function built into Sakti.
class SNative {
  SNative(this.name, this.fn);
  final String name;
  final NativeFn fn;
}

class SClass {
  SClass(this.name, this.parent);
  final String name;
  final SClass? parent;
  final Map<String, SFunc> methods = {};
  final Map<String, Object?> statics = {};

  SFunc? findMethod(String name) => methods[name] ?? parent?.findMethod(name);
  bool isSubclassOf(SClass other) => identical(this, other) || (parent?.isSubclassOf(other) ?? false);
}

class SInstance {
  SInstance(this.cls);
  final SClass cls;
  final Map<String, Object?> fields = {};
}

/// A method together with the object it was taken from.
class SBound {
  SBound(this.self, this.func);
  final SInstance self;
  final SFunc func;
}

/// A scope: its variables, the constants among them, and the scope around it.
class Env {
  Env([this.parent]);
  final Env? parent;
  final Map<String, Object?> vars = {};
  final Set<String> constants = {};
  final Set<String> globals = {};

  Env? find(String name) {
    Env? e = this;
    while (e != null) {
      if (e.vars.containsKey(name)) return e;
      e = e.parent;
    }
    return null;
  }

  Env get root {
    var e = this;
    while (e.parent != null) {
      e = e.parent!;
    }
    return e;
  }
}

/// Equality as Sakti sees it: lists and maps by content, numbers by value and unit.
bool valueEquals(Object? a, Object? b) {
  if (a is SNum && b is SNum) {
    if (a.d.isNone || b.d.isNone || a.d == b.d) return a.v == b.v;
    return false;
  }
  if (a is SList && b is SList) {
    if (a.items.length != b.items.length) return false;
    for (var i = 0; i < a.items.length; i++) {
      if (!valueEquals(a.items[i], b.items[i])) return false;
    }
    return true;
  }
  if (a is SMap && b is SMap) {
    if (a.map.length != b.map.length) return false;
    for (final entry in a.map.entries) {
      if (!b.map.containsKey(entry.key) || !valueEquals(entry.value, b.map[entry.key])) return false;
    }
    return true;
  }
  return a == b;
}

int valueHash(Object? v) {
  if (v is SNum) return v.v.hashCode;
  if (v is SList) return Object.hashAll(v.items.map(valueHash));
  if (v is SMap) return Object.hashAllUnordered(v.map.keys.map(valueHash));
  return v.hashCode;
}

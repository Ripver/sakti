import 'dart:math' as math;

/// The physical dimension of a quantity, as powers of ampere, volt, second, metre, kilogram and kelvin.
///
/// Volt is a base here (rather than derived from kg, m and s) because circuits are written in volts: watt is V·A,
/// ohm is V/A, joule is V·A·s.
class Dim {
  const Dim([this.a = 0, this.v = 0, this.s = 0, this.m = 0, this.kg = 0, this.k = 0]);

  final int a, v, s, m, kg, k;

  static const none = Dim();

  bool get isNone => a == 0 && v == 0 && s == 0 && m == 0 && kg == 0 && k == 0;

  Dim operator *(Dim o) => Dim(a + o.a, v + o.v, s + o.s, m + o.m, kg + o.kg, k + o.k);
  Dim operator /(Dim o) => Dim(a - o.a, v - o.v, s - o.s, m - o.m, kg - o.kg, k - o.k);
  Dim pow(int n) => Dim(a * n, v * n, s * n, m * n, kg * n, k * n);

  /// The square root, or null when a power is odd.
  Dim? sqrt() {
    final all = [a, v, s, m, kg, k];
    if (all.any((p) => p.isOdd)) return null;
    return Dim(a ~/ 2, v ~/ 2, s ~/ 2, m ~/ 2, kg ~/ 2, k ~/ 2);
  }

  @override
  bool operator ==(Object other) => other is Dim && other.a == a && other.v == v && other.s == s && other.m == m && other.kg == kg && other.k == k;

  @override
  int get hashCode => Object.hash(a, v, s, m, kg, k);

  /// A readable name: "A", "W", "Ω", or a product such as "V·s/A".
  String get symbol {
    final named = _named[this];
    if (named != null) return named;
    final up = <String>[], down = <String>[];
    void add(String name, int p) {
      if (p > 0) up.add(p == 1 ? name : '$name^$p');
      if (p < 0) down.add(p == -1 ? name : '$name^${-p}');
    }

    add('A', a);
    add('V', v);
    add('s', s);
    add('m', m);
    add('kg', kg);
    add('K', k);
    final top = up.isEmpty ? '1' : up.join('·');
    return down.isEmpty ? top : '$top/${down.join('·')}';
  }

  @override
  String toString() => symbol;
}

final Map<Dim, String> _named = {
  Dim(1): 'A',
  Dim(0, 1): 'V',
  Dim(1, 1): 'W',
  Dim(-1, 1): 'Ω',
  Dim(1, -1): 'S',
  Dim(0, 0, 1): 's',
  Dim(0, 0, -1): 'Hz',
  Dim(0, 0, 0, 1): 'm',
  Dim(0, 0, 0, 0, 1): 'kg',
  Dim(0, 0, 0, 0, 0, 1): 'K',
  Dim(1, 1, 1): 'J',
  Dim(1, -1, 1): 'F',
  Dim(-1, 1, 1): 'H',
  Dim(1, 0, 1): 'C',
  Dim(0, 0, -2): 'Hz/s',
  Dim(0, 1, -1): 'V/s',
  Dim(1, 0, -1): 'A/s',
};

/// Units that get an SI prefix when shown (0.01 A shows as 10 mA).
const _prefixed = {'A', 'V', 'W', 'Ω', 'S', 's', 'Hz', 'm', 'J', 'F', 'H', 'C'};

class UnitDef {
  const UnitDef(this.factor, this.dim);

  /// How many base units one of this unit is (1 mA = 0.001 A).
  final double factor;
  final Dim dim;
}

/// Every unit Sakti knows, by symbol.
final Map<String, UnitDef> kUnits = _buildUnits();

Map<String, UnitDef> _buildUnits() {
  final units = <String, UnitDef>{};
  const prefixes = {'n': 1e-9, 'u': 1e-6, 'µ': 1e-6, 'm': 1e-3, 'c': 1e-2, 'k': 1e3, 'M': 1e6, 'G': 1e9};
  void base(String symbol, double factor, Dim dim, {bool prefix = true}) {
    units[symbol] = UnitDef(factor, dim);
    if (!prefix) return;
    prefixes.forEach((p, f) {
      if (p == 'c' && symbol != 'm') return;
      units.putIfAbsent('$p$symbol', () => UnitDef(f * factor, dim));
    });
  }

  base('A', 1, const Dim(1));
  base('V', 1, const Dim(0, 1));
  base('W', 1, const Dim(1, 1));
  base('VA', 1, const Dim(1, 1));
  base('Ω', 1, const Dim(-1, 1));
  base('ohm', 1, const Dim(-1, 1));
  base('S', 1, const Dim(1, -1));
  base('s', 1, const Dim(0, 0, 1));
  base('Hz', 1, const Dim(0, 0, -1));
  base('m', 1, const Dim(0, 0, 0, 1));
  base('g', 1e-3, const Dim(0, 0, 0, 0, 1));
  base('J', 1, const Dim(1, 1, 1));
  base('Wh', 3600, const Dim(1, 1, 1));
  base('F', 1, const Dim(1, -1, 1));
  base('H', 1, const Dim(-1, 1, 1));
  base('C', 1, const Dim(1, 0, 1), prefix: false);
  base('K', 1, const Dim(0, 0, 0, 0, 0, 1), prefix: false);
  // Temperature in °C is kept as a difference (a step of 1 °C is a step of 1 K); there is no offset.
  base('°C', 1, const Dim(0, 0, 0, 0, 0, 1), prefix: false);
  base('degC', 1, const Dim(0, 0, 0, 0, 0, 1), prefix: false);
  base('min', 60, const Dim(0, 0, 1), prefix: false);
  base('menit', 60, const Dim(0, 0, 1), prefix: false);
  base('detik', 1, const Dim(0, 0, 1), prefix: false);
  base('h', 3600, const Dim(0, 0, 1), prefix: false);
  base('jam', 3600, const Dim(0, 0, 1), prefix: false);
  base('rpm', 1 / 60, const Dim(0, 0, -1), prefix: false);
  base('%', 0.01, Dim.none, prefix: false);
  units['ms'] = const UnitDef(1e-3, Dim(0, 0, 1));
  return units;
}

/// Writes a number the way a person would: no ".0" on whole numbers, six significant digits otherwise.
String formatNumber(double v) {
  if (v.isNaN) return 'NaN';
  if (v.isInfinite) return v > 0 ? 'tak_hingga' : '-tak_hingga';
  if (v == v.roundToDouble() && v.abs() < 1e15) return v.round().toString();
  var text = v.toStringAsPrecision(6);
  if (text.contains('e')) return text;
  if (text.contains('.')) text = text.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  return text;
}

/// A quantity with its unit, using an SI prefix that keeps the number between 1 and 1000.
String formatQuantity(double v, Dim d) {
  if (d.isNone) return formatNumber(v);
  final symbol = d.symbol;
  if (!_prefixed.contains(symbol) || v == 0) return '${formatNumber(v)} $symbol';
  const steps = [(1e9, 'G'), (1e6, 'M'), (1e3, 'k'), (1.0, ''), (1e-3, 'm'), (1e-6, 'µ'), (1e-9, 'n')];
  final size = v.abs();
  for (final (factor, prefix) in steps) {
    if (size >= factor * 0.9999999) return '${formatNumber(_tidy(v / factor))} $prefix$symbol';
  }
  return '${formatNumber(_tidy(v / 1e-9))} n$symbol';
}

/// Rounds away floating-point noise (0.30000000000000004 becomes 0.3).
double _tidy(double v) {
  if (v == 0) return 0;
  final digits = 12 - (math.log(v.abs()) / math.ln10).floor();
  if (digits < 0 || digits > 20) return v;
  return double.parse(v.toStringAsFixed(digits));
}

/// What a Sakti device program sees of the simulator around it.
///
/// A simulator (BuildWire) implements this: readings come from its circuit, and what the program connects, outputs
/// and shows goes back into it.
abstract class SaktiHost {
  /// Current through the device between terminals [a] and [b], in amperes.
  double current(String a, String b);

  /// Voltage between terminals [a] and [b], in volts (signed for DC, RMS for AC).
  double voltage(String a, String b);

  /// Frequency of the voltage between [a] and [b], in hertz (0 for DC or no voltage).
  double frequency(String a, String b);

  /// Whether a digital input terminal has voltage on it.
  bool input(String name);

  /// The value of a control on the device (a slider, a dial), as the device defines it.
  double control(String name);

  /// Whether terminals [a] and [b] are joined (a closed contact) for this step.
  void connect(String a, String b, bool closed);

  /// A voltage (and frequency, 0 for DC) put out on [terminals].
  void output(List<String> terminals, double volts, double hertz);

  /// Text for one of the device's screens.
  void show(int screen, String text);

  /// The picture the device shows (a state name or an image name).
  void image(String name);

  /// Text written with tulis/print.
  void print(String text);
}

/// A host for running programs outside a simulator: no circuit, prints to a function.
class ConsoleHost implements SaktiHost {
  ConsoleHost([this.out]);

  final void Function(String text)? out;

  final Map<String, double> currents = {};
  final Map<String, double> voltages = {};
  final Map<String, double> frequencies = {};
  final Set<String> inputs = {};
  final Map<String, double> controls = {};

  final Map<String, bool> connections = {};
  final Map<String, (double, double)> outputs = {};
  final Map<int, String> screens = {};
  String? picture;
  final List<String> printed = [];

  static String key(String a, String b) => '$a-$b';

  @override
  double current(String a, String b) => currents[key(a, b)] ?? currents[key(b, a)] ?? 0;

  @override
  double voltage(String a, String b) => voltages[key(a, b)] ?? -(voltages[key(b, a)] ?? 0);

  @override
  double frequency(String a, String b) => frequencies[key(a, b)] ?? frequencies[key(b, a)] ?? 0;

  @override
  bool input(String name) => inputs.contains(name);

  @override
  double control(String name) => controls[name] ?? 0;

  @override
  void connect(String a, String b, bool closed) => connections[key(a, b)] = closed;

  @override
  void output(List<String> terminals, double volts, double hertz) {
    for (final t in terminals) {
      outputs[t] = (volts, hertz);
    }
  }

  @override
  void show(int screen, String text) => screens[screen] = text;

  @override
  void image(String name) => picture = name;

  @override
  void print(String text) {
    printed.add(text);
    out?.call(text);
  }
}

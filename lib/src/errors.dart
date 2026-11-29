/// An error in a Sakti program: where it is and what went wrong, in plain words.
class SaktiError implements Exception {
  SaktiError(this.message, {this.line = 0, this.column = 0, this.kind = 'Error'});

  final String message;
  final int line;
  final int column;

  /// 'Sintaks' for a program that cannot be read, 'Error' for one that fails while running.
  final String kind;

  @override
  String toString() => line > 0 ? '$kind di baris $line: $message' : '$kind: $message';
}

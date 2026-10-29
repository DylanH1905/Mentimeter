import 'package:flutter_test/flutter_test.dart';

int device(int a, int b) {
  if (b == 0) throw Exception("Can not device by zero");

  return a ~/ b;
}

void main() {
  group("Divive function", () {
    test("DIV-1", () {
      expect(device(10, 2), equals(5));
      expect(device(10, 3), equals(3));
    });

    test("DIV-2", () {
      expect(device(10, 0), throwsA(isA<Exception>()));
    });
  });
}

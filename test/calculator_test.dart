import 'package:flutter_test/flutter_test.dart';

double evaluateExpression(String expression) {
  if (expression.trim().isEmpty) return 0;

  try {
    final tokens = expression.trim().split(RegExp(r'\s+'));
    if (tokens.isEmpty) return 0;

    final firstVal = double.tryParse(tokens[0]);
    if (firstVal == null) return 0;

    final numbers = <double>[firstVal];
    final ops = <String>[];

    for (int i = 1; i < tokens.length; i += 2) {
      if (i + 1 >= tokens.length) break;
      final op = tokens[i];
      final val = double.tryParse(tokens[i + 1]);
      if (val == null) break;

      numbers.add(val);
      ops.add(op);
    }

    if (numbers.isEmpty) return 0;

    // Bước 1: Nhân chia trước
    final pass1Numbers = <double>[numbers[0]];
    final pass1Ops = <String>[];

    for (int i = 0; i < ops.length; i++) {
      final op = ops[i];
      final nextNum = numbers[i + 1];

      if (op == '×' || op == 'x' || op == '*') {
        final prev = pass1Numbers.removeLast();
        pass1Numbers.add(prev * nextNum);
      } else if (op == '/' || op == '÷') {
        final prev = pass1Numbers.removeLast();
        if (nextNum != 0) {
          pass1Numbers.add(prev / nextNum);
        } else {
          pass1Numbers.add(0);
        }
      } else {
        pass1Ops.add(op);
        pass1Numbers.add(nextNum);
      }
    }

    // Bước 2: Cộng trừ sau
    double result = pass1Numbers[0];
    for (int i = 0; i < pass1Ops.length; i++) {
      final op = pass1Ops[i];
      final nextNum = pass1Numbers[i + 1];

      if (op == '+') {
        result += nextNum;
      } else if (op == '-') {
        result -= nextNum;
      }
    }

    return result < 0 ? 0 : result;
  } catch (_) {
    return 0;
  }
}

void main() {
  test('User case: 100 - 6 + 6 * 2 should be 106', () {
    expect(evaluateExpression('100 - 6 + 6 × 2'), 106.0);
    expect(evaluateExpression('100 - 6 + 6 * 2'), 106.0);
  });

  test('Chained multiplications and divisions', () {
    expect(evaluateExpression('10 + 2 × 3 × 4 - 8 / 2'), 10 + 24 - 4); // 30.0
  });

  test('Simple addition', () {
    expect(evaluateExpression('50000 + 20000'), 70000.0);
  });

  test('Division and multiplication precedence', () {
    expect(evaluateExpression('20 / 4 × 2'), 10.0);
  });

  test('Dangling operator', () {
    expect(evaluateExpression('100 - 6 + 6 ×'), 100.0);
  });
}


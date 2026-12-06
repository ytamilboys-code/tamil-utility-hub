import 'package:flutter_test/flutter_test.dart';
import 'package:tamil_utility_hub/screens/utilities_screen.dart';

void main() {
  test('EMI calculator computes monthly payment accurately', () {
    final res = CalculatorLogic.calculateEmi(
      principal: 100000,
      annualRate: 12,
      months: 12,
    );
    expect(res['emi']!.round(), 8885);
    expect(res['totalPayment']! > 100000, isTrue);
  });

  test('GST calculator computes exclusive and inclusive GST', () {
    final exc = CalculatorLogic.calculateGst(
      amount: 1000,
      gstRate: 18,
      isInclusive: false,
    );
    expect(exc['gst']!.round(), 180);
    expect(exc['total']!.round(), 1180);

    final inc = CalculatorLogic.calculateGst(
      amount: 1180,
      gstRate: 18,
      isInclusive: true,
    );
    expect(inc['base']!.round(), 1000);
    expect(inc['gst']!.round(), 180);
  });
}

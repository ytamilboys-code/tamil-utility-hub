import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CalculatorLogic {
  static Map<String, double> calculateEmi({
    required double principal,
    required double annualRate,
    required int months,
  }) {
    if (principal <= 0 || months <= 0) {
      return {'emi': 0, 'totalInterest': 0, 'totalPayment': 0};
    }
    if (annualRate <= 0) {
      final emi = principal / months;
      return {
        'emi': emi,
        'totalInterest': 0,
        'totalPayment': principal,
      };
    }
    final monthlyRate = annualRate / 12 / 100;
    final factor = pow(1 + monthlyRate, months).toDouble();
    final emi = principal * monthlyRate * factor / (factor - 1);
    final totalPayment = emi * months;
    final totalInterest = totalPayment - principal;
    return {
      'emi': emi,
      'totalInterest': totalInterest,
      'totalPayment': totalPayment,
    };
  }

  static Map<String, double> calculateGst({
    required double amount,
    required double gstRate,
    required bool isInclusive,
  }) {
    if (amount <= 0) {
      return {'base': 0, 'gst': 0, 'total': 0};
    }
    if (isInclusive) {
      final base = amount / (1 + gstRate / 100);
      final gst = amount - base;
      return {'base': base, 'gst': gst, 'total': amount};
    } else {
      final gst = amount * gstRate / 100;
      final total = amount + gst;
      return {'base': amount, 'gst': gst, 'total': total};
    }
  }
}

class UtilitiesScreen extends StatefulWidget {
  const UtilitiesScreen({super.key});

  @override
  State<UtilitiesScreen> createState() => _UtilitiesScreenState();
}

class _UtilitiesScreenState extends State<UtilitiesScreen> {
  int _selectedTool = 0;

  static const _tools = [
    ('EMI கடன்', Icons.account_balance_rounded),
    ('GST வரி', Icons.receipt_long_rounded),
    ('அலகு மாற்றி', Icons.swap_horiz_rounded),
    ('வயது / தேதி', Icons.cake_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(_tools.length, (i) {
              final selected = _selectedTool == i;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  avatar: Icon(
                    _tools[i].$2,
                    size: 18,
                    color: selected
                        ? Colors.white
                        : Theme.of(context).colorScheme.primary,
                  ),
                  label: Text(_tools[i].$1),
                  selected: selected,
                  selectedColor: Theme.of(context).colorScheme.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _selectedTool = i),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 16),
        if (_selectedTool == 0) const _EmiCalculatorCard(),
        if (_selectedTool == 1) const _GstCalculatorCard(),
        if (_selectedTool == 2) const _UnitConverterCard(),
        if (_selectedTool == 3) const _AgeCalculatorCard(),
      ],
    );
  }
}

class _EmiCalculatorCard extends StatefulWidget {
  const _EmiCalculatorCard();

  @override
  State<_EmiCalculatorCard> createState() => _EmiCalculatorCardState();
}

class _EmiCalculatorCardState extends State<_EmiCalculatorCard> {
  final _principalCtrl = TextEditingController(text: '500000');
  final _rateCtrl = TextEditingController(text: '9.5');
  final _monthsCtrl = TextEditingController(text: '60');
  final _fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  @override
  void dispose() {
    _principalCtrl.dispose();
    _rateCtrl.dispose();
    _monthsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = double.tryParse(_principalCtrl.text.trim()) ?? 0;
    final r = double.tryParse(_rateCtrl.text.trim()) ?? 0;
    final m = int.tryParse(_monthsCtrl.text.trim()) ?? 0;
    final res = CalculatorLogic.calculateEmi(
      principal: p,
      annualRate: r,
      months: m,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'EMI / கடன் தவணை கணக்கீடு',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _principalCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'கடன் தொகை (Loan Amount ₹)',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _rateCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'வட்டி % (Annual)',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _monthsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'மாதங்கள் (Months)',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _ResultBox(
              rows: [
                ('மாதாந்திர EMI', _fmt.format(res['emi'] ?? 0), true),
                ('மொத்த வட்டி (Interest)', _fmt.format(res['totalInterest'] ?? 0), false),
                ('மொத்தத் தொகை (Total)', _fmt.format(res['totalPayment'] ?? 0), false),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GstCalculatorCard extends StatefulWidget {
  const _GstCalculatorCard();

  @override
  State<_GstCalculatorCard> createState() => _GstCalculatorCardState();
}

class _GstCalculatorCardState extends State<_GstCalculatorCard> {
  final _amountCtrl = TextEditingController(text: '1000');
  double _gstRate = 18;
  bool _isInclusive = false;
  final _fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    final res = CalculatorLogic.calculateGst(
      amount: amount,
      gstRate: _gstRate,
      isInclusive: _isInclusive,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'GST வரி கணக்கீடு',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _amountCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'தொகை (Amount ₹)',
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [5.0, 12.0, 18.0, 28.0].map((rate) {
                return ChoiceChip(
                  label: Text('${rate.toInt()}%'),
                  selected: _gstRate == rate,
                  onSelected: (_) => setState(() => _gstRate = rate),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('GST உள்ளடக்கிய தொகை (Inclusive)'),
              value: _isInclusive,
              onChanged: (v) => setState(() => _isInclusive = v),
            ),
            const SizedBox(height: 8),
            _ResultBox(
              rows: [
                ('அடிப்படை தொகை (Base)', _fmt.format(res['base'] ?? 0), false),
                ('GST வரி (${_gstRate.toInt()}%)', _fmt.format(res['gst'] ?? 0), false),
                ('மொத்தத் தொகை (Total)', _fmt.format(res['total'] ?? 0), true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitConverterCard extends StatefulWidget {
  const _UnitConverterCard();

  @override
  State<_UnitConverterCard> createState() => _UnitConverterCardState();
}

class _UnitConverterCardState extends State<_UnitConverterCard> {
  final _valCtrl = TextEditingController(text: '1');
  String _category = 'Area (நில அளவு)';
  int _unitIdx = 0;

  static const Map<String, List<(String, String, double)>> _conversions = {
    'Area (நில அளவு)': [
      ('Cent → Sq.Ft', 'சதுர அடி', 435.6),
      ('Acre → Cent', 'சென்ட்', 100.0),
      ('Ground → Sq.Ft', 'சதுர அடி', 2400.0),
      ('Sq.Ft → Sq.Meter', 'சதுர மீட்டர்', 0.092903),
    ],
    'Length (நீளம்)': [
      ('Kilometer → Mile', 'மைல்', 0.621371),
      ('Meter → Feet', 'அடி', 3.28084),
      ('Inch → Centimeter', 'செ.மீ', 2.54),
    ],
    'Weight (எடை)': [
      ('Kilogram → Pound', 'பவுண்ட்', 2.20462),
      ('Sovereign (பவுன்) → Gram', 'கிராம்', 8.0),
    ],
  };

  @override
  void dispose() {
    _valCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _conversions[_category]!;
    final safeIdx = _unitIdx < items.length ? _unitIdx : 0;
    final current = items[safeIdx];
    final input = double.tryParse(_valCtrl.text.trim()) ?? 0;
    final output = input * current.$3;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'அலகு மாற்றி (Unit Converter)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'வகை (Category)'),
              items: _conversions.keys
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  setState(() {
                    _category = v;
                    _unitIdx = 0;
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: safeIdx,
              decoration: const InputDecoration(labelText: 'மாற்றம் (Conversion)'),
              items: List.generate(
                items.length,
                (i) => DropdownMenuItem(value: i, child: Text(items[i].$1)),
              ),
              onChanged: (v) {
                if (v != null) setState(() => _unitIdx = v);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _valCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'மதிப்பு (Value)'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            _ResultBox(
              rows: [
                ('முடிவு (${current.$2})', output.toStringAsFixed(3), true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AgeCalculatorCard extends StatefulWidget {
  const _AgeCalculatorCard();

  @override
  State<_AgeCalculatorCard> createState() => _AgeCalculatorCardState();
}

class _AgeCalculatorCardState extends State<_AgeCalculatorCard> {
  DateTime _birthDate = DateTime(1998, 5, 15);

  (int years, int months, int days, int totalDays) _computeAge(DateTime dob) {
    final now = DateTime.now();
    int years = now.year - dob.year;
    int months = now.month - dob.month;
    int days = now.day - dob.day;

    if (days < 0) {
      months -= 1;
      final prevMonthDays = DateTime(now.year, now.month, 0).day;
      days += prevMonthDays;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }
    final totalDays = now.difference(dob).inDays;
    return (years < 0 ? 0 : years, months, days, totalDays < 0 ? 0 : totalDays);
  }

  @override
  Widget build(BuildContext context) {
    final age = _computeAge(_birthDate);
    final formatted = DateFormat('dd MMM yyyy').format(_birthDate);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'வயது கணக்கீடு (Age Calculator)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today_rounded),
              label: Text('பிறந்த தேதி: $formatted'),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _birthDate,
                  firstDate: DateTime(1920),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() => _birthDate = picked);
                }
              },
            ),
            const SizedBox(height: 16),
            _ResultBox(
              rows: [
                ('வயது', '${age.$1} ஆண்டுகள் ${age.$2} மாதங்கள் ${age.$3} நாட்கள்', true),
                ('மொத்த நாட்கள் (Total Days)', '${age.$4} நாட்கள்', false),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultBox extends StatelessWidget {
  final List<(String label, String value, bool highlight)> rows;

  const _ResultBox({required this.rows});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: rows.map((row) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    row.$1,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  row.$2,
                  style: TextStyle(
                    fontSize: row.$3 ? 17 : 15,
                    fontWeight: row.$3 ? FontWeight.bold : FontWeight.w600,
                    color: row.$3 ? primary : Colors.black87,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

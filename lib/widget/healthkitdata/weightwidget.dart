import 'package:flutter/material.dart';

class WeightInputWidget extends StatefulWidget {
  final double initialWeightKg;
  final Function(double) onWeightChanged; // Callback to pass weight to parent

  const WeightInputWidget({
    Key? key,
    required this.initialWeightKg,
    required this.onWeightChanged,
  }) : super(key: key);

  @override
  _WeightInputWidgetState createState() => _WeightInputWidgetState();
}

class _WeightInputWidgetState extends State<WeightInputWidget> {
  late double weightKg;

  @override
  void initState() {
    super.initState();
    weightKg = widget.initialWeightKg; // Set initial weight from parent widget
  }

  void _incrementWeight() {
    setState(() {
      weightKg += 0.5;
    });
    widget.onWeightChanged(weightKg); // Notify parent of weight change
  }

  void _decrementWeight() {
    setState(() {
      if (weightKg > 30.0) {
        weightKg -= 0.5;
      }
    });
    widget.onWeightChanged(weightKg); // Notify parent of weight change
  }

  /// Convert kg to pounds
  double _convertKgToPounds(double kg) {
    return kg * 2.20462; // 1 kg = 2.20462 lbs
  }

  @override
  Widget build(BuildContext context) {
    double weightLbs = _convertKgToPounds(weightKg);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _decrementWeight,
          icon: const Icon(Icons.remove),
        ),
        Container(
          width: 80,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${weightLbs.toStringAsFixed(2)} lbs', // Display only lbs
            style: TextStyle(fontSize: 12),
          ),
        ),
        IconButton(
          onPressed: _incrementWeight,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

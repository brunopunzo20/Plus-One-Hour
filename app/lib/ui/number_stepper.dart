import 'package:flutter/material.dart';

/// Selettore numerico con pulsanti − e +, usato per ore e minuti fittizi.
class NumberStepper extends StatelessWidget {
  const NumberStepper({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    required this.step,
    required this.color,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int max;
  final int step;
  final Color color;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.remove, color: color),
            onPressed: value - step >= 0 ? () => onChanged(value - step) : null,
          ),
          Expanded(
            child: Text(
              '${value.toString().padLeft(2, '0')} $label',
              textAlign: TextAlign.center,
              style: TextStyle(color: color, fontSize: 16),
            ),
          ),
          IconButton(
            icon: Icon(Icons.add, color: color),
            onPressed: value + step <= max ? () => onChanged(value + step) : null,
          ),
        ],
      ),
    );
  }
}

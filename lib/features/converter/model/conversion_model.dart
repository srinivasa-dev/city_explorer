import 'package:equatable/equatable.dart';

/// Represents a unit conversion category and its result.
enum ConversionCategory { temperature, length, weight }

class ConversionResult extends Equatable {
  final ConversionCategory category;
  final String fromUnit;
  final String toUnit;
  final double inputValue;
  final double outputValue;

  const ConversionResult({
    required this.category,
    required this.fromUnit,
    required this.toUnit,
    required this.inputValue,
    required this.outputValue,
  });

  @override
  List<Object> get props =>
      [category, fromUnit, toUnit, inputValue, outputValue];
}

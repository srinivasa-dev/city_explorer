import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/utils/app_utils.dart';
import '../model/conversion_model.dart';

// ── State ──
class ConverterState extends Equatable {
  final ConversionCategory category;
  final String inputValue;
  final ConversionResult? result;
  final bool isReversed; // false: unit1→unit2, true: unit2→unit1

  const ConverterState({
    this.category = ConversionCategory.temperature,
    this.inputValue = '',
    this.result,
    this.isReversed = false,
  });

  ConverterState copyWith({
    ConversionCategory? category,
    String? inputValue,
    ConversionResult? result,
    bool? isReversed,
  }) {
    return ConverterState(
      category: category ?? this.category,
      inputValue: inputValue ?? this.inputValue,
      result: result ?? this.result,
      isReversed: isReversed ?? this.isReversed,
    );
  }

  @override
  List<Object?> get props => [category, inputValue, result, isReversed];
}

// ── Cubit ──
class ConverterCubit extends Cubit<ConverterState> {
  ConverterCubit() : super(const ConverterState());

  void changeCategory(ConversionCategory category) {
    emit(ConverterState(category: category));
  }

  void toggleDirection() {
    emit(state.copyWith(isReversed: !state.isReversed));
    if (state.inputValue.isNotEmpty) {
      convert(state.inputValue);
    }
  }

  void convert(String input) {
    final value = double.tryParse(input);
    if (value == null) {
      emit(state.copyWith(inputValue: input, result: null));
      return;
    }

    late double outputValue;
    late String fromUnit;
    late String toUnit;

    switch (state.category) {
      case ConversionCategory.temperature:
        if (!state.isReversed) {
          outputValue = AppUtils.celsiusToFahrenheit(value);
          fromUnit = '°C';
          toUnit = '°F';
        } else {
          outputValue = AppUtils.fahrenheitToCelsius(value);
          fromUnit = '°F';
          toUnit = '°C';
        }
        break;
      case ConversionCategory.length:
        if (!state.isReversed) {
          outputValue = AppUtils.kmToMiles(value);
          fromUnit = 'km';
          toUnit = 'mi';
        } else {
          outputValue = AppUtils.milesToKm(value);
          fromUnit = 'mi';
          toUnit = 'km';
        }
        break;
      case ConversionCategory.weight:
        if (!state.isReversed) {
          outputValue = AppUtils.kgToLbs(value);
          fromUnit = 'kg';
          toUnit = 'lbs';
        } else {
          outputValue = AppUtils.lbsToKg(value);
          fromUnit = 'lbs';
          toUnit = 'kg';
        }
        break;
    }

    final result = ConversionResult(
      category: state.category,
      fromUnit: fromUnit,
      toUnit: toUnit,
      inputValue: value,
      outputValue: outputValue,
    );

    emit(state.copyWith(inputValue: input, result: result));
  }
}

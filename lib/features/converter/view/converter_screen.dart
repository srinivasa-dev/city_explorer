import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../bloc/converter_cubit.dart';
import '../model/conversion_model.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final _inputController = TextEditingController();

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocProvider(
      create: (_) => ConverterCubit(),
      child: Builder(builder: (context) {
        return Scaffold(
          appBar: AppBar(title: const Text(AppStrings.converterTitle)),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: BlocBuilder<ConverterCubit, ConverterState>(
              builder: (context, state) {
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  // Category selector
                  Row(children: ConversionCategory.values.map((cat) {
                    final isSelected = state.category == cat;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text(_categoryLabel(cat), textAlign: TextAlign.center),
                          selected: isSelected,
                          onSelected: (_) {
                            context.read<ConverterCubit>().changeCategory(cat);
                            _inputController.clear();
                          },
                          selectedColor: theme.colorScheme.primary.withValues(alpha: 0.2),
                        ),
                      ),
                    );
                  }).toList()),
                  const SizedBox(height: 32),

                  // Conversion card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: isDark ? AppColors.cardGradientDark : AppColors.cardGradientLight, begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(children: [
                      // From unit
                      Text(_fromLabel(state), style: theme.textTheme.bodySmall),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _inputController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.displaySmall,
                        decoration: InputDecoration(hintText: '0', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                        onChanged: (value) {
                          context.read<ConverterCubit>().convert(value);
                        },
                      ),
                      const SizedBox(height: 16),
                      // Swap button
                      IconButton.filled(
                        onPressed: () => context.read<ConverterCubit>().toggleDirection(),
                        icon: const Icon(Icons.swap_vert, size: 28),
                        style: IconButton.styleFrom(backgroundColor: theme.colorScheme.primary),
                      ),
                      const SizedBox(height: 16),
                      // To unit
                      Text(_toLabel(state), style: theme.textTheme.bodySmall),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                        decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.3))),
                        child: Text(
                          state.result != null ? state.result!.outputValue.toStringAsFixed(4) : '0',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.displaySmall?.copyWith(color: theme.colorScheme.primary),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 24),

                  // Quick reference
                  if (state.result != null) Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Conversion', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text('${state.result!.inputValue} ${state.result!.fromUnit} = ${state.result!.outputValue.toStringAsFixed(4)} ${state.result!.toUnit}', style: theme.textTheme.bodyLarge),
                      ]),
                    ),
                  ),
                ]);
              },
            ),
          ),
        );
      }),
    );
  }

  String _categoryLabel(ConversionCategory cat) {
    switch (cat) {
      case ConversionCategory.temperature: return AppStrings.converterTemperature;
      case ConversionCategory.length: return AppStrings.converterLength;
      case ConversionCategory.weight: return AppStrings.converterWeight;
    }
  }

  String _fromLabel(ConverterState state) {
    switch (state.category) {
      case ConversionCategory.temperature: return state.isReversed ? 'Fahrenheit (°F)' : 'Celsius (°C)';
      case ConversionCategory.length: return state.isReversed ? 'Miles (mi)' : 'Kilometers (km)';
      case ConversionCategory.weight: return state.isReversed ? 'Pounds (lbs)' : 'Kilograms (kg)';
    }
  }

  String _toLabel(ConverterState state) {
    switch (state.category) {
      case ConversionCategory.temperature: return state.isReversed ? 'Celsius (°C)' : 'Fahrenheit (°F)';
      case ConversionCategory.length: return state.isReversed ? 'Kilometers (km)' : 'Miles (mi)';
      case ConversionCategory.weight: return state.isReversed ? 'Kilograms (kg)' : 'Pounds (lbs)';
    }
  }
}

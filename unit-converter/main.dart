import 'package:flutter/material.dart';
import 'package:flutter/material.dart' show Icons;

// ---------------------------------------------------------------------------
// 1. Unit Data & Pure Conversion Functions
// ---------------------------------------------------------------------------

const Map<String, double> lengthUnits = {
  'm': 1.0,
  'km': 1000.0,
  'cm': 0.01,
  'mile': 1609.344,
};

const Map<String, double> weightUnits = {
  'kg': 1.0,
  'g': 0.001,
  'lb': 0.45359237,
  'oz': 0.028349523125,
};

const List<String> temperatureUnits = ['°C', '°F', 'K'];

/// Converts [value] between units using a base-unit factor map.
double convertByFactor(
  double value,
  String from,
  String to,
  Map<String, double> units,
) {
  final base = value * units[from]!;
  return base / units[to]!;
}

/// Converts [value] between Celsius (°C), Fahrenheit (°F), and Kelvin (K).
double convertTemperature(double value, String from, String to) {
  if (from == to) return value;

  final double celsius;
  switch (from) {
    case '°C':
      celsius = value;
      break;
    case '°F':
      celsius = (value - 32) * 5 / 9;
      break;
    case 'K':
      celsius = value - 273.15;
      break;
    default:
      throw ArgumentError('Unsupported temperature unit: $from');
  }

  switch (to) {
    case '°C':
      return celsius;
    case '°F':
      return celsius * 9 / 5 + 32;
    case 'K':
      return celsius + 273.15;
    default:
      throw ArgumentError('Unsupported temperature unit: $to');
  }
}

// ---------------------------------------------------------------------------
// 2. Data Model Driving the Shared Converter Screen
// ---------------------------------------------------------------------------

class ConverterConfig {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> units;
  final double Function(double value, String from, String to) convert;

  const ConverterConfig({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.units,
    required this.convert,
  });
}

final List<ConverterConfig> converters = [
  ConverterConfig(
    title: 'Length',
    subtitle: 'Meters, kilometers, centimeters, miles',
    icon: Icons.straighten,
    units: lengthUnits.keys.toList(),
    convert: (value, from, to) => convertByFactor(value, from, to, lengthUnits),
  ),
  ConverterConfig(
    title: 'Weight',
    subtitle: 'Kilograms, grams, pounds, ounces',
    icon: Icons.scale,
    units: weightUnits.keys.toList(),
    convert: (value, from, to) => convertByFactor(value, from, to, weightUnits),
  ),
  ConverterConfig(
    title: 'Temperature',
    subtitle: 'Celsius, Fahrenheit, Kelvin',
    icon: Icons.thermostat,
    units: temperatureUnits,
    convert: convertTemperature,
  ),
];

// ---------------------------------------------------------------------------
// 3. Assertions & App Entry Point
// ---------------------------------------------------------------------------

void runConversionTests() {
  assert((convertByFactor(1, 'km', 'm', lengthUnits) - 1000).abs() < 0.0001);
  assert(
    (convertByFactor(1, 'mile', 'm', lengthUnits) - 1609.344).abs() < 0.0001,
  );
  assert((convertByFactor(1, 'kg', 'g', weightUnits) - 1000).abs() < 0.0001);
  assert(
    (convertByFactor(1, 'lb', 'kg', weightUnits) - 0.45359237).abs() < 0.0001,
  );
  assert((convertTemperature(100, '°C', '°F') - 212).abs() < 0.0001);
  assert((convertTemperature(32, '°F', '°C') - 0).abs() < 0.0001);
  assert((convertTemperature(0, '°C', 'K') - 273.15).abs() < 0.0001);
}

void main() {
  runConversionTests();
  debugPrint('All conversion assertions passed!');
  runApp(const UnitConverterApp());
}

class UnitConverterApp extends StatelessWidget {
  const UnitConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Unit Converter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

// ---------------------------------------------------------------------------
// 4. Home Screen (Navigation Menu)
// ---------------------------------------------------------------------------

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Unit Converters'),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: converters.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = converters[index];
          return Card(
            elevation: 1,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: CircleAvatar(
                child: Icon(item.icon),
              ),
              title: Text(
                item.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Text(item.subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ConverterPage(config: item),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 5. Shared Reusable Converter Screen
// ---------------------------------------------------------------------------

class ConverterPage extends StatefulWidget {
  final ConverterConfig config;

  const ConverterPage({super.key, required this.config});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final TextEditingController _controller = TextEditingController();
  late String _fromUnit;
  late String _toUnit;

  @override
  void initState() {
    super.initState();
    _fromUnit = widget.config.units.first;
    _toUnit = widget.config.units.length > 1
        ? widget.config.units[1]
        : widget.config.units.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _swapUnits() {
    setState(() {
      final temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    final rawText = _controller.text.trim();
    final parsedValue = double.tryParse(rawText);
    final hasInput = rawText.isNotEmpty;
    final isInvalid = hasInput && parsedValue == null;

    double? result;
    if (parsedValue != null) {
      result = widget.config.convert(parsedValue, _fromUnit, _toUnit);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.config.title} Converter'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: InputDecoration(
                labelText: 'Enter value',
                hintText: 'e.g. 12.5',
                border: const OutlineInputBorder(),
                prefixIcon: Icon(widget.config.icon),
                errorText: isInvalid ? 'Please enter a valid number' : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _UnitDropdown(
                    label: 'From',
                    value: _fromUnit,
                    units: widget.config.units,
                    onChanged: (val) {
                      if (val != null) setState(() => _fromUnit = val);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: IconButton.filledTonal(
                    onPressed: _swapUnits,
                    icon: const Icon(Icons.swap_horiz),
                    tooltip: 'Swap units',
                  ),
                ),
                Expanded(
                  child: _UnitDropdown(
                    label: 'To',
                    value: _toUnit,
                    units: widget.config.units,
                    onChanged: (val) {
                      if (val != null) setState(() => _toUnit = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Card(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      'Result',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isInvalid
                          ? 'Invalid input'
                          : result == null
                              ? 'Enter a number above'
                              : '${result.toStringAsFixed(4)} $_toUnit',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isInvalid
                                ? Theme.of(context).colorScheme.error
                                : null,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitDropdown extends StatelessWidget {
  final String label;
  final String value;
  final List<String> units;
  final ValueChanged<String?> onChanged;

  const _UnitDropdown({
    required this.label,
    required this.value,
    required this.units,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: units
              .map((u) => DropdownMenuItem(value: u, child: Text(u)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1C1C1E),
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0';
  String _expression = '';
  double _firstOperand = 0;
  String _operator = '';
  bool _waitingForSecondOperand = false;
  bool _justCalculated = false;

  void _onDigit(String digit) {
    setState(() {
      if (_justCalculated) {
        _display = digit;
        _expression = '';
        _justCalculated = false;
      } else if (_waitingForSecondOperand) {
        _display = digit;
        _waitingForSecondOperand = false;
      } else {
        _display = _display == '0' ? digit : _display + digit;
      }
    });
  }

  void _onDecimal() {
    setState(() {
      if (_justCalculated) {
        _display = '0.';
        _expression = '';
        _justCalculated = false;
        return;
      }
      if (_waitingForSecondOperand) {
        _display = '0.';
        _waitingForSecondOperand = false;
        return;
      }
      if (!_display.contains('.')) {
        _display += '.';
      }
    });
  }

  void _onOperator(String op) {
    setState(() {
      final value = double.tryParse(_display) ?? 0;
      if (_operator.isNotEmpty && !_waitingForSecondOperand && !_justCalculated) {
        final result = _calculate(_firstOperand, value, _operator);
        _display = _formatResult(result);
        _firstOperand = result;
      } else {
        _firstOperand = value;
      }
      _operator = op;
      _expression = '${_formatResult(_firstOperand)} $op';
      _waitingForSecondOperand = true;
      _justCalculated = false;
    });
  }

  void _onEquals() {
    if (_operator.isEmpty) return;
    setState(() {
      final secondOperand = double.tryParse(_display) ?? 0;
      _expression = '${_formatResult(_firstOperand)} $_operator ${_formatResult(secondOperand)} =';
      final result = _calculate(_firstOperand, secondOperand, _operator);
      _display = _formatResult(result);
      _operator = '';
      _waitingForSecondOperand = false;
      _justCalculated = true;
    });
  }

  double _calculate(double a, double b, String op) {
    switch (op) {
      case '+': return a + b;
      case '-': return a - b;
      case '×': return a * b;
      case '÷': return b != 0 ? a / b : double.nan;
      default: return b;
    }
  }

  String _formatResult(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value
        .toStringAsFixed(10)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  void _onClear() {
    setState(() {
      _display = '0';
      _expression = '';
      _firstOperand = 0;
      _operator = '';
      _waitingForSecondOperand = false;
      _justCalculated = false;
    });
  }

  void _onToggleSign() {
    setState(() {
      final value = double.tryParse(_display) ?? 0;
      _display = _formatResult(-value);
    });
  }

  void _onPercent() {
    setState(() {
      final value = double.tryParse(_display) ?? 0;
      _display = _formatResult(value / 100);
    });
  }

  void _onBackspace() {
    setState(() {
      if (_justCalculated) {
        _onClear();
        return;
      }
      if (_display.length > 1) {
        _display = _display.substring(0, _display.length - 1);
      } else {
        _display = '0';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Display
            Expanded(
              flex: 3,
              child: Container(
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (_expression.isNotEmpty)
                      Text(
                        _expression,
                        style: const TextStyle(
                          color: Color(0xFF8E8E93),
                          fontSize: 22,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        _display,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 72,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Buttons
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    _buildRow([
                      _CalcButton(label: 'AC', onTap: _onClear, type: ButtonType.function),
                      _CalcButton(label: '+/-', onTap: _onToggleSign, type: ButtonType.function),
                      _CalcButton(label: '%', onTap: _onPercent, type: ButtonType.function),
                      _CalcButton(
                        label: '÷',
                        onTap: () => _onOperator('÷'),
                        type: ButtonType.operator,
                        active: _operator == '÷' && _waitingForSecondOperand,
                      ),
                    ]),
                    _buildRow([
                      _CalcButton(label: '7', onTap: () => _onDigit('7')),
                      _CalcButton(label: '8', onTap: () => _onDigit('8')),
                      _CalcButton(label: '9', onTap: () => _onDigit('9')),
                      _CalcButton(
                        label: '×',
                        onTap: () => _onOperator('×'),
                        type: ButtonType.operator,
                        active: _operator == '×' && _waitingForSecondOperand,
                      ),
                    ]),
                    _buildRow([
                      _CalcButton(label: '4', onTap: () => _onDigit('4')),
                      _CalcButton(label: '5', onTap: () => _onDigit('5')),
                      _CalcButton(label: '6', onTap: () => _onDigit('6')),
                      _CalcButton(
                        label: '-',
                        onTap: () => _onOperator('-'),
                        type: ButtonType.operator,
                        active: _operator == '-' && _waitingForSecondOperand,
                      ),
                    ]),
                    _buildRow([
                      _CalcButton(label: '1', onTap: () => _onDigit('1')),
                      _CalcButton(label: '2', onTap: () => _onDigit('2')),
                      _CalcButton(label: '3', onTap: () => _onDigit('3')),
                      _CalcButton(
                        label: '+',
                        onTap: () => _onOperator('+'),
                        type: ButtonType.operator,
                        active: _operator == '+' && _waitingForSecondOperand,
                      ),
                    ]),
                    _buildRow([
                      _CalcButton(label: '⌫', onTap: _onBackspace, type: ButtonType.function),
                      _CalcButton(label: '0', onTap: () => _onDigit('0')),
                      _CalcButton(label: '.', onTap: _onDecimal),
                      _CalcButton(label: '=', onTap: _onEquals, type: ButtonType.operator),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(List<Widget> buttons) {
    return Expanded(
      child: Row(
        children: buttons.map((b) => Expanded(child: b)).toList(),
      ),
    );
  }
}

enum ButtonType { digit, operator, function }

class _CalcButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final ButtonType type;
  final bool active;

  const _CalcButton({
    required this.label,
    required this.onTap,
    this.type = ButtonType.digit,
    this.active = false,
  });

  Color get _backgroundColor {
    if (active) return Colors.white;
    switch (type) {
      case ButtonType.function:
        return const Color(0xFF636366);
      case ButtonType.operator:
        return const Color(0xFFFF9F0A);
      case ButtonType.digit:
        return const Color(0xFF2C2C2E);
    }
  }

  Color get _textColor {
    if (active) return const Color(0xFFFF9F0A);
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Material(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          splashColor: Colors.white24,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: _textColor,
                fontSize: 28,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

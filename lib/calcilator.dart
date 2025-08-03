import 'package:flutter/material.dart';

void main() => runApp(CalculatorApp());

class CalculatorApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StringBuffer Calculator',
      debugShowCheckedModeBanner: false,
      home: StringBufferCalculator(),
    );
  }
}

class StringBufferCalculator extends StatefulWidget {
  @override
  _StringBufferCalculatorState createState() => _StringBufferCalculatorState();
}

class _StringBufferCalculatorState extends State<StringBufferCalculator> {
  // StringBuffer - asosiy logika
  StringBuffer _displayBuffer = StringBuffer(); // Ekranga chiqadigan matn
  StringBuffer _expressionBuffer = StringBuffer(); // Ifodani saqlash

  String _displayText = "0"; // Ekranga chiqadigan matn
  String _expressionText = "";

  double _num1 = 0;
  double _num2 = 0;
  String _operand = "";
  bool _isNewNumber = true;

  // Raqam tugmasi bosilganda
  void _onDigitPressed(String digit) {
    setState(() {
      if (_isNewNumber) {
        _displayBuffer.clear();
        _isNewNumber = false;
      }

      // Agar ekranda 0 bo'lsa, uni o'chirib yangi raqamni qo'yamiz
      if (_displayBuffer.toString() == "0" && digit != ".") {
        _displayBuffer.clear();
      }

      _displayBuffer.write(digit);
      _displayText = _displayBuffer.toString();

      // Ifodaga ham qo'shamiz
      if (_operand.isNotEmpty) {
        // Oxirgi ifodani yangilash
        _expressionBuffer.write(digit);
        _expressionText = _expressionBuffer.toString();
      }
    });
  }

  // Operator tugmasi bosilganda (+, -, ×, ÷)
  void _onOperatorPressed(String operator) {
    setState(() {
      if (!_isNewNumber && _operand.isNotEmpty && _expressionBuffer.isNotEmpty) {
        // Oldin amalni bajarish
        _calculateResult();
      }

      // Raqamni saqlash
      _num1 = double.parse(_displayBuffer.toString());

      // Operatorni saqlash
      _operand = operator;
      _isNewNumber = true;

      // Ifodani yaratish
      _expressionBuffer.clear();
      _expressionBuffer.write(_num1.toString());

      // Operatorni ifodaga qo'shish
      String displayOperator = operator;
      if (operator == "x") displayOperator = "×";
      if (operator == "/") displayOperator = "÷";

      _expressionBuffer.write(" $displayOperator ");
      _expressionText = _expressionBuffer.toString();
    });
  }

  // Natijani hisoblash
  void _calculateResult() {
    setState(() {
      try {
        if (_operand.isNotEmpty) {
          _num2 = double.parse(_displayBuffer.toString());

          double result = 0;
          switch (_operand) {
            case "+":
              result = _num1 + _num2;
              break;
            case "-":
              result = _num1 - _num2;
              break;
            case "x":
              result = _num1 * _num2;
              break;
            case "/":
              if (_num2 != 0) {
                result = _num1 / _num2;
              } else {
                _displayText = "Error";
                _resetCalculator();
                return;
              }
              break;
          }

          // Butun son bo'lsa, .0 ni olib tashlash
          if (result == result.toInt()) {
            _displayBuffer.clear();
            _displayBuffer.write(result.toInt().toString());
          } else {
            _displayBuffer.clear();
            _displayBuffer.write(result.toString());
          }

          _displayText = _displayBuffer.toString();

          // Ifodani yangilash
          _expressionBuffer.write(_num2.toString());
          _expressionBuffer.write(" =");
          _expressionText = _expressionBuffer.toString();

          // Yangi hisoblash uchun tayyorgarlik
          _num1 = double.parse(_displayText);
          _operand = "";
          _isNewNumber = true;
        }
      } catch (e) {
        _displayText = "Error";
        _resetCalculator();
      }
    });
  }

  // Tozalash (CLEAR)
  void _clearAll() {
    setState(() {
      _resetCalculator();
    });
  }

  // Kalkulyatorni tozalash
  void _resetCalculator() {
    _displayBuffer.clear();
    _displayBuffer.write("0");
    _expressionBuffer.clear();
    _displayText = "0";
    _expressionText = "";
    _num1 = 0;
    _num2 = 0;
    _operand = "";
    _isNewNumber = true;
  }

  // Nuqta tugmasi
  void _onDecimalPressed() {
    setState(() {
      if (_isNewNumber) {
        _displayBuffer.clear();
        _displayBuffer.write("0.");
        _displayText = _displayBuffer.toString();
        _isNewNumber = false;
      } else if (!_displayBuffer.toString().contains(".")) {
        _displayBuffer.write(".");
        _displayText = _displayBuffer.toString();
      }
    });
  }

  // +/- tugmasi
  void _toggleSign() {
    setState(() {
      String current = _displayBuffer.toString();
      if (current != "0") {
        if (current.startsWith("-")) {
          _displayBuffer.clear();
          _displayBuffer.write(current.substring(1));
        } else {
          _displayBuffer.clear();
          _displayBuffer.write("-$current");
        }
        _displayText = _displayBuffer.toString();
      }
    });
  }

  // Tugma yaratish
  Widget _buildButton(String text, {Color color = Colors.white, Color textColor = Colors.black}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: ElevatedButton(
          onPressed: () {
            switch (text) {
              case "0": case "1": case "2": case "3": case "4":
              case "5": case "6": case "7": case "8": case "9":
              _onDigitPressed(text);
              break;
              case ".":
                _onDecimalPressed();
                break;
              case "+": case "-": case "x": case "/":
              _onOperatorPressed(text);
              break;
              case "=":
                _calculateResult();
                break;
              case "CLEAR":
                _clearAll();
                break;
              case "+/-":
                _toggleSign();
                break;
              default:
              // Boshqa tugmalar
                break;
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: textColor,
            padding: EdgeInsets.all(20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: <Widget>[
          //  (yuqori qism)
          Container(
            padding: EdgeInsets.only(top: 50, right: 20, left: 20, bottom: 10),
            alignment: Alignment.centerRight,
            child: Text(
              _expressionText,
              style: TextStyle(
                fontSize: 24,
                color: Colors.grey[400],
              ),
            ),
          ),

          // Asosiy display
          Expanded(
            flex: 2,
            child: Container(
              padding: EdgeInsets.all(20),
              alignment: Alignment.centerRight,
              child: Text(
                _displayText,
                style: TextStyle(
                  fontSize: 60,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // Tugmalar
          Expanded(
            flex: 4,
            child: Container(
              padding: EdgeInsets.all(10),
              child: Column(
                children: [
                  // 1-qator
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton("CLEAR", color: Colors.redAccent, textColor: Colors.white),
                        _buildButton("()", color: Colors.grey[700]!, textColor: Colors.white),
                        _buildButton("%", color: Colors.grey[700]!, textColor: Colors.white),
                        _buildButton("/", color: Colors.amber, textColor: Colors.white),
                      ],
                    ),
                  ),
                  // 2-qator
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton("7"),
                        _buildButton("8"),
                        _buildButton("9"),
                        _buildButton("x", color: Colors.amber, textColor: Colors.white),
                      ],
                    ),
                  ),
                  // 3-qator
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton("4"),
                        _buildButton("5"),
                        _buildButton("6"),
                        _buildButton("-", color: Colors.amber, textColor: Colors.white),
                      ],
                    ),
                  ),
                  // 4-qator
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton("1"),
                        _buildButton("2"),
                        _buildButton("3"),
                        _buildButton("+", color: Colors.amber, textColor: Colors.white),
                      ],
                    ),
                  ),
                  // 5-qator
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton("+/-", color: Colors.grey[700]!, textColor: Colors.white),
                        _buildButton("0"),
                        _buildButton("."),
                        _buildButton("=", color: Colors.amber, textColor: Colors.white),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
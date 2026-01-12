import 'dart:math';
import 'package:flutter/material.dart';

class ConversionStep {
  final String char;
  final List<String> stack;
  final String output;
  final String explanation;
  final int index;

  ConversionStep({
    required this.char,
    required this.stack,
    required this.output,
    required this.explanation,
    required this.index,
  });
}

class EvaluationStep {
  final String token;
  final List<double> stack;
  final String explanation;
  final int index;

  EvaluationStep({
    required this.token,
    required this.stack,
    required this.explanation,
    required this.index,
  });
}

enum AppPhase { input, converting, assigningValues, evaluating }

class InfixPostfixVisualizer extends StatefulWidget {
  const InfixPostfixVisualizer({super.key});

  @override
  State<InfixPostfixVisualizer> createState() => _InfixPostfixVisualizerState();
}

class _InfixPostfixVisualizerState extends State<InfixPostfixVisualizer> {
  final TextEditingController _infixController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  // Phase State
  AppPhase _phase = AppPhase.input;

  // Conversion State
  List<ConversionStep> _conversionSteps = [];
  int _currentConvIdx = -1;
  String _currentInput = "";
  String _postfixResult = "";

  // Variable Mapping State
  final Map<String, double> _variableValues = {};
  final Map<String, TextEditingController> _varControllers = {};

  // Evaluation State
  List<EvaluationStep> _evaluationSteps = [];
  int _currentEvalIdx = -1;

  @override
  void initState() {
    super.initState();
    _requestFocus();
  }

  void _requestFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  void _generateConversionSteps() {
    String infix = _infixController.text.replaceAll(' ', '');
    if (infix.isEmpty) return;

    _currentInput = infix;
    List<ConversionStep> steps = [];
    List<String> stack = [];
    String output = "";

    final precedence = {'+': 1, '-': 1, '*': 2, '/': 2, '^': 3};
    final rightAssociative = {'^'};

    steps.add(
      ConversionStep(
        char: '',
        stack: [],
        output: '',
        explanation: 'Starting conversion...',
        index: -1,
      ),
    );

    for (int i = 0; i < infix.length; i++) {
      String char = infix[i];

      if (RegExp(r'[0-9a-zA-Z]').hasMatch(char)) {
        output += char;
        steps.add(
          ConversionStep(
            char: char,
            stack: List.from(stack),
            output: output,
            explanation: '$char is an operand, add it directly to output.',
            index: i,
          ),
        );
      } else if (char == '(') {
        stack.add(char);
        steps.add(
          ConversionStep(
            char: char,
            stack: List.from(stack),
            output: output,
            explanation: 'Opening bracket detected, push to stack.',
            index: i,
          ),
        );
      } else if (char == ')') {
        steps.add(
          ConversionStep(
            char: char,
            stack: List.from(stack),
            output: output,
            explanation:
                'Closing bracket detected, pop from stack until "(" is found.',
            index: i,
          ),
        );
        while (stack.isNotEmpty && stack.last != '(') {
          output += stack.removeLast();
          steps.add(
            ConversionStep(
              char: char,
              stack: List.from(stack),
              output: output,
              explanation: 'Popping operator to output.',
              index: i,
            ),
          );
        }
        if (stack.isNotEmpty) stack.removeLast();
        steps.add(
          ConversionStep(
            char: char,
            stack: List.from(stack),
            output: output,
            explanation: 'Discarding the opening bracket.',
            index: i,
          ),
        );
      } else if (precedence.containsKey(char)) {
        while (stack.isNotEmpty &&
            stack.last != '(' &&
            precedence.containsKey(stack.last) &&
            (precedence[stack.last]! > precedence[char]! ||
                (precedence[stack.last]! == precedence[char]! &&
                    !rightAssociative.contains(char)))) {
          output += stack.removeLast();
          steps.add(
            ConversionStep(
              char: char,
              stack: List.from(stack),
              output: output,
              explanation:
                  'Stack top has higher/equal precedence. Pop to output.',
              index: i,
            ),
          );
        }
        stack.add(char);
        steps.add(
          ConversionStep(
            char: char,
            stack: List.from(stack),
            output: output,
            explanation: 'Push current operator "$char" to stack.',
            index: i,
          ),
        );
      }
    }

    while (stack.isNotEmpty) {
      output += stack.removeLast();
      steps.add(
        ConversionStep(
          char: 'End',
          stack: List.from(stack),
          output: output,
          explanation: 'Infix scanning finished. Pop remaining operators.',
          index: infix.length,
        ),
      );
    }

    setState(() {
      _conversionSteps = steps;
      _currentConvIdx = 0;
      _postfixResult = output;
      _phase = AppPhase.converting;
    });
  }

  void _prepareEvaluation() {
    final letters = RegExp(
      r'[a-zA-Z]',
    ).allMatches(_postfixResult).map((m) => m.group(0)!).toSet();

    if (letters.isNotEmpty) {
      setState(() {
        _varControllers.clear();
        for (var l in letters) {
          _varControllers[l] = TextEditingController();
        }
        _phase = AppPhase.assigningValues;
      });
    } else {
      _generateEvaluationSteps();
    }
  }

  void _generateEvaluationSteps() {
    List<EvaluationStep> steps = [];
    List<double> stack = [];
    final tokens = _postfixResult.split('');

    steps.add(
      EvaluationStep(
        token: '',
        stack: [],
        explanation: 'Starting postfix evaluation...',
        index: -1,
      ),
    );

    for (int i = 0; i < tokens.length; i++) {
      String token = tokens[i];

      if (RegExp(r'[0-9]').hasMatch(token)) {
        double val = double.parse(token);
        stack.add(val);
        steps.add(
          EvaluationStep(
            token: token,
            stack: List.from(stack),
            explanation: 'Operand $token detected, push to stack.',
            index: i,
          ),
        );
      } else if (RegExp(r'[a-zA-Z]').hasMatch(token)) {
        double val = _variableValues[token] ?? 0;
        stack.add(val);
        steps.add(
          EvaluationStep(
            token: token,
            stack: List.from(stack),
            explanation:
                'Variable $token (value: $val) detected, push to stack.',
            index: i,
          ),
        );
      } else {
        if (stack.length < 2) continue;
        double b = stack.removeLast();
        double a = stack.removeLast();
        double res = 0;

        switch (token) {
          case '+':
            res = a + b;
            break;
          case '-':
            res = a - b;
            break;
          case '*':
            res = a * b;
            break;
          case '/':
            res = a / b;
            break;
          case '^':
            res = pow(a, b).toDouble();
            break;
        }

        stack.add(res);
        steps.add(
          EvaluationStep(
            token: token,
            stack: List.from(stack),
            explanation:
                'Operator $token: pop $b and $a, calculate $a $token $b = $res, push result.',
            index: i,
          ),
        );
      }
    }

    setState(() {
      _evaluationSteps = steps;
      _currentEvalIdx = 0;
      _phase = AppPhase.evaluating;
    });
  }

  void _reset() {
    setState(() {
      _phase = AppPhase.input;
      _infixController.clear();
      _conversionSteps.clear();
      _evaluationSteps.clear();
      _currentConvIdx = -1;
      _currentEvalIdx = -1;
      _postfixResult = "";
    });
    _requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Infix Explorer'),
        centerTitle: true,
        actions: [
          if (_phase != AppPhase.input)
            IconButton(icon: const Icon(Icons.refresh), onPressed: _reset),
        ],
      ),
      body: _buildMainContent(colorScheme),
    );
  }

  Widget _buildMainContent(ColorScheme color) {
    switch (_phase) {
      case AppPhase.input:
        return _buildInputPhase(color);
      case AppPhase.converting:
        return _buildConversionPhase(color);
      case AppPhase.assigningValues:
        return _buildVariableInputPhase(color);
      case AppPhase.evaluating:
        return _buildEvaluationPhase(color);
    }
  }

  Widget _buildInputPhase(ColorScheme color) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_fix_high, size: 64, color: Colors.blueAccent),
            const SizedBox(height: 24),
            const Text(
              "Infix to Postfix Visualizer",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "Enter a mathematical expression to see how it's converted and evaluated.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _infixController,
              focusNode: _focusNode,
              autofocus: true,
              style: const TextStyle(fontSize: 20),
              decoration: InputDecoration(
                hintText: "e.g. A + B * C",
                filled: true,
                fillColor: color.surfaceContainerHighest.withValues(alpha: 0.3),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (_) => _generateConversionSteps(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _generateConversionSteps,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                "Start Visualization",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConversionPhase(ColorScheme color) {
    final step = _conversionSteps[_currentConvIdx];
    return Column(
      children: [
        _buildScannerBar(
          _currentInput.split(''),
          step.index,
          color,
          "SCANNED INFIX",
        ),
        Expanded(
          child: Row(
            children: [
              _buildGenericStackView("OPERATOR STACK", step.stack, color),
              _buildGenericResultView(
                "POSTFIX OUTPUT",
                step.output.split(''),
                color,
              ),
            ],
          ),
        ),
        _buildStepController(
          step.explanation,
          _currentConvIdx,
          _conversionSteps.length,
          () => setState(() => _currentConvIdx--),
          () => setState(() => _currentConvIdx++),
          onFinish: _prepareEvaluation,
          finishLabel: "Evaluate Postfix",
          color: color,
        ),
      ],
    );
  }

  Widget _buildVariableInputPhase(ColorScheme color) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.settings_input_component,
              size: 48,
              color: Colors.orange,
            ),
            const SizedBox(height: 16),
            const Text(
              "Map Variables to Values",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            ..._varControllers.entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: TextField(
                  controller: e.value,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Value for ${e.key}",
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.functions),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                for (var e in _varControllers.entries) {
                  _variableValues[e.key] = double.tryParse(e.value.text) ?? 0;
                }
                _generateEvaluationSteps();
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Start Evaluation"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEvaluationPhase(ColorScheme color) {
    final step = _evaluationSteps[_currentEvalIdx];
    return Column(
      children: [
        _buildScannerBar(
          _postfixResult.split(''),
          step.index,
          color,
          "POSTFIX SCANNER",
        ),
        Expanded(
          child: Row(
            children: [
              _buildGenericStackView(
                "OPERAND STACK",
                step.stack
                    .map(
                      (s) =>
                          s.toStringAsFixed(s.truncateToDouble() == s ? 0 : 2),
                    )
                    .toList(),
                color,
              ),
              _buildEvalResultView(
                step.stack.isNotEmpty ? step.stack.last : null,
                color,
              ),
            ],
          ),
        ),
        _buildStepController(
          step.explanation,
          _currentEvalIdx,
          _evaluationSteps.length,
          () => setState(() => _currentEvalIdx--),
          () => setState(() => _currentEvalIdx++),
          onFinish: _reset,
          finishLabel: "Finish",
          color: color,
        ),
      ],
    );
  }

  Widget _buildScannerBar(
    List<String> items,
    int currentIdx,
    ColorScheme color,
    String label,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      width: double.infinity,
      color: color.primaryContainer.withValues(alpha: 0.1),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: items.asMap().entries.map((e) {
                bool isCurrent = currentIdx == e.key;
                bool isPassed = currentIdx > e.key;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? color.primary
                        : (isPassed
                              ? color.primary.withValues(alpha: 0.05)
                              : Colors.transparent),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isCurrent
                          ? color.primary
                          : color.outline.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    e.value,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isCurrent ? color.onPrimary : color.onSurface,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenericStackView(
    String title,
    List<String> items,
    ColorScheme color,
  ) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.surfaceContainerHighest.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.outline.withValues(alpha: 0.1)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: color.primary,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                reverse: true,
                itemCount: items.length,
                padding: const EdgeInsets.all(12),
                itemBuilder: (context, index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    margin: const EdgeInsets.only(bottom: 8),
                    height: 50,
                    decoration: BoxDecoration(
                      color: color.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      items[index],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenericResultView(
    String title,
    List<String> items,
    ColorScheme color,
  ) {
    return Expanded(
      flex: 2,
      child: Container(
        margin: const EdgeInsets.fromLTRB(0, 12, 12, 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.outline.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: color.secondary,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: items
                  .map(
                    (char) => TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 400),
                      builder: (context, value, child) => Transform.scale(
                        scale: value,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: color.secondaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            char,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEvalResultView(double? currentResult, ColorScheme color) {
    return Expanded(
      flex: 2,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "CURRENT RESULT",
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: color.secondary,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
              decoration: BoxDecoration(
                color: color.secondaryContainer,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Text(
                currentResult?.toStringAsFixed(
                      currentResult.truncateToDouble() == currentResult ? 0 : 2,
                    ) ??
                    "0",
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepController(
    String explanation,
    int currentIdx,
    int total,
    VoidCallback onPrev,
    VoidCallback onNext, {
    required VoidCallback onFinish,
    required String finishLabel,
    required ColorScheme color,
  }) {
    bool isLast = currentIdx == total - 1;
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      decoration: BoxDecoration(
        color: color.surfaceContainerHighest.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            explanation,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                onPressed: currentIdx > 0 ? onPrev : null,
                icon: const Icon(Icons.chevron_left),
              ),
              const SizedBox(width: 24),
              Text(
                "Step ${currentIdx + 1} / $total",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 24),
              if (!isLast)
                IconButton.filled(
                  onPressed: onNext,
                  icon: const Icon(Icons.chevron_right),
                )
              else
                ElevatedButton.icon(
                  onPressed: onFinish,
                  icon: const Icon(Icons.rocket_launch, size: 18),
                  label: Text(finishLabel),
                ),
            ],
          ),
        ],
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'grade.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<TextEditingController> gradeControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];

  final List<TextEditingController> weightControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];

  final TextEditingController targetController =
  TextEditingController();

  String result = '';
  bool isError = false;

  final Color navy = const Color(0xFF14263E);
  final Color teal = const Color(0xFF128681);

  void addGrade() {
    setState(() {
      gradeControllers.add(TextEditingController());
      weightControllers.add(TextEditingController());
      result = '';
    });
  }

  void removeGrade(int index) {
    if (gradeControllers.length > 1) {
      setState(() {
        gradeControllers.removeAt(index).dispose();
        weightControllers.removeAt(index).dispose();
        result = '';
      });
    }
  }

  double getTotalWeight() {
    double total = 0;

    for (var controller in weightControllers) {
      double? weight = double.tryParse(controller.text);

      if (weight != null && weight.isFinite) {
        total += weight;
      }
    }

    return total;
  }

  void calculate() {
    try {
      List<double> grades = [];
      List<double> weights = [];

      for (int i = 0; i < gradeControllers.length; i++) {
        grades.add(double.parse(gradeControllers[i].text));
        weights.add(double.parse(weightControllers[i].text));
      }

      double target = double.parse(targetController.text);

      double required = GradeCalculator.calculate(
        grades,
        weights,
        target,
      );

      setState(() {
        isError = false;

        if (required > 100) {
          result =
          'Required grade: ${required.toStringAsFixed(2)}%\n'
              'Your target is not achievable.';
          isError = true;
        } else if (required <= 0) {
          result = 'Your target grade is already secured!';
        } else {
          result =
          'Required final exam grade:\n'
              '${required.toStringAsFixed(2)}%';
        }
      });
    } on FormatException {
      setState(() {
        isError = true;
        result = 'Please enter valid numbers in all fields.';
      });
    } catch (e) {
      setState(() {
        isError = true;
        result = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void reset() {
    setState(() {
      for (var controller in gradeControllers) {
        controller.dispose();
      }

      for (var controller in weightControllers) {
        controller.dispose();
      }

      gradeControllers.clear();
      weightControllers.clear();

      for (int i = 0; i < 3; i++) {
        gradeControllers.add(TextEditingController());
        weightControllers.add(TextEditingController());
      }

      targetController.clear();
      result = '';
      isError = false;
    });
  }

  Widget numberField(
      TextEditingController controller,
      String label,
      ) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
      ),
      onChanged: (value) {
        setState(() {
          result = '';
        });
      },
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (var controller in gradeControllers) {
      controller.dispose();
    }

    for (var controller in weightControllers) {
      controller.dispose();
    }

    targetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double totalWeight = getTotalWeight();
    double finalWeight = 100 - totalWeight;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FA),

      appBar: AppBar(
        title: const Text('Grade Predictor'),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Current Grades',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Enter your grades and their weights.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            for (int i = 0; i < gradeControllers.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),

                child: Row(
                  children: [
                    Expanded(
                      child: numberField(
                        gradeControllers[i],
                        'Grade ${i + 1} (%)',
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: numberField(
                        weightControllers[i],
                        'Weight (%)',
                      ),
                    ),

                    IconButton(
                      onPressed: gradeControllers.length > 1
                          ? () => removeGrade(i)
                          : null,
                      icon: const Icon(Icons.delete_outline),
                      color: Colors.red,
                    ),
                  ],
                ),
              ),

            Center(
              child: OutlinedButton.icon(
                onPressed: addGrade,
                icon: const Icon(Icons.add),
                label: const Text('Add Grade'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: teal,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE3EEEF),
                borderRadius: BorderRadius.circular(12),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Weight: '
                        '${totalWeight.toStringAsFixed(1)}%',
                  ),

                  const SizedBox(height: 10),

                  LinearProgressIndicator(
                    value: (totalWeight / 100)
                        .clamp(0.0, 1.0)
                        .toDouble(),
                    color: teal,
                    backgroundColor: Colors.white,
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'Final Exam Weight: '
                        '${finalWeight.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Target Course Grade',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),

            const SizedBox(height: 10),

            numberField(targetController, 'Target Grade (%)'),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: calculate,
              style: ElevatedButton.styleFrom(
                backgroundColor: teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Calculate',
                style: TextStyle(fontSize: 18),
              ),
            ),

            if (result.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isError ? Colors.red : teal,
                  ),
                ),
                child: Text(
                  result,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isError ? Colors.red : teal,
                  ),
                ),
              ),

            const SizedBox(height: 10),

            TextButton.icon(
              onPressed: reset,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
              style: TextButton.styleFrom(
                foregroundColor: navy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

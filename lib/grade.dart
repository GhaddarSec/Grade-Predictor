
class GradeCalculator {
  static double totalWeight(List<double> weights) {
    double total = 0;

    for (double weight in weights) {
      total += weight;
    }

    return total;
  }

  static double calculate(
      List<double> grades,
      List<double> weights,
      double target,
      ) {
    double currentGrade = 0;
    double weightSum = totalWeight(weights);

    if (!target.isFinite || target < 0 || target > 100) {
      throw Exception('Target must be between 0 and 100.');
    }

    for (int i = 0; i < grades.length; i++) {
      if (!grades[i].isFinite ||
          grades[i] < 0 || grades[i] > 100) {
        throw Exception('Grades must be between 0 and 100.');
      }

      if (!weights[i].isFinite || weights[i] <= 0) {
        throw Exception('Weights must be positive.');
      }

      currentGrade += grades[i] * weights[i] / 100;
    }

    if (weightSum >= 100) {
      throw Exception('Total weight must be less than 100%.');
    }

    double finalWeight = 100 - weightSum;

    double requiredGrade =
        (target - currentGrade) * 100 / finalWeight;

    return requiredGrade;
  }
}

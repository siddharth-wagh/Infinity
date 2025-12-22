import 'dart:math' as math;
import 'models.dart';
import '../shared/excel_functions.dart';

class ChildEducationCalculatorService {
  ChildEducationResult compute(ChildEducationInputs inputs) {
    // Using exact Excel formulas as specified
    
    // 1) Time-to-goal (remaining years) - Auto-calculated based on child age
    final int years8th10th = inputs.age8th10th - inputs.childAge;
    final int years11th12th = inputs.age11th12th - inputs.childAge;
    final int yearsGraduation = inputs.ageGraduation - inputs.childAge;
    final int yearsPostGrad = inputs.agePostGrad - inputs.childAge;
    
    // 2) Future cost at milestone using 10% education inflation (hard-coded)
    // Excel Formula: =FV(10%, remainingYears, , -currentCost)
    final double futureCost8th10th = ExcelFunctions.fv(0.10, years8th10th, 0, -inputs.currentCost8th10th);
    final double futureCost11th12th = ExcelFunctions.fv(0.10, years11th12th, 0, -inputs.currentCost11th12th);
    final double futureCostGraduation = ExcelFunctions.fv(0.10, yearsGraduation, 0, -inputs.currentCostGraduation);
    final double futureCostPostGrad = ExcelFunctions.fv(0.10, yearsPostGrad, 0, -inputs.currentCostPostGrad);
    
    // 3) Required monthly SIP for each milestone
    // Excel Formula: =PMT(rate%/12, remainingYears*12, , -futureCost, 0)
    final double monthlyRate = inputs.rateOfReturn / 12 / 100;
    final double sip8th10th = ExcelFunctions.pmt(monthlyRate, years8th10th * 12, 0, -futureCost8th10th, 0);
    final double sip11th12th = ExcelFunctions.pmt(monthlyRate, years11th12th * 12, 0, -futureCost11th12th, 0);
    final double sipGraduation = ExcelFunctions.pmt(monthlyRate, yearsGraduation * 12, 0, -futureCostGraduation, 0);
    final double sipPostGrad = ExcelFunctions.pmt(monthlyRate, yearsPostGrad * 12, 0, -futureCostPostGrad, 0);
    
    // 4) Total monthly SIP per child
    final double totalMonthlySip = sip8th10th + sip11th12th + sipGraduation + sipPostGrad;
    
    // Create stage results
    final EducationStageResult stage8th10th = EducationStageResult(
      stageName: '8th -10th STD',
      age: inputs.age8th10th,
      currentCost: inputs.currentCost8th10th,
      futureCost: futureCost8th10th,
      monthlySip: sip8th10th.abs(),
      remainingYears: years8th10th,
    );
    
    final EducationStageResult stage11th12th = EducationStageResult(
      stageName: '11th -12th STD',
      age: inputs.age11th12th,
      currentCost: inputs.currentCost11th12th,
      futureCost: futureCost11th12th,
      monthlySip: sip11th12th.abs(),
      remainingYears: years11th12th,
    );
    
    final EducationStageResult stageGraduation = EducationStageResult(
      stageName: 'Un-Graduation',
      age: inputs.ageGraduation,
      currentCost: inputs.currentCostGraduation,
      futureCost: futureCostGraduation,
      monthlySip: sipGraduation.abs(),
      remainingYears: yearsGraduation,
    );
    
    final EducationStageResult stagePostGrad = EducationStageResult(
      stageName: 'Post Graduation',
      age: inputs.agePostGrad,
      currentCost: inputs.currentCostPostGrad,
      futureCost: futureCostPostGrad,
      monthlySip: sipPostGrad.abs(),
      remainingYears: yearsPostGrad,
    );
    
    return ChildEducationResult(
      childName: inputs.childName,
      childAge: inputs.childAge,
      rateOfReturn: inputs.rateOfReturn,
      stage8th10th: stage8th10th,
      stage11th12th: stage11th12th,
      stageGraduation: stageGraduation,
      stagePostGrad: stagePostGrad,
      totalMonthlySip: totalMonthlySip,
    );
  }
}



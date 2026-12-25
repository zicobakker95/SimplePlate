// The calorie suggestion. Expected values are worked out by hand from the
// Mifflin-St Jeor formula, not copied from the code.
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_plate/models/user_profile.dart';

UserProfile profile({
  int age = 30,
  BiologicalSex sex = BiologicalSex.male,
  double heightCm = 180,
  double weightKg = 80,
  ActivityLevel activity = ActivityLevel.moderate,
  WeightGoal goal = WeightGoal.maintain,
}) => UserProfile(
  age: age,
  sex: sex,
  heightCm: heightCm,
  weightKg: weightKg,
  activityLevel: activity,
  weightGoal: goal,
);

void main() {
  test('an average man', () {
    // 10*80 + 6.25*180 - 5*30 + 5 = 1780; * 1.55 = 2759
    expect(profile().bmr, 1780);
    expect(profile().suggestedCalories, 2759);
    expect(profile(goal: WeightGoal.lose).suggestedCalories, 2259);
    expect(profile(goal: WeightGoal.lose).deficitWithheld, isFalse);
  });

  test('losing weight never goes under 1500 for men and 1200 for women', () {
    // 10*60 + 6.25*165 - 5*60 + 5 = 1336.25; * 1.2 = 1603.5; - 500 = 1103.5
    final man = profile(
      age: 60,
      heightCm: 165,
      weightKg: 60,
      activity: ActivityLevel.sedentary,
      goal: WeightGoal.lose,
    );
    expect(man.suggestedCalories, 1500);

    // 10*60 + 6.25*160 - 5*50 - 161 = 1189; * 1.2 = 1426.8; - 500 = 926.8
    final woman = profile(
      age: 50,
      sex: BiologicalSex.female,
      heightCm: 160,
      weightKg: 60,
      activity: ActivityLevel.sedentary,
      goal: WeightGoal.lose,
    );
    expect(woman.suggestedCalories, 1200);
  });

  test('"lose weight" never suggests more than somebody uses', () {
    // 10*50 + 6.25*155 - 5*75 + 5 = 1098.75; * 1.2 = 1318.5, under the 1500.
    final small = profile(
      age: 75,
      heightCm: 155,
      weightKg: 50,
      activity: ActivityLevel.sedentary,
      goal: WeightGoal.lose,
    );
    expect(small.suggestedCalories, 1319);
  });

  test('no deficit for someone who already weighs too little', () {
    // BMI 16.5. 10*48 + 6.25*170.5 - 5*25 - 161 = 1259.6; * 1.55 = 1952.4
    final p = profile(
      age: 25,
      sex: BiologicalSex.female,
      heightCm: 170.5,
      weightKg: 48,
      goal: WeightGoal.lose,
    );
    expect(p.isUnderweight, isTrue);
    expect(p.deficitWithheld, isTrue);
    expect(p.suggestedCalories, 1952);
    expect(p.suggestedCalories, p.tdee.round());
  });

  test('no deficit for a child', () {
    final p = profile(
      age: 14,
      heightCm: 165,
      weightKg: 62,
      goal: WeightGoal.lose,
    );
    expect(p.isMinor, isTrue);
    expect(p.deficitWithheld, isTrue);
    expect(p.suggestedCalories, p.tdee.round());
    expect(profile(age: 14).deficitWithheld, isFalse, reason: 'maintaining');
    expect(profile(age: 18, goal: WeightGoal.lose).deficitWithheld, isFalse);
  });

  test('an unknown option in stored data does not break the profile', () {
    final json = profile().toJson()
      ..['activityLevel'] = 99
      ..['weightGoal'] = -1
      ..['sex'] = null;
    final p = UserProfile.fromJson(json);
    expect(p.activityLevel, ActivityLevel.moderate);
    expect(p.weightGoal, WeightGoal.maintain);
    expect(p.weightKg, 80);
  });
}

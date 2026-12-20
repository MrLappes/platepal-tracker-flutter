import 'package:flutter_test/flutter_test.dart';
import 'package:platepal_tracker/models/chat_types.dart';
import 'package:platepal_tracker/models/dish.dart';
import 'package:platepal_tracker/models/meal_plan.dart';
import 'package:platepal_tracker/providers/chat_provider.dart';
import 'package:platepal_tracker/services/chat/agent_tools.dart';
import 'package:platepal_tracker/services/chat/meal_plan_proposal.dart';

ThinkingStepResponse _thinking({
  String intent = 'Answer a question',
  List<String> requirements = const [],
}) => ThinkingStepResponse(
  userIntent: intent,
  contextRequirements: const ContextRequirements(),
  responseRequirements: requirements,
);

void main() {
  group('MealPlanProposal.fromToolArguments', () {
    test('keeps valid items and drops invalid ones', () {
      final proposal = MealPlanProposal.fromToolArguments({
        'items': [
          {
            'day': 1,
            'meal_type': 'Breakfast',
            'name': ' Oats ',
            'servings': 2,
            'calories': 350,
            'protein': 12,
          },
          {'day': 2, 'meal_type': 'dinner', 'dish_id': 'pasta', 'name': 'P'},
          {'day': 0, 'meal_type': 'lunch', 'name': 'Day zero'},
          {'day': 1.5, 'meal_type': 'lunch', 'name': 'Half day'},
          {'day': 3, 'meal_type': 'brunch', 'name': 'Brunch'},
          {'day': 3, 'meal_type': 'lunch', 'name': ''},
          {'day': 3, 'meal_type': 'lunch', 'name': 'X', 'calories': -5},
          {'day': 3, 'meal_type': 'lunch', 'name': 'X', 'servings': 99},
          'nonsense',
        ],
      });
      expect(proposal.entries, hasLength(2));
      final oats = proposal.entries.first;
      expect(oats.name, 'Oats');
      expect(oats.mealType, 'breakfast');
      expect(oats.servings, 2);
      expect(oats.nutritionPerServing?.calories, 350);
      expect(oats.nutritionPerServing?.protein, 12);
      expect(proposal.entries.last.dishId, 'pasta');
      expect(proposal.entries.last.nutritionPerServing, isNull);
    });

    test('rejects empty, invalid-only and oversized proposals', () {
      Matcher error(MealPlanProposalError e) => throwsA(
        isA<MealPlanProposalException>().having((x) => x.error, 'error', e),
      );
      expect(
        () => MealPlanProposal.fromToolArguments({}),
        error(MealPlanProposalError.noItems),
      );
      expect(
        () => MealPlanProposal.fromToolArguments({
          'items': [
            {'day': 8, 'meal_type': 'lunch', 'name': 'X'},
          ],
        }),
        error(MealPlanProposalError.invalidItems),
      );
      expect(
        () => MealPlanProposal.fromToolArguments({
          'items': List.filled(57, {
            'day': 1,
            'meal_type': 'lunch',
            'name': 'X',
          }),
        }),
        error(MealPlanProposalError.tooManyItems),
      );
    });

    test('round-trips through message metadata', () {
      final proposal = MealPlanProposal.fromToolArguments({
        'items': [
          {'day': 7, 'meal_type': 'snack', 'name': 'Fruit', 'calories': 90},
        ],
      });
      final restored = MealPlanProposal.fromJson(proposal.toJson());
      expect(restored.entries.single.day, 7);
      expect(restored.entries.single.nutritionPerServing?.calories, 90);
    });
  });

  test('toItems dates entries in the chosen week, marks them AI-made and '
      'never keeps an unknown dish id', () {
    final proposal = MealPlanProposal.fromToolArguments({
      'items': [
        {'day': 1, 'meal_type': 'lunch', 'dish_id': 'pasta', 'name': 'Pasta'},
        {'day': 3, 'meal_type': 'dinner', 'dish_id': 'made-up', 'name': 'Stew'},
        {'day': 7, 'meal_type': 'snack', 'name': 'Removed'},
      ],
    });
    final pasta = Dish(
      id: 'pasta',
      name: 'Tomato pasta',
      ingredients: const [],
      nutrition: const NutritionInfo(
        calories: 600,
        protein: 20,
        carbs: 90,
        fat: 15,
      ),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    final items = proposal.toItems(
      DateTime(2026, 12, 21),
      removed: {2},
      dishes: {'pasta': pasta},
    );
    expect(items, hasLength(2));
    expect(items.first.date, DateTime(2026, 12, 21));
    expect(items.first.dishId, 'pasta');
    expect(items.first.name, 'Tomato pasta');
    expect(items.first.nutritionPerServing?.calories, 600);
    expect(items.last.date, DateTime(2026, 12, 23));
    expect(items.last.dishId, isNull);
    expect(items.every((i) => i.source == MealPlanSource.ai), isTrue);
  });

  group('tool selection', () {
    List<String> names(List<Map<String, dynamic>> tools) => [
      for (final tool in tools) tool['function']['name'] as String,
    ];

    test('meal planning requests get the plan tool', () {
      expect(
        names(
          AgentTools.toolsForContext(
            _thinking(requirements: ['meal_planning']),
          ),
        ),
        contains('propose_meal_plan'),
      );
      expect(
        names(
          AgentTools.toolsForContext(
            _thinking(intent: 'Create a weekly meal plan for the user'),
          ),
        ),
        contains('propose_meal_plan'),
      );
      expect(names(AgentTools.allTools), contains('propose_meal_plan'));
    });

    test('the chat chip wording in every language gets the plan tool', () {
      for (final intent in [
        'Help me create a weekly meal plan',
        'Hilf mir, einen wöchentlichen Ernährungsplan zu erstellen',
        'Ayúdame a crear un plan de comidas semanal',
      ]) {
        expect(
          names(AgentTools.toolsForContext(_thinking(intent: intent))),
          contains('propose_meal_plan'),
          reason: intent,
        );
      }
    });

    test('other requests do not', () {
      expect(
        names(AgentTools.toolsForContext(_thinking())),
        isNot(contains('propose_meal_plan')),
      );
    });
  });

  test('chat provider reads plan proposals from the response step', () {
    final metadata = {
      'stepResults': [
        {
          'stepName': 'response_generation',
          'data': {
            'mealPlanProposals': [
              {'entries': []},
            ],
          },
        },
      ],
    };
    expect(ChatProvider.mealPlanProposals(metadata), hasLength(1));
    expect(ChatProvider.mealLogProposals(metadata), isEmpty);
  });
}

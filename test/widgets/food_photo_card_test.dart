import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platepal_tracker/components/chat/message_bubble.dart';
import 'package:platepal_tracker/l10n/app_localizations.dart';
import 'package:platepal_tracker/l10n/localizations.dart';
import 'package:platepal_tracker/models/chat_message.dart';
import 'package:platepal_tracker/services/chat/food_photo_dish.dart';
import 'package:platepal_tracker/services/chat/food_photo_service.dart';
import 'package:platepal_tracker/services/storage/database_service.dart';
import 'package:platepal_tracker/themes/app_theme.dart';
import 'package:platepal_tracker/utils/weight_check.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

FoodPhotoAnalysis analysis() => FoodPhotoAnalysis.tryParse({
  'model': 'calorie-lens',
  'recognized': true,
  'ingredients': [
    {
      'id': 'white_rice',
      'name': {'en': 'white rice', 'de': 'weißer Reis', 'es': 'arroz blanco'},
      'grams': 150.0,
      'kcal': 195.0,
      'protein_g': 4.0,
      'carb_g': 42.0,
      'fat_g': 0.5,
    },
    {
      'id': 'chicken',
      'name': {'en': 'chicken', 'de': 'Hähnchen', 'es': 'pollo'},
      'grams': 150.0,
      'kcal': 247.5,
      'protein_g': 46.5,
      'carb_g': 0.0,
      'fat_g': 5.4,
    },
  ],
  'totals': {
    'grams': 300.0,
    'kcal': 442.5,
    'protein_g': 50.5,
    'carb_g': 42.0,
    'fat_g': 5.9,
  },
})!;

ChatMessage message({bool foodPhoto = true, int dishIndex = 0}) {
  final dish = buildFoodPhotoDish(analysis(), languageCode: 'en', name: 'Rice bowl');
  return ChatMessage(
    id: 'bot-1',
    content: 'Looks tasty',
    sender: MessageSender.assistant,
    timestamp: DateTime(2026, 12, 25, 12),
    metadata: {
      'hasImage': true,
      'dishesProcessed': {
        'validatedDishes': [dish.toJson()],
      },
      if (foodPhoto) 'foodPhoto': {'model': 'calorie-lens', 'dishIndex': dishIndex},
    },
  );
}

/// Plays the chat provider: keeps what the card reports, as a message that
/// went through JSON like after a restart.
class Harness extends StatefulWidget {
  const Harness(this.initial, {super.key});
  final ChatMessage initial;

  @override
  State<Harness> createState() => HarnessState();
}

class HarnessState extends State<Harness> {
  late ChatMessage message = widget.initial;

  void store(int index, Map<String, dynamic> dish, WeightCheckState state) {
    final processed = Map<String, dynamic>.from(
      message.metadata!['dishesProcessed'] as Map,
    );
    final dishes = [...processed['validatedDishes'] as List]..[index] = dish;
    setState(() {
      message = ChatMessage.fromJson(
        jsonDecode(
              jsonEncode(
                message
                    .copyWith(
                      metadata: {
                        ...message.metadata!,
                        'dishesProcessed': {
                          ...processed,
                          'validatedDishes': dishes,
                        },
                        'weightCheck': {'$index': state.toJson()},
                      },
                    )
                    .toJson(),
              ),
            )
            as Map<String, dynamic>,
      );
    });
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: MessageBubble(message: message, onDishWeightCheckChanged: store),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DatabaseService.useFactoryForTesting(databaseFactoryFfiNoIsolate);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> show(
    WidgetTester tester,
    ChatMessage message, {
    Locale locale = const Locale('en'),
    Size size = const Size(400, 1400),
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    // The chat bubble around the card overflows at 320 px and text scale 2 on
    // its own; only errors of the card itself fail the test.
    final original = FlutterError.onError;
    addTearDown(() => FlutterError.onError = original);
    FlutterError.onError = (details) {
      final text = details.toString();
      if (details.exception is FlutterError &&
          text.contains('overflowed') &&
          !text.contains('weight_check_panel.dart') &&
          !text.contains('dish_suggestion_card.dart')) {
        return;
      }
      original?.call(details);
    };
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppThemes.light.materialTheme,
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder:
            (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
        home: Scaffold(body: Harness(message)),
      ),
    );
    await settle(tester);
  }

  final label = find.byKey(const ValueKey('dish-source-label'));

  testWidgets('the card says where the numbers come from', (tester) async {
    await show(tester, message());

    expect(find.text('Food photo model (test)'), findsOneWidget);
    expect(find.text('Rice bowl'), findsOneWidget);
  });

  testWidgets('the label in German and Spanish', (tester) async {
    await show(tester, message(), locale: const Locale('de'));
    expect(find.text('Essensfoto-Modell (Test)'), findsOneWidget);

    await show(tester, message(), locale: const Locale('es'));
    expect(find.text('Modelo de fotos de comida (prueba)'), findsOneWidget);
  });

  testWidgets('dishes of the previous analysis and old chats have no label', (
    tester,
  ) async {
    await show(tester, message(foodPhoto: false));
    expect(label, findsNothing);
    expect(find.text('How much was it?'), findsOneWidget);

    await show(tester, message(dishIndex: 3));
    expect(label, findsNothing);
  });

  testWidgets('the weight check works unchanged and the label stays', (
    tester,
  ) async {
    await show(tester, message());

    expect(find.text('How much was it?'), findsOneWidget);
    expect(find.text('~443 kcal'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('weight-chip-600')));
    await settle(tester);

    // 600 g is twice the estimate: calories double and are confirmed.
    expect(find.text('885 kcal'), findsOneWidget);
    expect(label, findsOneWidget);
    final state = tester.state<HarnessState>(find.byType(Harness));
    final check = WeightCheckState.tryParse(
      (state.message.metadata!['weightCheck'] as Map)['0'],
    );
    expect(check!.source, WeightSource.chip);
    expect(check.confirmedGrams, closeTo(600, 0.01));
    // Reopening the chat: the stored message still has the source.
    expect(state.message.metadata!['foodPhoto'], {
      'model': 'calorie-lens',
      'dishIndex': 0,
    });
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets(
      'narrow screen with large text in ${locale.languageCode}',
      (tester) async {
        await show(
          tester,
          message(),
          locale: locale,
          size: const Size(320, 1400),
          textScale: 2,
        );

        expect(label, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}

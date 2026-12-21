import '../../models/chat_types.dart';

/// Centralized OpenAI tool definitions for the PlatePal chat agent.
///
/// Using OpenAI function/tool calling instead of free-form JSON eliminates the
/// name-vs-id ambiguity: [createNewDishTool] has no `id` parameter so it is
/// structurally impossible for a "create" call to accidentally resolve to an
/// existing DB record.
class AgentTools {
  // ─────────────────────────────────────────────────────────────────────────
  // Tool: create_new_dish
  // ─────────────────────────────────────────────────────────────────────────
  /// Use this tool to create a brand-new dish.
  /// Deliberately has NO `id` parameter — the system assigns a UUID server-side.
  static const Map<String, dynamic> createNewDishTool = {
    'type': 'function',
    'function': {
      'name': 'create_new_dish',
      'description':
          'Creates a brand-new dish with ingredients and nutrition data. '
          'Use ONLY when the user wants to create a new dish or recipe. '
          'To log something the user ate, use log_meal instead. '
          'Do NOT use this when referencing a dish that already exists in the database.',
      'parameters': {
        'type': 'object',
        'properties': {
          'name': {
            'type': 'string',
            'description': 'The name of the dish (e.g. "Chicken Rice Bowl").',
          },
          'description': {
            'type': 'string',
            'description': 'A brief description of the dish.',
          },
          'meal_type': {
            'type': 'string',
            'enum': ['breakfast', 'lunch', 'dinner', 'snack'],
            'description': 'The meal type/category.',
          },
          'servings': {
            'type': 'number',
            'description': 'Typical number of servings (default 1).',
          },
          'reply_text': {
            'type': 'string',
            'description':
                'The conversational reply to the user explaining what was created.',
          },
          'recommendation': {
            'type': 'string',
            'description': 'Optional nutrition tip or suggestion for the user.',
          },
          'ingredients': {
            'type': 'array',
            'description':
                'List of ingredients. All nutrition values are PER 100g of the ingredient.',
            'items': {
              'type': 'object',
              'properties': {
                'name': {
                  'type': 'string',
                  'description': 'Ingredient name (e.g. "Chicken breast").',
                },
                'quantity': {
                  'type': 'number',
                  'description': 'Amount used in this dish.',
                },
                'unit': {
                  'type': 'string',
                  'description':
                      'Unit of measurement (prefer "g" or "ml" for accuracy).',
                },
                'calories_per_100': {
                  'type': 'number',
                  'description': 'Kilocalories per 100g of this ingredient.',
                },
                'protein_per_100': {
                  'type': 'number',
                  'description': 'Protein grams per 100g.',
                },
                'carbs_per_100': {
                  'type': 'number',
                  'description': 'Carbohydrate grams per 100g.',
                },
                'fat_per_100': {
                  'type': 'number',
                  'description': 'Fat grams per 100g.',
                },
                'fiber_per_100': {
                  'type': 'number',
                  'description': 'Fiber grams per 100g (0 if unknown).',
                },
              },
              'required': [
                'name',
                'quantity',
                'unit',
                'calories_per_100',
                'protein_per_100',
                'carbs_per_100',
                'fat_per_100',
              ],
            },
          },
        },
        'required': ['name', 'reply_text', 'ingredients'],
      },
    },
  };

  // ─────────────────────────────────────────────────────────────────────────
  // Tool: import_recipe_from_url
  // ─────────────────────────────────────────────────────────────────────────
  /// Use this tool when the user shares an online recipe URL and asks to
  /// import/analyze it as a new dish.
  static const Map<String, dynamic> importRecipeFromUrlTool = {
    'type': 'function',
    'function': {
      'name': 'import_recipe_from_url',
      'description':
          'Imports a recipe from a public URL and converts it into a new dish draft. '
          'Use when the user explicitly provides an online recipe link.',
      'parameters': {
        'type': 'object',
        'properties': {
          'url': {
            'type': 'string',
            'description': 'The public recipe page URL (http/https).',
          },
          'meal_type': {
            'type': 'string',
            'enum': ['breakfast', 'lunch', 'dinner', 'snack'],
            'description': 'Optional preferred meal category.',
          },
          'reply_text': {
            'type': 'string',
            'description':
                'Optional conversational reply to the user after import.',
          },
        },
        'required': ['url'],
      },
    },
  };

  // ─────────────────────────────────────────────────────────────────────────
  // Tool: reference_existing_dish
  // ─────────────────────────────────────────────────────────────────────────
  /// Use this tool ONLY when the user wants to log or view a dish that is
  /// already in the database. Requires an exact database ID from the context.
  static const Map<String, dynamic> referenceExistingDishTool = {
    'type': 'function',
    'function': {
      'name': 'reference_existing_dish',
      'description':
          'References a dish that already exists in the user\'s database. '
          'Use ONLY when you have an exact database ID from the provided context. '
          'Never guess or fabricate an ID — if you don\'t have the ID, use create_new_dish instead.',
      'parameters': {
        'type': 'object',
        'properties': {
          'dish_id': {
            'type': 'string',
            'description':
                'The exact database ID of the existing dish (from context).',
          },
          'dish_name': {
            'type': 'string',
            'description': 'Name of the dish for confirmation (cosmetic only).',
          },
          'servings': {
            'type': 'number',
            'description': 'How many servings the user wants (default 1).',
          },
          'reply_text': {
            'type': 'string',
            'description': 'The conversational reply to the user.',
          },
          'recommendation': {
            'type': 'string',
            'description': 'Optional nutrition tip.',
          },
        },
        'required': ['dish_id', 'reply_text'],
      },
    },
  };

  // ─────────────────────────────────────────────────────────────────────────
  // Tool: provide_chat_response
  // ─────────────────────────────────────────────────────────────────────────
  /// Use this tool for conversational replies that don't involve dish creation
  /// or referencing existing dishes.
  static const Map<String, dynamic> provideChatResponseTool = {
    'type': 'function',
    'function': {
      'name': 'provide_chat_response',
      'description':
          'Sends a conversational reply to the user without any dish operations. '
          'Use for nutrition advice, general questions, logging history, or any '
          'response that does not create or reference a specific dish.',
      'parameters': {
        'type': 'object',
        'properties': {
          'reply_text': {
            'type': 'string',
            'description': 'The full conversational reply to show the user.',
          },
          'recommendation': {
            'type': 'string',
            'description': 'Optional nutrition tip or call-to-action.',
          },
        },
        'required': ['reply_text'],
      },
    },
  };

  // ─────────────────────────────────────────────────────────────────────────
  // Tool: ask_clarification
  // ─────────────────────────────────────────────────────────────────────────
  /// Use this tool when critical information is missing and cannot be inferred.
  static const Map<String, dynamic> askClarificationTool = {
    'type': 'function',
    'function': {
      'name': 'ask_clarification',
      'description':
          'Asks the user a clarifying question when critical information is '
          'missing. Use sparingly — only when no reasonable assumption is possible.',
      'parameters': {
        'type': 'object',
        'properties': {
          'question': {
            'type': 'string',
            'description': 'The clarifying question to ask the user.',
          },
          'context': {
            'type': 'string',
            'description':
                'Brief context explaining why the question is needed.',
          },
        },
        'required': ['question'],
      },
    },
  };

  // ─────────────────────────────────────────────────────────────────────────
  // Tool: log_meal
  // ─────────────────────────────────────────────────────────────────────────
  /// Proposes a diary entry. The app shows it as a confirmation card and
  /// only writes the log after the user confirms.
  static const Map<String, dynamic> logMealTool = {
    'type': 'function',
    'function': {
      'name': 'log_meal',
      'description':
          'Proposes logging a meal to the user\'s food diary. Nothing is saved '
          'until the user taps Confirm on the card the app shows, so call this '
          'whenever the user says they ate or want to log something. Either '
          'pass dish_id of a dish from the provided context, or name plus '
          'calories (and macros if known) per serving for food that is not '
          'saved as a dish. Never invent a dish_id.',
      'parameters': {
        'type': 'object',
        'properties': {
          'dish_id': {
            'type': 'string',
            'description':
                'Exact database ID of an existing dish from context. Omit for '
                'food that is not saved as a dish.',
          },
          'name': {
            'type': 'string',
            'description':
                'Food name (max 100 characters). Required without dish_id.',
          },
          'calories': {
            'type': 'number',
            'description':
                'Kilocalories of ONE serving. Required without dish_id, '
                'ignored with dish_id.',
          },
          'protein': {
            'type': 'number',
            'description': 'Protein grams of one serving (without dish_id).',
          },
          'carbs': {
            'type': 'number',
            'description': 'Carbohydrate grams of one serving (without dish_id).',
          },
          'fat': {
            'type': 'number',
            'description': 'Fat grams of one serving (without dish_id).',
          },
          'fiber': {
            'type': 'number',
            'description': 'Fiber grams of one serving (without dish_id).',
          },
          'servings': {
            'type': 'number',
            'description': 'Number of servings eaten, 0.01 to 20 (default 1).',
          },
          'meal_type': {
            'type': 'string',
            'enum': ['breakfast', 'lunch', 'dinner', 'snack'],
            'description':
                'Meal of the entry. Omit to pick it from the time of day.',
          },
          'date': {
            'type': 'string',
            'description':
                'Local date as YYYY-MM-DD. Omit for today. At most one year '
                'back and 30 days ahead.',
          },
          'time': {
            'type': 'string',
            'description': 'Local time as HH:MM (24h). Omit for now.',
          },
          'reply_text': {
            'type': 'string',
            'description':
                'Short reply asking the user to confirm the entry on the card. '
                'Do not claim it is already logged.',
          },
        },
        'required': ['reply_text'],
      },
    },
  };

  // ─────────────────────────────────────────────────────────────────────────
  // Tool: propose_meal_plan
  // ─────────────────────────────────────────────────────────────────────────
  /// Proposes a weekly meal plan. The app shows it as a card the user
  /// reviews and edits; nothing is saved until the user adds it.
  static const Map<String, dynamic> proposeMealPlanTool = {
    'type': 'function',
    'function': {
      'name': 'propose_meal_plan',
      'description':
          'Proposes a weekly meal plan when the user asks for one. The app '
          'shows the plan as a card; the user reviews it and decides whether '
          'to add it to their plan, so never say it is already saved. Use '
          'dish_id only for dishes from the provided context, otherwise a '
          'name with estimated calories and macros per serving. Keep it '
          'practical and varied, respect allergies and dislikes from the '
          'context, and do not use moralising words about food.',
      'parameters': {
        'type': 'object',
        'properties': {
          'reply_text': {
            'type': 'string',
            'description':
                'Short reply introducing the plan and asking the user to '
                'review it on the card.',
          },
          'items': {
            'type': 'array',
            'description':
                'Planned items, at most 56. Usually 3-4 meals for each of '
                'the 7 days.',
            'items': {
              'type': 'object',
              'properties': {
                'day': {
                  'type': 'integer',
                  'description':
                      'Day of the week, 1-7 (1 = first day of the week the '
                      'user saves the plan into).',
                },
                'meal_type': {
                  'type': 'string',
                  'enum': ['breakfast', 'lunch', 'dinner', 'snack'],
                },
                'dish_id': {
                  'type': 'string',
                  'description':
                      'Exact database ID of an existing dish from context. '
                      'Omit for anything else. Never invent one.',
                },
                'name': {
                  'type': 'string',
                  'description': 'Food or dish name (max 100 characters).',
                },
                'servings': {
                  'type': 'number',
                  'description': 'Servings, 0.01 to 20 (default 1).',
                },
                'calories': {
                  'type': 'number',
                  'description':
                      'Estimated kilocalories of ONE serving (omit with '
                      'dish_id).',
                },
                'protein': {'type': 'number', 'description': 'Grams per serving.'},
                'carbs': {'type': 'number', 'description': 'Grams per serving.'},
                'fat': {'type': 'number', 'description': 'Grams per serving.'},
                'fiber': {'type': 'number', 'description': 'Grams per serving.'},
              },
              'required': ['day', 'meal_type', 'name'],
            },
          },
        },
        'required': ['reply_text', 'items'],
      },
    },
  };

  // ─────────────────────────────────────────────────────────────────────────
  // All tools (used as default set)
  // ─────────────────────────────────────────────────────────────────────────
  static const List<Map<String, dynamic>> allTools = [
    createNewDishTool,
    importRecipeFromUrlTool,
    referenceExistingDishTool,
    logMealTool,
    proposeMealPlanTool,
    provideChatResponseTool,
    askClarificationTool,
  ];

  // ─────────────────────────────────────────────────────────────────────────
  // Context-based tool selection
  // ─────────────────────────────────────────────────────────────────────────

  /// Returns the minimal set of tools relevant for the current turn so we
  /// don't confuse the model with irrelevant options.
  static List<Map<String, dynamic>> toolsForContext(
    ThinkingStepResponse? thinkingResult,
  ) {
    if (thinkingResult == null) return allTools;

    final ctx = thinkingResult.contextRequirements;
    final tools = <Map<String, dynamic>>[];

    // Always include the base chat response, clarification and logging tools
    tools.add(provideChatResponseTool);
    tools.add(askClarificationTool);
    tools.add(logMealTool);
    tools.add(importRecipeFromUrlTool);

    // Dish creation requested
    if (ctx.needsInfoOnDishCreation) {
      tools.add(createNewDishTool);
    }

    // Existing dish reference requested
    if (ctx.needsExistingDishes) {
      tools.add(referenceExistingDishTool);
    }

    // Weekly meal planning requested
    if (wantsMealPlan(thinkingResult)) {
      tools.add(proposeMealPlanTool);
    }

    // If neither dish flag is set but there was some cooking-related intent,
    // still expose both dish tools as fallback
    if (!ctx.needsInfoOnDishCreation && !ctx.needsExistingDishes) {
      // Pure conversation — tools already contain provide_chat_response
    }

    return tools;
  }

  /// Whether the thinking step classified the request as meal planning.
  static bool wantsMealPlan(ThinkingStepResponse thinkingResult) =>
      thinkingResult.responseRequirements.contains('meal_planning') ||
      RegExp(
        r'meal plan|weekly plan|plan (my|the|a) week|essensplan|ernährungsplan|wochenplan|plan de comidas|plan semanal',
        caseSensitive: false,
      ).hasMatch(thinkingResult.userIntent);

  /// Returns the `tool_choice` value appropriate for the context.
  /// We use 'required' so the model always calls a tool (no free-text leakage).
  static dynamic toolChoiceForContext(ThinkingStepResponse? thinkingResult) {
    return 'required';
  }

  /// Checks whether the given finish reason indicates a tool call response.
  static bool isToolCallResponse(
    String finishReason, {
    List<dynamic>? toolCalls,
  }) {
    return finishReason == 'tool_calls' || (toolCalls?.isNotEmpty ?? false);
  }
}

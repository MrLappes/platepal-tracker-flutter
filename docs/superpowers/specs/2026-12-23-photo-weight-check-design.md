# Weight check after a meal photo

**Why:** the amount is the largest error in a photo estimate. In a test on 507 weighed dishes (simulated users), the best
chip or a weight off by about 20 % cut the average calorie error from 52 % to 38 %. An exact weight gave 32 %, a weight
off by about 30 % only 45 %. Today the weight can only
be corrected in the log sheet, behind the "Weight" switch, so most people never do it.

**Goal:** one tap on the dish card is enough to correct the amount. Accepting a good estimate costs no extra tap.

**Not a goal:** new AI calls, prompt changes, camera or depth features, changes to dishes without a photo.

## Behaviour
- Shown on the suggestion card of a dish the assistant created from a message with a photo, if a total weight can be
  derived. Every ingredient counts with the grams the calories of the dish are computed with (`ingredientGrams`): g, kg,
  ml and l as they are (ml counts as g for drinks and soups), oz, lb, cup, tbsp and tsp by household size, a piece or
  item as 100 g and an unknown unit as g. A guessed weight such as "1 piece = 100 g" still counts, because the calories
  use the same number. Only a dish without ingredients, or with an amount that is not a number, has no weight and keeps
  the card as it is.
- "How much was it?" with chips in real grams, in order of size. One of them is the estimate itself ("~320 g",
  selected at the start). "Enter weight" follows. The estimate stays in force until the user taps something.
- Steps: 150 / 250 / 400 / 600 g. Estimates below 100 g use 25 / 50 / 100 / 150 g. A step within 15 % of the estimate is
  left out, so it cannot be mistaken for the estimate. The 400 g chip has the hint "about a full plate". The steps live
  in one constant so that they can be tuned after a user test. Above 600 g all steps stay and the
  estimate comes last.
- The selected chip, or the typed weight, always equals the weight the calories are for. After an ingredient change that
  hits no chip, no chip is selected and the total is shown instead. The estimate chip stays available to go back, and
  tapping it counts as confirmed.
- "Adjust ingredients" (closed by default) lists every ingredient with minus / plus and an editable amount, in the unit
  of that ingredient (for example 1 tbsp, step 0.5).
- Choosing a total scales all ingredients as shown in proportion, so an ingredient changed before keeps its share. The
  estimate chip goes back to the original dish, which is kept with the stored state. A total is also scaled from it when
  every ingredient was set to 0 g. Changing one ingredient changes
  only that one, and the total follows. Calories and macros update at once, computed on the device.
- Calories carry "~" until the amount was confirmed (chip, typed weight, ingredient change or logging).
- Log and Details use the adjusted dish. The adjusted amount survives scrolling and reopening the chat.
- What is stored per dish: the estimated total, the amount the user confirmed (only for chip, typed weight or ingredient
  change) and how it was settled, so that logging without touching anything stays distinguishable from a real
  confirmation.

### Saved dishes and edits
One rule keeps the card from losing anybody's edit: the card may replace the saved copy of a dish only while that copy
still carries the card's own update time (`isUntouchedCopy`). Saving on the dish screen sets a new update time.
- Log refreshes the saved copy with the adjusted dish while the copy is untouched, so a weight set after cancelling the
  log sheet takes effect.
- Once the dish was edited on the dish screen (a rename, new amounts), Log and Details use the saved dish as it is and
  the weight check disappears from the card.
- A dish that was saved before the card saw it (a reference to an existing dish) is never offered the check and never
  changed.

## Approaches considered
1. On the card, total first, ingredients optional (chosen): one tap, visible, no extra step.
2. A separate step before the card: every user has to pass it, even when the estimate is right.
3. Ask per ingredient: most precise, but five inputs instead of one.
"Small / normal / large" was rejected because "normal" differs per person and would anchor on a wrong estimate.

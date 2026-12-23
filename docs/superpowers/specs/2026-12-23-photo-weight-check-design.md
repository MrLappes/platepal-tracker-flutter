# Weight check after a meal photo

**Why:** the amount is the largest error in a photo estimate. In a test on 150 weighed dishes, a user weight that is
off by about 20 % cut the average calorie error from 56 % to 38 %; an exact weight gave 33 %. Today the weight can only
be corrected in the log sheet, behind the "Weight" switch, so most people never do it.

**Goal:** one tap on the dish card is enough to correct the amount. Accepting a good estimate costs no extra tap.

**Not a goal:** new AI calls, prompt changes, camera or depth features, changes to dishes without a photo.

## Behaviour
- Shown on the suggestion card of a dish the assistant created from a message with a photo, if its total weight is known
  in g (ml counts as g for drinks and soups). Otherwise the card stays as it is.
- "How much was it?" with four chips in real grams plus "Enter weight". The chip nearest to the estimate is
  preselected but the estimate itself stays in force until the user taps something.
- Steps: 150 / 250 / 400 / 600 g. Estimates below 100 g use 25 / 50 / 100 / 150 g. The 400 g chip has the hint
  "about a full plate". The steps live in one constant so that they can be tuned after a user test.
- "Adjust ingredients" (closed by default) lists every ingredient with minus / plus and an editable amount.
- Choosing a total scales all ingredients in proportion. Changing one ingredient changes only that one, and the total
  follows. Calories and macros update at once, computed on the device.
- Calories carry "~" until the amount was confirmed (chip, typed weight, ingredient change or logging).
- Log and Details use the adjusted dish. The amount of an existing saved dish is never changed by this.
- The adjusted amount survives scrolling and reopening the chat.

## Approaches considered
1. On the card, total first, ingredients optional (chosen): one tap, visible, no extra step.
2. A separate step before the card: every user has to pass it, even when the estimate is right.
3. Ask per ingredient: most precise, but five inputs instead of one.
"Small / normal / large" was rejected because "normal" differs per person and would anchor on a wrong estimate.

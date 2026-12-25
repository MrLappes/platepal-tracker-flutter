# Food photo model: specialised estimate, chat model writes the reply

**Why:** on 507 weighed cafeteria dishes a specialised photo model (calorie-lens, MIT) was off by 15.9 % in calories,
the best local chat model by 34.4 %. On phone photos of single foods it was weaker (40.6 % against 30.8 %) and named
nothing on 119 of 300. It has not been compared with the present cloud model, nor tested on mixed phone meals. This is
therefore a trial for admin accounts, not a release for everybody.

**Goal:** an admin can photograph a meal in the normal app, get ingredients, grams, calories and macros from the food
photo model, correct them with the weight check, and compare with the previous way by a switch.

**Not a goal:** opening it to other users, accuracy claims, training, changes for own-key mode or for text-only messages.

## Flow
1. The app sends the photo to `POST /v1/food-photo` when all of this holds: managed PlatePal AI, the account has
   `food_photo: true`, the switch is on, the message has a photo.
2. The backend passes it to a local model service on 127.0.0.1. The photo is held in memory only, never stored or logged.
3. `recognized: true`: the ingredients, grams, calories and macros of the dish come from the model. The chat model gets
   them as fixed facts, chooses the dish name and words the reply. Code, not the prompt, guarantees the numbers: whatever
   the chat model returns for the photographed dish is replaced by the model's ingredients.
4. `recognized: false`, an error or a timeout: exactly the previous flow, without an error for the user.
   Never mix half an answer from each source.
5. The dish card says which source was used. The weight check works on it as before.

## Contract
Request (bearer token as for chat): `{"image": "data:image/jpeg;base64,...", "total_grams": 350}`; `total_grams` is
optional, a number from 1 to 5000. JPEG, PNG or WebP, at most 5 MB decoded, at most 40 megapixels.

Response 200:
```json
{"model": "calorie-lens", "recognized": true,
 "ingredients": [{"id": "white_rice", "name": {"en": "white rice", "de": "weißer Reis", "es": "arroz blanco"},
   "grams": 180.0, "kcal": 234.0, "protein_g": 4.3, "carb_g": 51.0, "fat_g": 0.4, "confidence": 0.93}],
 "totals": {"grams": 180.0, "kcal": 234.0, "protein_g": 4.3, "carb_g": 51.0, "fat_g": 0.4}}
```
Totals are the sums of the listed ingredients. Values are for the listed grams, not per 100 g. `recognized` is false with
an empty list when the model names nothing. Food the model weighed but could not name is the last row, id `other`
("Sonstiges (nicht erkannt)"), from 1 g on: leaving it out raised the calorie error on the test dishes from 15.7 % to
18.5 %.

Errors use the existing error format: 400 `platepal_food_photo_invalid`, 401 as for chat, 403
`platepal_food_photo_off` (switched off or not allowed), 429 as for chat, 503 `platepal_food_photo_unavailable`.
`account` data (login, `/v1/auth/me`) has `"food_photo": true` only for accounts that may use it.

## Access
`PLATEPAL_TRACKER_FOOD_PHOTO` is unset (off, the default) or `admin`. Any other value is a configuration error. With
`admin`, only accounts for which `_is_admin_user` holds may call it. Existing email verification, integrity check, rate
limits and the one-request-at-a-time rule apply. There is no charge against the monthly quota, because no provider is
called.

## Before it is opened to others
Comparison with the present cloud model on 30 to 50 weighed meals, privacy text, credits for model and training data in
the app, load test.

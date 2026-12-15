# Nutrition5k evaluation meals

13 labeled meal photos used to compare vision models for PlatePal Tracker.

- Source: **Nutrition5k** — Google Research (CVPR 2021), CC BY 4.0.
  https://github.com/google-research-datasets/Nutrition5k
- Each dish has an overhead RGB image plus ground-truth total calories, macros,
  total mass, and per-ingredient amounts/nutrition from USDA-derived metadata.
- `ground_truth.json` lists the original `dish_id`, source image URL, total
  nutrition and every ingredient with grams.

Run `python3 tools/evaluate_models.py --images eval/nutrition5k/images --ground-truth eval/nutrition5k/ground_truth.json`.

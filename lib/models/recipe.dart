class Ingredient {
  final String name, quantity;
  const Ingredient(this.name, this.quantity);
}
class Recipe {
  final int id, minutes, servings;
  final String name, category, icon;
  final List<Ingredient> ingredients;
  final List<String> steps;
  const Recipe({required this.id, required this.name, required this.category,
    required this.icon, required this.minutes, required this.servings,
    required this.ingredients, required this.steps});
}
class PantryItem {
  final int id;
  final String name;
  const PantryItem(this.id, this.name);
}

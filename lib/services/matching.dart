import '../models/recipe.dart';
const aliases = {'huevos':'huevo','papas':'papa','tomates':'tomate',
  'cebollas':'cebolla','zanahorias':'zanahoria','platanos':'platano',
  'paltas':'palta','limones':'limon','atun en lata':'atun','arroz cocido':'arroz',
  'pollo cocido':'pollo','tallarines':'fideos','pasta':'fideos','salsa de soya':'sillao',
  'salsa de soja':'sillao','cebolla verde':'cebolla china','cebollas chinas':'cebolla china',
  'ajos':'ajo','panes':'pan'};
String normalize(String input) {
  var s = input.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  const from = 'áéíóúüñ', to = 'aeiouun';
  for (var i=0;i<from.length;i++) {s=s.replaceAll(from[i],to[i]);}
  s=s.replaceAll(RegExp(r'[\u0300-\u036f]'),'');
  return aliases[s] ?? s;
}
String nice(String input) {
  final s=input.trim().replaceAll(RegExp(r'\s+'),' ').toLowerCase();
  return s.isEmpty?s:s[0].toUpperCase()+s.substring(1);
}
String? validateIngredient(String value) {
  if(value.trim().isEmpty) return 'Escribe el nombre de un ingrediente.';
  if(value.trim().length>60) return 'Usa como máximo 60 caracteres.';
  if(!RegExp(r'[a-záéíóúüñ]',caseSensitive:false).hasMatch(value)) return 'Escribe un nombre válido.';
  return null;
}
class RecipeMatch {
  final Recipe recipe;
  final List<Ingredient> missing;
  RecipeMatch(this.recipe, Set<String> available): missing=recipe.ingredients.where((i)=>!available.contains(normalize(i.name))).toList();
  int get total=>recipe.ingredients.length;
  int get count=>total-missing.length;
  int get percent=>total==0?0:(100*count/total).round();
}
List<RecipeMatch> findRecipes(List<Recipe> recipes,List<PantryItem> pantry,{String category='Todos',bool all=false}) {
  final available=pantry.map((i)=>normalize(i.name)).toSet();
  final result=recipes.where((r)=>category=='Todos'||r.category==category).map((r)=>RecipeMatch(r,available)).where((m)=>all||m.count>0).toList();
  result.sort((a,b){
    var cmp=(b.count>0?1:0).compareTo(a.count>0?1:0);
    if(cmp!=0)return cmp;
    cmp=a.missing.length.compareTo(b.missing.length);if(cmp!=0)return cmp;
    cmp=b.percent.compareTo(a.percent);if(cmp!=0)return cmp;
    cmp=b.count.compareTo(a.count);if(cmp!=0)return cmp;
    return normalize(a.recipe.name).compareTo(normalize(b.recipe.name));
  });
  return result;
}

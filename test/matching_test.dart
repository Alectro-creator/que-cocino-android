import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:que_cocino/models/recipe.dart';
import 'package:que_cocino/services/matching.dart';
void main(){
  final data=jsonDecode(File('assets/recetas.json').readAsStringSync()) as List;
  final recipes=data.asMap().entries.map((e){final r=e.value;return Recipe(id:e.key+1,name:r['name'],category:r['cat'],icon:r['icon'],minutes:r['time'],servings:r['serv'],ingredients:(r['ingredients'] as List).map((i)=>Ingredient(i[0],i[1])).toList(),steps:List<String>.from(r['steps']));}).toList();
  final pantry=['Huevo','Cebolla','Aceite','Sal'].asMap().entries.map((e)=>PantryItem(e.key,e.value)).toList();
  test('20 recetas y despensa vacía',(){expect(recipes.length,20);expect(findRecipes(recipes,[]),isEmpty);expect(findRecipes(recipes,[],all:true).length,20);});
  test('Normalización de ingredientes',(){expect(normalize('  HUEVOS  '),'huevo');expect(normalize('Limón'),'limon');expect(normalize('Salsa de soja'),'sillao');});
  test('Coincidencia total y parcial, y actualización',(){final results=findRecipes(recipes,pantry);expect(results.first.recipe.name,'Tortilla de huevo');expect(results.first.percent,100);expect(results.firstWhere((m)=>m.recipe.name=='Huevos revueltos con tomate').percent,80);final next=findRecipes(recipes,[...pantry,const PantryItem(20,'Tomate')]);expect(next.firstWhere((m)=>m.recipe.name=='Huevos revueltos con tomate').percent,100);});
  test('Prioridad por menos faltantes y filtros',(){final result=findRecipes(recipes,pantry);for(var i=1;i<result.length;i++){expect(result[i-1].missing.length<=result[i].missing.length,isTrue);}expect(findRecipes(recipes,pantry,all:true,category:'Desayuno').length,6);expect(findRecipes(recipes,pantry,all:true,category:'Almuerzo').length,8);expect(findRecipes(recipes,pantry,all:true,category:'Cena').length,6);});
}

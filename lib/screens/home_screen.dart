import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
class HomeScreen extends StatelessWidget {
  final int recipeCount, pantryCount;
  final VoidCallback onPantry,onRecipes,onSearch;
  const HomeScreen({super.key,required this.recipeCount,required this.pantryCount,required this.onPantry,required this.onRecipes,required this.onSearch});
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
    Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFF0D2FF),Color(0xFFD9A6F7)],begin:Alignment.topLeft,end:Alignment.bottomRight),borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Center(child:Image.asset('assets/logo.png',height:145,semanticLabel:'Horno y galleta de ¿Qué cocino?')),
      const SizedBox(height:14),const Text('TU RECETARIO LOCAL',style:TextStyle(fontSize:12,fontWeight:FontWeight.bold,letterSpacing:1.3,color:deep)),const SizedBox(height:8),
      Text('¿Qué cocinamos hoy?',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.bold,color:ink)),const SizedBox(height:10),
      const Text('Descubre qué preparar con los ingredientes que ya tienes en casa. Ahorra tiempo y aprovecha tus alimentos.',style:TextStyle(color:ink)),const SizedBox(height:20),
      FilledButton.icon(onPressed:onPantry,icon:const Icon(Icons.arrow_forward),label:const Text('Comenzar')),
      const SizedBox(height:8),OutlinedButton(onPressed:onRecipes,style:OutlinedButton.styleFrom(backgroundColor:Colors.white),child:const Text('Explorar recetas'))])),
    const SizedBox(height:24),Row(children:[Text('Así de fácil',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.bold)),const Spacer(),Chip(label:Text('$recipeCount recetas'))]),
    _step('01','Registra lo que tienes','Agrega tus ingredientes y actualízalos cuando lo necesites.','Mis ingredientes ($pantryCount)',onPantry),
    _step('02','Encuentra un platillo','Consulta coincidencias y filtra por tipo de comida.','Buscar platillos',onSearch),
    _step('03','¡A cocinar!','Revisa cantidades, faltantes y pasos de preparación.','Ver recetario',onRecipes),
    const SizedBox(height:12),const Center(child:Text('Funciona sin Internet',style:TextStyle(color:muted)))
  ]);
  Widget _step(String number,String title,String body,String action,VoidCallback fn)=>Card(color:Colors.white,margin:const EdgeInsets.only(top:10),child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('PASO $number',style:const TextStyle(color:deep,fontWeight:FontWeight.bold,fontSize:12)),const SizedBox(height:6),Text(title,style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),Text(body,style:const TextStyle(color:muted)),TextButton(onPressed:fn,child:Text('$action →'))])));
}

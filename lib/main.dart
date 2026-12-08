import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'database/local_database.dart';
import 'models/recipe.dart';
import 'screens/home_screen.dart';
import 'screens/pantry_screen.dart';
import 'screens/results_screen.dart';
import 'screens/detail_screen.dart';
import 'theme/app_theme.dart';
void main(){WidgetsFlutterBinding.ensureInitialized();runApp(const QueCocinoApp());}
class QueCocinoApp extends StatelessWidget{
  const QueCocinoApp({super.key});
  @override Widget build(BuildContext context)=>MaterialApp(title:'¿Qué cocino?',debugShowCheckedModeBanner:false,theme:appTheme(),locale:const Locale('es','PE'),supportedLocales:const [Locale('es','PE'),Locale('es')],localizationsDelegates:GlobalMaterialLocalizations.delegates,home:const AppShell());
}
class AppShell extends StatefulWidget{const AppShell({super.key});@override State<AppShell> createState()=>_AppShellState();}
class _AppShellState extends State<AppShell>{
  final db=LocalDatabase();List<Recipe> recipes=[];List<PantryItem> pantry=[];int tab=0;String category='Todos';bool all=false,loading=true;String? failure;
  @override void initState(){super.initState();load();}
  Future<void> load() async{try{final r=await db.recipes();final p=await db.pantry();if(mounted)setState((){recipes=r;pantry=p;loading=false;failure=null;});}catch(_){if(mounted)setState((){loading=false;failure='No se pudo abrir la base de datos local.';});}}
  Future<void> refresh() async{final p=await db.pantry();if(mounted)setState(()=>pantry=p);}
  void search(bool showAll){setState((){tab=2;all=showAll;category='Todos';});}
  void open(Recipe recipe){Navigator.of(context).push(MaterialPageRoute<void>(builder:(ctx)=>DetailScreen(recipe:recipe,pantry:pantry,update:(){Navigator.pop(ctx);setState(()=>tab=1);})));}
  @override Widget build(BuildContext context){return Scaffold(appBar:AppBar(title:Row(children:[Image.asset('assets/logo.png',width:36,height:36),const SizedBox(width:10),const Text('¿Qué cocino?',style:TextStyle(fontWeight:FontWeight.bold))])),body:SafeArea(top:false,child:loading?const Center(child:CircularProgressIndicator()):failure!=null?Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[Text(failure!),FilledButton(onPressed:(){setState(()=>loading=true);load();},child:const Text('Reintentar'))]))):switch(tab){0=>HomeScreen(recipeCount:recipes.length,pantryCount:pantry.length,onPantry:()=>setState(()=>tab=1),onRecipes:()=>search(true),onSearch:()=>search(false)),1=>PantryScreen(pantry:pantry,add:(s)async{await db.add(s);await refresh();},edit:(id,s)async{await db.edit(id,s);await refresh();},remove:(id)async{await db.remove(id);await refresh();},search:()=>search(false)),_=>ResultsScreen(recipes:recipes,pantry:pantry,category:category,all:all,setCategory:(c)=>setState(()=>category=c),setAll:(v)=>setState(()=>all=v),onPantry:()=>setState(()=>tab=1),open:open)}),bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:loading||failure!=null?null:(i)=>setState(()=>tab=i),destinations:const [NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home),label:'Inicio'),NavigationDestination(icon:Icon(Icons.kitchen_outlined),selectedIcon:Icon(Icons.kitchen),label:'Ingredientes'),NavigationDestination(icon:Icon(Icons.restaurant_menu),label:'Platillos')]));}
}

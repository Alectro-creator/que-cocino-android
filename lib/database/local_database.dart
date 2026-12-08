import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/recipe.dart';
import '../services/matching.dart';
class LocalDatabase {
  Database? _db;
  Future<Database> open() async {
    if(_db!=null)return _db!;
    final data=jsonDecode(await rootBundle.loadString('assets/recetas.json')) as List<dynamic>;
    _db=await openDatabase(p.join(await getDatabasesPath(),'que_cocino.db'),version:1,
      onConfigure:(db)=>db.execute('PRAGMA foreign_keys = ON'),
      onCreate:(db,version) async {
        await db.execute('CREATE TABLE platillos (id INTEGER PRIMARY KEY, nombre TEXT NOT NULL, categoria TEXT NOT NULL, imagen TEXT NOT NULL, tiempo INTEGER NOT NULL, porciones INTEGER NOT NULL)');
        await db.execute('CREATE TABLE ingredientes (id INTEGER PRIMARY KEY, id_platillo INTEGER NOT NULL REFERENCES platillos(id) ON DELETE CASCADE, nombre TEXT NOT NULL, cantidad TEXT NOT NULL)');
        await db.execute('CREATE TABLE pasos (id INTEGER PRIMARY KEY, id_platillo INTEGER NOT NULL REFERENCES platillos(id) ON DELETE CASCADE, numero_paso INTEGER NOT NULL, descripcion TEXT NOT NULL, UNIQUE(id_platillo,numero_paso))');
        await db.execute('CREATE TABLE ingredientes_usuario (id INTEGER PRIMARY KEY AUTOINCREMENT, nombre TEXT NOT NULL, normalizado TEXT NOT NULL UNIQUE)');
        final batch=db.batch();
        for(var i=0;i<data.length;i++){
          final r=data[i] as Map<String,dynamic>; final id=i+1;
          batch.insert('platillos',{'id':id,'nombre':r['name'],'categoria':r['cat'],'imagen':r['icon'],'tiempo':r['time'],'porciones':r['serv']});
          for(final v in r['ingredients'] as List){batch.insert('ingredientes',{'id_platillo':id,'nombre':v[0],'cantidad':v[1]});}
          final steps=r['steps'] as List;
          for(var j=0;j<steps.length;j++){batch.insert('pasos',{'id_platillo':id,'numero_paso':j+1,'descripcion':steps[j]});}
        }
        await batch.commit(noResult:true);
      });
    return _db!;
  }
  Future<List<Recipe>> recipes() async {
    final db=await open();
    final rows=await db.query('platillos',orderBy:'id');
    final ingredients=await db.query('ingredientes',orderBy:'id');
    final steps=await db.query('pasos',orderBy:'numero_paso');
    return rows.map((r)=>Recipe(id:r['id'] as int,name:r['nombre'] as String,category:r['categoria'] as String,icon:r['imagen'] as String,minutes:r['tiempo'] as int,servings:r['porciones'] as int,
      ingredients:ingredients.where((i)=>i['id_platillo']==r['id']).map((i)=>Ingredient(i['nombre'] as String,i['cantidad'] as String)).toList(),
      steps:steps.where((i)=>i['id_platillo']==r['id']).map((i)=>i['descripcion'] as String).toList())).toList();
  }
  Future<List<PantryItem>> pantry() async {
    final rows=await (await open()).query('ingredientes_usuario',orderBy:'id');
    return rows.map((r)=>PantryItem(r['id'] as int,r['nombre'] as String)).toList();
  }
  Future<void> add(String value) async {await (await open()).insert('ingredientes_usuario',{'nombre':nice(value),'normalizado':normalize(value)});}
  Future<void> edit(int id,String value) async {await (await open()).update('ingredientes_usuario',{'nombre':nice(value),'normalizado':normalize(value)},where:'id = ?',whereArgs:[id]);}
  Future<void> remove(int id) async {await (await open()).delete('ingredientes_usuario',where:'id = ?',whereArgs:[id]);}
}

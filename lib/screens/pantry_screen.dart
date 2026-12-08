import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/matching.dart';
import '../theme/app_theme.dart';
class PantryScreen extends StatefulWidget {
  final List<PantryItem> pantry;
  final Future<void> Function(String) add;
  final Future<void> Function(int,String) edit;
  final Future<void> Function(int) remove;
  final VoidCallback search;
  const PantryScreen({super.key,required this.pantry,required this.add,required this.edit,required this.remove,required this.search});
  @override State<PantryScreen> createState()=>_PantryScreenState();
}
class _PantryScreenState extends State<PantryScreen>{
  final controller=TextEditingController(); String? error; bool busy=false;
  @override void dispose(){controller.dispose();super.dispose();}
  String? validate(String text,{int? skip})=>validateIngredient(text)??(widget.pantry.any((p)=>p.id!=skip&&normalize(p.name)==normalize(text))?'Este ingrediente ya está registrado.':null);
  Future<void> add() async {
    if(busy)return;final value=controller.text;final e=validate(value);setState(()=>error=e);if(e!=null)return;
    setState(()=>busy=true);try{await widget.add(value);if(!mounted)return;controller.clear();ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Ingrediente agregado')));}catch(_){if(mounted)setState(()=>error='No se pudo guardar el ingrediente.');}finally{if(mounted)setState(()=>busy=false);}
  }
  Future<void> edit(PantryItem item) async {
    var value=item.name;String? issue;
    final result=await showDialog<String>(context:context,builder:(ctx)=>StatefulBuilder(builder:(ctx,refresh)=>AlertDialog(title:const Text('Editar ingrediente'),content:TextFormField(initialValue:item.name,autofocus:true,maxLength:60,decoration:InputDecoration(labelText:'Ingrediente',errorText:issue),onChanged:(v)=>value=v),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Cancelar')),FilledButton(onPressed:(){final e=validate(value,skip:item.id);if(e!=null){refresh(()=>issue=e);return;}Navigator.pop(ctx,value);},child:const Text('Guardar'))])));
    if(result==null||!mounted)return;await perform(()=>widget.edit(item.id,result),'Ingrediente actualizado');
  }
  Future<void> remove(PantryItem item) async {
    final yes=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Eliminar ingrediente'),content:Text('¿Eliminar ${item.name} de tu despensa?'),actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancelar')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),style:FilledButton.styleFrom(backgroundColor:red),child:const Text('Eliminar'))]));
    if(yes==true&&mounted)await perform(()=>widget.remove(item.id),'Ingrediente eliminado');
  }
  Future<void> perform(Future<void> Function() action,String message) async {if(busy)return;setState(()=>busy=true);try{await action();if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));}catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('No se pudo completar la operación.')));}finally{if(mounted)setState(()=>busy=false);}}
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(16),children:[
    Text('Mis ingredientes',style:Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight:FontWeight.bold)),const SizedBox(height:6),const Text('Registra lo que tienes disponible en casa.',style:TextStyle(color:muted)),const SizedBox(height:18),
    TextField(controller:controller,maxLength:60,textInputAction:TextInputAction.done,onSubmitted:(_)=>add(),onChanged:(_){if(error!=null)setState(()=>error=null);},decoration:InputDecoration(labelText:'Añadir ingrediente',hintText:'Ej. Papa',errorText:error,prefixIcon:const Icon(Icons.search))),
    FilledButton.icon(onPressed:busy?null:add,icon:const Icon(Icons.add),label:const Text('Agregar')),const SizedBox(height:20),
    Text('${widget.pantry.length} ${widget.pantry.length==1?'ingrediente registrado':'ingredientes registrados'}',style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold)),const SizedBox(height:10),
    if(widget.pantry.isEmpty)const Card(color:Colors.white,child:Padding(padding:EdgeInsets.all(24),child:Center(child:Text('Tu despensa está vacía. Agrega tu primer ingrediente.',textAlign:TextAlign.center)))),
    ...widget.pantry.map((item)=>Card(color:Colors.white,child:ListTile(leading:const Icon(Icons.circle,color:purple,size:12),title:Text(item.name),trailing:Row(mainAxisSize:MainAxisSize.min,children:[IconButton(tooltip:'Editar ${item.name}',onPressed:busy?null:()=>edit(item),icon:const Icon(Icons.edit_outlined,color:deep)),IconButton(tooltip:'Eliminar ${item.name}',onPressed:busy?null:()=>remove(item),icon:const Icon(Icons.delete_outline,color:red))])))),
    const SizedBox(height:20),FilledButton.icon(onPressed:widget.search,icon:const Icon(Icons.restaurant_menu),label:const Text('Buscar platillos')),
  ]);
}

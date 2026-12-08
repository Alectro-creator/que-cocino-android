import 'package:flutter/material.dart';
const purple=Color(0xFF7B56B5);
const purpleHover=Color(0xFF6D49A3);
const deep=Color(0xFF7331A7);
const background=Color(0xFFFAF5FF);
const lavender=Color(0xFFEADDF1);
const line=Color(0xFFE5D2F2);
const ink=Color(0xFF25152F);
const muted=Color(0xFF66566F);
const green=Color(0xFF28724B);
const red=Color(0xFFD00000);
ThemeData appTheme(){
  final scheme=ColorScheme.fromSeed(seedColor:purple).copyWith(primary:purple,onPrimary:Colors.white,surface:background,onSurface:ink,error:red,secondaryContainer:lavender,onSecondaryContainer:ink);
  return ThemeData(useMaterial3:true,colorScheme:scheme,scaffoldBackgroundColor:background,
    appBarTheme:const AppBarTheme(backgroundColor:background,foregroundColor:ink,centerTitle:false),
    filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(backgroundColor:purple,foregroundColor:Colors.white,minimumSize:const Size(48,48),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12)))),
    outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(foregroundColor:deep,minimumSize:const Size(48,48),side:const BorderSide(color:line),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(12)))),
    inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:const BorderSide(color:line))),
    navigationBarTheme:const NavigationBarThemeData(backgroundColor:Colors.white,indicatorColor:lavender),
    dividerColor:line);
}

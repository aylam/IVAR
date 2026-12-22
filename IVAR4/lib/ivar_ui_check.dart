import 'dart:io';
import 'package:flutter/material.dart';
import 'screens/ivar_screen.dart';
import 'theme/app_theme.dart';
import 'state/fit_state.dart';
Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 FlutterError.onError=(e){print('FAIL $e');exit(1);};
 fit.ivarImported=true;
 runApp(MaterialApp(theme:AppTheme.dark,home:const Scaffold(body:Center(child:SizedBox(width:360,height:640,child:IvarPlans())))));
 await Future.delayed(const Duration(seconds:2));
 print('IVAR plans UI rendered');exit(0);
}

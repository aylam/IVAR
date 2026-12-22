import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'widgets/nutrition_art.dart';
import 'state/fit_state.dart';

Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 FlutterError.onError=(e){ print('FAIL $e');exit(1); };
 Timer.periodic(const Duration(milliseconds:100), (t){ if(t.tick>80)exit(2); });
 final key=GlobalKey();
 runApp(MaterialApp(home:Scaffold(backgroundColor:const Color(0xff212124),body:Center(child:RepaintBoundary(key:key,child:SizedBox(width:420,height:335,child:ColoredBox(color:const Color(0xff212124),child:Wrap(children:[
 const SizedBox(width:105,height:165,child:Center(child:PhotoVessel(animate:false,asset:'assets/img/vessel-shake.webp',level:.72,height:165,top:.407,bottom:.975,curve:.066,liquid:Color(0xffB98F72),texture:'assets/img/shake-texture.webp'))), const SizedBox(width:105,height:165,child:Center(child:PhotoVessel(animate:false,asset:'assets/img/vessel-water.webp',level:.5,height:165,top:.269,bottom:.989,curve:.08,liquid:Color(0xff4FB4F2)))), for(final n in ['peek-protein','peek-shake','peek-water','peek-can','peek-choco','supp-bar'])
 Image.asset('assets/img/$n.webp',width:105,height:165,fit:BoxFit.contain)
 ]))))))));
 await Future.delayed(const Duration(seconds:2));
 print('Rendered');
 final img=await (key.currentContext!.findRenderObject() as RenderRepaintBoundary).toImage(pixelRatio:2);
 File('../build/products44.png').writeAsBytesSync((await img.toByteData(format:ui.ImageByteFormat.png))!.buffer.asUint8List());
 final list=fit.allExercises;
 final sw=Stopwatch()..start();
 for(int i=0;i<10000;i++){final e=list[i%list.length];if(fit.exerciseById(e.id)?.id!=e.id)throw StateError(e.id);}
 print('PASS 8 products 10k indexed lookups ${sw.elapsedMicroseconds} us');
 exit(0);
}



import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'catalog/ivar.dart';
import 'state/fit_state.dart';
import 'screens/ivar_screen.dart';
import 'screens/assistant.dart';
import 'theme/app_theme.dart';
Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 FlutterError.onError=(e){print('FAIL $e');exit(1);};
 try{
 int n=0,sets=0;
 for(int p=0;p<7;p++){
 fit.ivarPlan=p;
 if(nextIvar().id!='ivar-$p-0-0')throw 'wrong focus';
 final List weeks=ivarData['plans'][p];
 for(final (w,week) in weeks.indexed){
 for(int d=0;d<week.length;d++){
 final r=fit.ivarRoutine(p,w,d);
 if(fit.routineSlots(r).length!=week[d][1].length)throw 'Missing slot';
 if(p==0?r.rest.length!=r.exerciseIds.length:r.rest.isNotEmpty)throw 'rest $p';
 for(final s in r.exerciseIds){if(r.plan[s]!.length!=r.sets[s])throw 'Set mismatch';}
 sets+=r.exerciseIds.length;n++;
 }
 }
 }
 if(n!=232||sets!=1496||ivarClips.length!=113)throw 'bad count';
 fit.ivarPlan=0;
 final r=fit.useIvar(nextIvar());
 fit.startRoutine(r);
 if(fit.sessionAltsFor(0).length!=2)throw 'no alts';
 if(r.rest[r.exerciseIds.first]!=300)throw 'incorrect timer';
 final ex=fit.session!.exercises.first;
 print('CHECK $n workouts, $sets exercises, rest, alternatives, focus and ${adviceFor(ex,[])}');
 runApp(MaterialApp(theme:AppTheme.dark,home:Scaffold(body:Center(child:SizedBox(width:360,height:640,child:SingleChildScrollView(child:Column(children:[const IvarTile(),const FocusCard(),const RecoveryMap(),coachPanelDummy()])))))));
 await Future.delayed(const Duration(seconds:2));
 fit.discardSession();
 if(fit.session!=null||fit.sessions.isNotEmpty)throw 'Drop failed';
 print("CHECK dropped workout and home layout PASS");
fit.startRoutine(r);
final live=fit.session!.exercises.first;
for(final x in live.sets){x.done=true;x.weight=60;x.reps=8;}
fit.finishSession();
if(!fit.isSessionComplete||nextIvar().id!="ivar-0-0-1")throw "completion";
runApp(MaterialApp(theme:AppTheme.dark,home:Scaffold(body:Builder(builder:(c)=>SingleChildScrollView(child:liftSummary(c))))));
await Future.delayed(const Duration(milliseconds:400));
fit.saveAndExit();fit.startRoutine(r);
final current=fit.session!.exercises.first;
final last=fit.lastSetsFor(current.id);
final advice=adviceFor(current,last);
print("CHECK progression $advice");
if(last.length!=2||!advice.contains("kg"))throw "wrong progression";
print("CHECK summary, next workout and last sets PASS");exit(0);
 }catch(e,s){print('FAIL $e $s');exit(1);}
}
Widget coachPanelDummy()=>Builder(builder:(c)=>coachPanel(c,fit.session!.exercises.first));


import 'dart:io';
import 'package:flutter/material.dart';
import 'catalog/ivar.dart';
import 'state/fit_state.dart';
void main() {
 WidgetsFlutterBinding.ensureInitialized();
 try{
 int n=0,rows=0;
 for(int p=0;p<7;p++){
 final List weeks=ivarData['plans'][p];
 for(final (w,week) in weeks.indexed){
 for(int d=0;d<week.length;d++){
 final r=fit.ivarRoutine(p,w,d);
 if(fit.routineSlots(r).length!=week[d][1].length)throw 'Missing slot $p $w $d';
 for(final s in r.exerciseIds){if(r.plan[s]!.length!=r.sets[s])throw 'Set mismatch';}
 rows+=r.exerciseIds.length;n++;
 }
 }
 }
 if(n!=232||rows!=1496||ivarClips.length!=113)throw 'bad count';
 print('CHECK $n workouts, $rows exercises');
 final data={'unit':'lb','log':{'1.0.0':{'sets':[{'at':1700000000000,'done':true,'kg':45,'reps':8}]}},'daily.20000':{'foods':[{'values':[100,3,8,6],'name':'Example','qty':100,'slot':'Lunch','unit':'g'}],'water':250,'kg':76}};
 fit.importIvar(data);
 fit.importIvar(data);
 if(fit.sessions.length!=1||fit.sessions.first.exercises.first.sets.first.weight!=45||fit.foodLog.length!=1||fit.waterLog.length!=1||!fit.isLb)throw 'Bad migration';
 final r=fit.useIvar(fit.ivarRoutine(0,0,0));
 fit.startRoutine(r);
 if(fit.session?.exercises.length!=r.exerciseIds.length)throw 'Bad live workout';
 print('CHECK migration, deduplication, nutrition, units, live workout PASS');exit(0);
 }catch(e,s){print('FAIL $e $s');exit(1);}
}

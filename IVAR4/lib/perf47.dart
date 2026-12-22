import 'dart:io';
import 'package:flutter/material.dart';
import 'state/fit_state.dart';
import 'models/workout.dart';
void main(){
 WidgetsFlutterBinding.ensureInitialized();
 fit.pickSided=false;
 for(int i=0;i<500;i++){
 fit.sessions.add(LoggedSession(DateTime(2023,1,1+i),1800,[for(int j=0;j<6;j++)LoggedExercise('e$j','Lift','Chest',[for(int k=0;k<4;k++)LoggedSet(8,i.toDouble())])],deload:i==499));
 }
 for(int round=0;round<4;round++){
 final watch=Stopwatch()..start();
 double sum=0;
 for(int i=0;i<1500;i++){
 sum+=fit.lastSetsFor('e${i%6}').first.weight;
 }
 print('lookup ${watch.elapsedMicroseconds} us sum $sum');
 if(sum!=747000)exit(1);
 }
 fit.sessions.removeLast();
 fit.sessions.removeLast();
 if(fit.lastSetsFor('e0').first.weight!=497)exit(1);
 if(fit.recentHomeSessions.length!=3 || fit.recentHomeSessions.first!=fit.sessions.last || fit.lastWorkingSession('e1')!=fit.sessions.last)exit(1);
 fit.sessions.add(LoggedSession(DateTime(2000),100,[]));
 if(fit.recentHomeSessions.first.exercises.first.sets.first.weight!=497)exit(1);
 if(fit.sessions.first.setCount!=24)exit(1);
 print('PASS history refresh, counts and recent ordering');
 exit(0);
}


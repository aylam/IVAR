const fs=require('fs'),path=require('path'),read=f=>fs.readFileSync(f,'utf8').replaceAll('\r',''),edit=(f,fn)=>fs.writeFileSync(f,fn(read(f)))
const brand='Ivar’s Assistant'
for(const dir of ['app','screens','widgets','l10n']){
 for(const f of fs.readdirSync(dir,{recursive:true})){
 if(!f.endsWith('.dart')&&!f.endsWith('.arb'))continue
 const file=path.join(dir,f),s=read(file)
 if(!s.includes('GymMane'))continue
 const result=s.split('\n').map(line=>{
 if(/InlitX|github\.com|https:|GPL|[Ll]icense|[Cc]opyright|[Ss]erver|GYMMANE_|\.gymmane|Based on/.test(line))return line
 return dir==='l10n'?line.replace(/\bGymMane\b/g,brand):line.replace(/'GymMane(?=[ '])/g,"'"+brand)
 }).join('\n')
 if(result!==s)fs.writeFileSync(file,result)
 }}
edit('screens/onboarding_screen.dart',s=>s.replace(/Text\('Ivar’s Assistant',\s*style: AppTheme.f\((52|44)/g,"Text('Ivar’s Assistant', style: AppTheme.f(35"))
edit('screens/about_screen.dart',s=>s.replace("Text('Ivar’s Assistant',","Text('Ivar’s Assistant',").replace(/(Text\('Ivar’s Assistant',[\s\S]*?letterSpacing: -0\.5\)\),)/,"$1\n                Text('Based on GymMane by InlitX',style:AppTheme.f(12,color:gc.textSecondary)),"))
edit('screens/home_screen.dart',s=>s.replace(/    return RiseScope\(\n      id: 'home',[\s\S]*?\n  }\n\n  Widget _desktop/,`    return SafeArea(bottom:false,child:SingleChildScrollView(
      key:const PageStorageKey('home'),padding:const EdgeInsets.fromLTRB(20,14,20,116),
      child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        _topBar(gc),const SizedBox(height:14),const PlanHeader(),
        if(fit.photoDue)...[const SizedBox(height:14),_photoNudge(gc)],
        ..._homeBlocks(context,gc,routines,recommended),
      ])));
  }

  Widget _desktop`).replace('const Column(children:[IvarTile(),SizedBox(height:14),FocusCard(),SizedBox(height:14),RecoveryMap()])','const PlanHeader()').replace('=> ScrollAway(radius: 22, dim: dim, child: child);','=> child;'))
edit('screens/ivar_screen.dart',s=>s.replace('class IvarTile extends StatelessWidget {',`class PlanHeader extends StatelessWidget {
 const PlanHeader({super.key});
 @override Widget build(BuildContext context)=>ListenableBuilder(listenable:fit,builder:(context,_) {
  final r=nextIvar();
  return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    IvarTile(routine:r), const SizedBox(height:14),FocusCard(routine:r),const SizedBox(height:14),RecoveryMap(),const SizedBox(height:14)
  ]);
 });
}
class IvarTile extends StatelessWidget {
  final Routine? routine;`).replace("import 'assistant.dart';","import 'assistant.dart';\nimport '../models/workout.dart';").replace('const IvarTile({super.key});','const IvarTile({super.key,this.routine});').replace('r = nextIvar();','r = routine??nextIvar();').replace('fit.ivarPlan = n;\n                    fit.persistNow();\n                    fit.notifyListeners();','fit.selectIvarPlan(n);').replace('4.1 · Adapted','4.2 · Adapted').replace('image: ExactAssetImage','gaplessPlayback:true,image: ExactAssetImage'))
edit('screens/assistant.dart',s=>s.replace('const FocusCard({super.key});','final Routine? routine;\n  const FocusCard({super.key,this.routine});').replace('r = nextIvar();','r = routine??nextIvar();').replace("completed ? 'PLAN COMPLETE' : 'TODAY’S FOCUS'",`completed ? 'PLAN COMPLETE' : 'TODAY’S FOCUS   /   \${ivarData["catalog"][fit.ivarPlan][0]}'`))
edit('state/ivar_state.dart',s=>s.replace('extension IvarState on FitState {',`extension IvarState on FitState {
  void selectIvarPlan(int index){
    if(index==ivarPlan||index<0||index>=ivarData['plans'].length)return;
    ivarPlan=index;
    persistNow();
    notifyListeners();
  }`))
const map={108:'PAgTVaK',109:'ila4NZS',110:'Kyd9Rz5',111:'0CXGHya',112:'TFqbd8t',113:'reverse-grip-lat-pulldown',114:'hip-thrust',115:'face-pull',116:'DsgkuIt',117:'RVwzP10',118:'J6Dx1Mu',121:'single-arm-cable-pushdown',122:'leg-extension',123:'C5jncD2',125:'eZyBC3j',126:'single-leg-glute-bridge',127:'aqvSOQE',128:'v1qBec9',129:'neutral-grip-floor-press',131:'stability-ball-hamstring-curl',132:'A6wtbuL',133:'straight-arm-pulldown'}
const dict=Object.fromEntries(Object.entries(map).map(([i,id])=>['ivar'+i,id]))
const catalog=read('catalog/exercise_catalog.dart')
for(const id of Object.values(map)){let b=catalog.split("id: '"+id+"'")[1]?.split('  Exercise(')[0];if(!b||!b.match(/art: '[^']+'/))throw Error(id)}
edit('catalog/ivar.dart',s=>s.replace(/const ivarIds=<String>(\[.*?\]);/,(all,j)=>{const a=JSON.parse(j);for(const [k,v] of Object.entries(map))a[k]=v;return 'const illustratedIds=<String,String>'+JSON.stringify(dict)+';\nconst ivarIds=<String>'+JSON.stringify(a)+';'}))
edit('state/library_state.dart',s=>s.replace('for (final e in kExercises)\n            if (secondaryOverride','for (final e in kExercises) if(!illustratedIds.containsKey(e.id))\n            if (secondaryOverride').replace('Exercise? exerciseById(String id) {','Exercise? exerciseById(String id) {\n    id=illustratedIds[id]??id;'))
edit('widgets/exercise_media.dart',s=>s.replace("import 'package:flutter/cupertino.dart';","import 'package:flutter/cupertino.dart';\nimport 'package:flutter/material.dart' show Icons;").replace('color: Color(0xaa000000), shape: BoxShape.circle','color: Color(0xb5161616), shape: BoxShape.circle,border:Border.fromBorderSide(BorderSide(color:Color(0x99ffffff),width:1.5))').replace('Icon(CupertinoIcons.play_fill, size: 28','Icon(Icons.play_arrow_rounded, size: 32'))


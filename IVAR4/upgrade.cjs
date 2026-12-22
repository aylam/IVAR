const fs=require('fs'),edit=(p,fn)=>{p='lib/'+p+'.dart';fs.writeFileSync(p,fn(fs.readFileSync(p,'utf8').replaceAll('\r','')))}
edit('catalog/ivar',s=>s.replace('"Bodybuilding"','"12weeks"'))
edit('state/ivar_state',s=>s.replace('   r.rest[slot]=','   if(p==0||custom!=null)r.rest[slot]='))
edit('state/fit_state',s=>s.replace("gamification = data['gamify'] as bool? ?? true;",'gamification = false;').replace('gamification = true;', 'gamification = false;').replaceAll(/(\.map\(\(e\) => Routine.fromJson.*?;\n)( +weeklyPlan)/g,`$1    for(final r in routines){
      if(RegExp(r'^ivar-[1-6]-').hasMatch(r.id))r.rest.clear();
      if(r.id.startsWith('ivar-0-'))r.group=r.group.replaceFirst('Bodybuilding','12weeks');
    }
$2`))
edit('state/settings_state',s=>s.replace('bool gamification = true','bool gamification = false'))
edit('state/awards_state',s=>s.replace('gamification = !gamification','gamification = false'))
edit('state/workout_state',s=>s.replace('    final change = _changeRestAfter(exIdx, closing: setIdx);',`    if(s.routineId?.startsWith('ivar-0-')==true){
      final own=routineRest(s.routineId,ex.routineSlot);
      if(own!=null)return own;
    }
    final change = _changeRestAfter(exIdx, closing: setIdx);`))
edit('widgets/profile_avatar',s=>s.replace(/const kDefaultBanner = .*;/,'').replace(/static const defaultPhoto = .*;/,'').replace('child: Image(\n        image: bytes != null ? MemoryImage(bytes) : defaultPhoto,','child: bytes==null?null:Image(\n        image:MemoryImage(bytes),'))
for(const [file,v] of [['profile','bytes'],['settings','banner']])edit('screens/'+file+'_screen',s=>s.replace(/image: DecorationImage\(\s+image: \w+ == null \? kDefaultBanner : MemoryImage/, 'image: '+v+'==null?null:DecorationImage(image:MemoryImage').replace(/GestureDetector\(\s+behavior: HitTestBehavior.opaque,\s+onTap: fit.toggleGamification,[\s\S]*?hint: t.gamificationHint\),\s+\),/,'').replace('(t.gamificationSetting, PhosphorIconsRegular.medal),',''))
edit('l10n/app_localizations_en',s=>s.replace("get altsTitle => 'Backups'","get altsTitle => 'Alternatives'"))
edit('screens/home_screen',s=>"import 'assistant.dart';\n"+s.replace(/            if \(fit.showFocus[\s\S]*?            if \(fit.photoDue\)/,`            const FocusCard(),const SizedBox(height:14),const RecoveryMap(),
            if (fit.photoDue)`).replace('if (hero) add(_cap(_hero(context, gc), 9, radius: 26, from: 0.5, depth: 0.9),','add(const Column(children:[IvarTile(),SizedBox(height:14),FocusCard(),SizedBox(height:14),RecoveryMap()]),'))
edit('screens/ivar_screen',s=>"import 'assistant.dart';\n"+s.replace('IVAR 4.0','Ivar’s Assistant 4.1').replace(/ final p=fit.ivarPlan;[\s\S]*?\n }\n}/,` final p=fit.ivarPlan,r=nextIvar();
 final clip=fit.routineSlots(r).map((s)=>ivarClips[s.ex.id]).whereType<String>().firstOrNull??ivarClips[ivarIds[0]];
 return Material(color:gc.bgRaised,borderRadius:BorderRadius.circular(24),clipBehavior:Clip.antiAlias,child:InkWell(
 onTap:()=>showModalBottomSheet<void>(context:context,isScrollControlled:true,useSafeArea:true,backgroundColor:gc.bg,builder:(_)=>const IvarPlans()),
 child:Stack(children:[
 Positioned.fill(child:Image(image:ExactAssetImage('ivar/$clip.jpg'),fit:BoxFit.cover,alignment:const Alignment(0,-.25))),
 Positioned.fill(child:DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.black26,Colors.black87])))),
 Container(constraints:const BoxConstraints(minHeight:188),padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
 Row(children:[Expanded(child:Text('IVAR   /   TRAINING PLANS',style:AppTheme.f(12,color:Colors.white,weight:FontWeight.w800,letterSpacing:1.4))),const Icon(Icons.expand_more,color:Colors.white)]),
 const SizedBox(height:44),Text(ivarData['catalog'][p][0],style:AppTheme.f(31,color:Colors.white,weight:FontWeight.w800)),
 Text('${ivarData["plans"][p].length} weeks   ·   ${ivarData["plans"][p][0].length} days per week     /     Change plan',style:AppTheme.f(13,color:Colors.white,weight:FontWeight.w600))
 ]))])));
 }
}`))
edit('widgets/exercise_media',s=>"import 'package:url_launcher/url_launcher.dart';\n"+s.replace(/      if\(live\)return _VideoTile[\s\S]*?\n    }/,`      final poster=ClipRRect(borderRadius:BorderRadius.circular(radius),child:SizedBox(height:height,width:double.infinity,child:Stack(fit:StackFit.expand,children:[
       Image(image:ExactAssetImage('ivar/$clip.jpg'),fit:BoxFit.cover,errorBuilder:(_,__,___)=>ColoredBox(color:context.gc.bgRaised2)),
       if(live)const Center(child:DecoratedBox(decoration:BoxDecoration(color:Color(0xaa000000),shape:BoxShape.circle),child:Padding(padding:EdgeInsets.all(12),child:Icon(CupertinoIcons.play_fill,size:28,color:Color(0xffffffff))))),
      ])));
      if(!live)return poster;
      return Semantics(label:'Play ${ex.name}',button:true,child:GestureDetector(behavior:HitTestBehavior.opaque,onTap:() async{
        try{if(await launchUrl(Uri.parse('ivarassist://clip/$clip'),mode:LaunchMode.externalApplication))return;}catch(_){}
        if(context.mounted)showCupertinoDialog<void>(context:context,builder:(c)=>CupertinoAlertDialog(title:const Text('Video unavailable'),content:const Text('Could not open the Android video player.'),actions:[CupertinoDialogAction(onPressed:()=>Navigator.pop(c),child:const Text('Close'))]));
      },child:poster));
    }`))
edit('screens/session_screen',s=>"import 'assistant.dart';\n"+s.replace('        _listStats(gc, s),','        _listStats(gc, s),if(!locked)dropButton(context),').replace('          if (WorkoutNoteStrip.offers(ex.id, slot: ex.routineSlot))','          coachPanel(context,ex),\n          if (WorkoutNoteStrip.offers(ex.id, slot: ex.routineSlot))').replace('        _progressStrip(context, gc, s, locked),','        _progressStrip(context, gc, s, locked),if(!locked)dropButton(context),').replace(/        if \(ex != null && fit\.lastSummaryFor\(ex\.id, fit\.nthInSession\(ex\)\) != null\) \.\.\.\[[\s\S]*?_nextRow\(gc, ex.id\),\n        \],/,'        if(ex!=null)coachPanel(context,ex),').replace('            if (vsLast != null || fit.summaryFirstTime)', '            liftSummary(context),\n            if (vsLast != null || fit.summaryFirstTime)').replaceAll('t.swapShort',"'Alternatives'").replaceAll('t.swapExercise',"'Alternatives'").replace('        Row(children: [\n          Container(\n            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),','        Wrap(runSpacing:6,crossAxisAlignment:WrapCrossAlignment.center,children: [\n          Container(\n            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),').replace(/  final search = TextEditingController\(\);\n  final started = from\.sets[\s\S]*?\nWidget _swapRow/,`  final alts=fit.sessionAltsFor(exIdx);
  showAppSheet<void>(context:context,isScrollControlled:true,backgroundColor:gc.bgRaised,shape:sheetShape(gc),builder:(c)=>SafeArea(child:ListView(shrinkWrap:true,padding:const EdgeInsets.all(20),children:[
    Text('Alternatives',style:AppTheme.f(21,weight:FontWeight.w800,color:gc.text)),
    const SizedBox(height:10),
    if(alts.isEmpty)Text('No alternatives saved for this exercise.',style:AppTheme.f(14,color:gc.textSecondary)),
    if(from.sets.any((x)=>x.done))Text(t.swapKeepsDone,style:AppTheme.f(13,color:gc.textSecondary)),
    for(final ex in alts)_swapRow(c,gc,ex,(){Navigator.pop(c);fit.swapSessionExercise(exIdx,ex.id);})
  ])));
}
Widget _swapRow`))


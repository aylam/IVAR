const fs=require('fs'),edit=(p,f)=>fs.writeFileSync('IVAR4/lib/'+p+'.dart',f(fs.readFileSync('GymMane/lib/'+p+'.dart','utf8')))
edit('state/fit_state',s=>"import '../catalog/ivar.dart';\n"+s.replace("part 'awards_state.dart';","part 'ivar_state.dart';\npart 'awards_state.dart';").replace('  FitState() {','  int ivarPlan=0; bool ivarImported=false;\n  FitState() {').replace("units = data['units']", "ivarPlan=data['ivarPlan']??0;ivarImported=data['ivarImported']==true;\n      units = data['units']").replace("'profile': profile.toJson(),","'ivarPlan':ivarPlan,'ivarImported':ivarImported,\n        'profile': profile.toJson(),").replaceAll("festiveOn = data['festiveOff'] != true;",'festiveOn = false;').replaceAll('festiveOn = true','festiveOn = false').replace("data['blur'] as bool? ?? true","data['blur'] as bool? ?? false").replace("data['calm'] as bool? ?? false","data['calm'] as bool? ?? true"))
edit('state/settings_state',s=>s.replace('bool festiveOn = true','bool festiveOn = false').replace('festiveOn = !festiveOn','festiveOn = false').replace('bool blurOn = true','bool blurOn = false').replace('bool calmMotion = false','bool calmMotion = true'))
edit('state/awards_state',s=>s.replace('bool get festiveSeason => festiveSeasonOf(seasonNow()) != null;', 'bool get festiveSeason => false;'))
edit('screens/home_screen',s=>"import 'ivar_screen.dart';\n"+s.replace('            _topBar(gc),','            _topBar(gc),\n            const SizedBox(height:14),const IvarTile(),'))
edit('widgets/exercise_media',s=>"import '../catalog/ivar.dart';\n"+s.replace('    final path = media.isEmpty',`    final clip=ivarClips[ex.id];
    if(media.isEmpty&&clip!=null){
      if(live)return _VideoTile(key:ValueKey(clip),path:'ivar/$clip.mp4',height:height,radius:radius,short:false);
      return ClipRRect(borderRadius:BorderRadius.circular(radius),child:SizedBox(height:height,width:double.infinity,child:Image(image:ExactAssetImage('ivar/$clip.jpg'),fit:BoxFit.cover)));
    }
    final path = media.isEmpty`).replace('final c = localVideo(widget.path,','final c = widget.path.startsWith("ivar/")?VideoPlayerController.asset(widget.path,videoPlayerOptions:VideoPlayerOptions(mixWithOthers:true)):localVideo(widget.path,'))


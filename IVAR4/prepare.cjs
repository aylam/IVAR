const fs=require('fs'),read=p=>fs.readFileSync(p,'utf8'),write=(p,s)=>fs.writeFileSync('IVAR4/'+p,s)
const d=require('../build/ivar.json'),names=d.all,slug=s=>s.toLowerCase().replace(/[^a-z0-9]+/g,'-').replace(/^-+|-+$/g,'')
const cat=read('GymMane/lib/catalog/exercise_catalog.dart')
const ids=new Map(cat.split('  Exercise(').slice(1).map(s=>[s.match(/name: ['"]([^\n]+)['"],/) [1].toLowerCase(),s.match(/id: '([^']+)'/)[1]]))
const extra=[],clips={},keys=[],vars=[]
for(const [i,n] of [...names,...d.warm].entries()){
 let key=ids.get(n.toLowerCase())
 if(!key){
  const g=Object.keys(d.groups).find(k=>d.groups[k].includes(i))||(/Leg Swing/.test(n)?'Glutes':'Shoulders')
  const m=g==='Core'?'abdomen':g.toLowerCase()
  const e=/DB /.test(n)?'Dumbbell':/Cable|Pulldown|Pressdown/.test(n)?'Cable':/Barbell|High-Bar|Pendlay|Conventional deadlift/.test(n)?'Barbell':/Smith|Machine|Leg Press|Pec Deck|Leg Curl|Leg Extension/.test(n)?'Machine':/Pull-Up|Plank|Dip|Crunch|Push-up/.test(n)?'Bodyweight':'Other'
  key='ivar'+i
  extra.push(`Exercise(id:'${key}',name:${JSON.stringify(n)},primary:'${m}',secondary:[],equipment:'${e}',difficulty:'Intermediate',art:'',steps:${JSON.stringify(d.lib[i]?.n?[d.lib[i].n]:[])},mode:'${n==='Plank'?'time':''}'),`)
 }
 keys.push(key)
 if(i<d.filmed||i>=names.length){
 const f=slug(n)
 if(!fs.existsSync('mobile/assets/clips/'+f+'.mp4'))throw Error(f)
 clips[key]=f
 }
}
if(Object.keys(clips).length!==113||keys.some(x=>!x))throw Error('mapping')
write('lib/catalog/exercise_catalog.dart',cat.replace('kExercises = [','kExercises = [\n'+extra.join('\n')+'\n'))
write('lib/catalog/ivar.dart',`// IVAR training data. Original order preserves legacy log keys.
import 'dart:convert';
const ivarIds=<String>${JSON.stringify(keys)};
const ivarClips=<String,String>${JSON.stringify(clips)};
final ivarData=jsonDecode(r'''${JSON.stringify({catalog:d.catalog,plans:d.plans,alt:d.options,tech:d.tech,rest:d.lib.map(x=>x?.r||'2 min'),warm:keys.slice(names.length)})}''') as Map;
`)
console.log(keys.length,extra.length,Object.keys(clips).length)


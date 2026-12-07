'use strict';
globalThis.shoppingAnswer=function(question,m,index,language){
 const b=m.shopping;if(!b)return '';
 const q=String(question).toLowerCase(),L=LifestyleEngine,W=WardrobeEngine;
 const local=(en,ur,roman)=>language==='Urdu'?ur:language==='Roman Urdu'?roman:en;
 const start=m.calendarDay||L.day(new Date()),season=/summer|garm|گرم/.test(q)?'Summer':/winter|sard|سرد/.test(q)?'Winter':m.seasonal.season;
 const whole=/without buying|no shopping|baghair|bina khareed|بغیر/.test(q),week=/next week|aglay haft|agley haft|agle haft|اگلے ہفت/.test(q);
 const presentation=/presentation|پریزنٹیشن/.test(q)&&/groom|گروم/.test(q);
 const sweater=/sweater|jumper|سویٹر/.test(q)&&/match|saath|sath|ساتھ/.test(q);
 if(week){
  const next=L.add(start,((8-L.wd(start))%7)||7);let id=0;const r=L.rotation(m,index,next,L.add(next,6),()=>String(++id));
  return local('Next week, using your wardrobe','اگلے ہفتے کے لیے آپ کی الماری','Aglay haftay mein aap ki almari se')+'\n'+r.rows.map(e=>e.day+' · '+e.pieces.map(p=>p.name).join(' + ')).concat(r.skipped.map(d=>d.slice(0,10)+' · '+local('No suitable free slot or combination','مناسب وقت یا جوڑا دستیاب نہیں','Munāsib waqt ya jora dastiyab nahin'))).join('\n');
 }
 if(whole||presentation||sweater){
  let locked=[];if(sweater){const white=/white|saf[ae]d|سفید/.test(q),olive=/olive|زیتونی/.test(q);
   const find=(role,target,word)=>index.active.find(g=>g.role===role&&W.canWear(g)&&(word.test(g.name)||g.details.colourKnown&&Math.hypot(...ColourEngine.lab(g.hex).map((x,i)=>x-ColourEngine.lab(ColourEngine.value(target))[i]))<16));
   const top=white&&find('Top','White',/white|safed|سفید/i),bottom=olive&&find('Trousers','Olive green',/olive|زیتونی/i),layer=index.active.filter(g=>g.role==='Layer'&&W.canWear(g)&&/sweater|jumper|knit|سویٹر/i.test(g.details.subcategory+' '+g.name)).find(g=>(!top||W.harmonize(g,top))&&(!bottom||W.harmonize(g,bottom)));
   if(!layer||(white&&!top)||(olive&&!bottom))return local('I could not confirm all the named pieces and a compatible sweater in your wardrobe.','آپ کی الماری میں ان تمام کپڑوں کے ساتھ موزوں سویٹر کی تصدیق نہیں ہوئی۔','Aap ki almari mein in kapron ke saath munasib sweater ki tasdeeq nahin hui.');
   locked=[top,bottom,layer].filter(Boolean).map(g=>g.id);
  }
  const looks=L.outfits(m,index,start,presentation?'Presentation':'University',season,null,locked).slice(0,3);
  let reply=looks.length?looks.map(o=>o.pieces.map(p=>p.name).join(' + ')).join('\n'):local('No complete wearable combination for this activity is recorded.','اس سرگرمی کے لیے مکمل قابل استعمال جوڑا درج نہیں ہے۔','Is activity ke liye poora pehnay ke qabil jora darj nahin hai.');
  if(presentation)reply+=[m.lookChoices?.hair,m.lookChoices?.beard,m.lookChoices?.frames].filter(Boolean).map(v=>' · '+v).join('');
  if(presentation)reply+='\n'+local('Before leaving, check the collar, clean your shoes and allow time for your saved grooming routine.','روانگی سے پہلے کالر اور جوتے دیکھیں اور اپنے گرومنگ معمول کے لیے وقت رکھیں۔','Nikalne se pehle collar aur jootay check karein aur apne grooming routine ke liye waqt rakhein.');
  return reply;
 }
 if(!/budget|buy|pkr|shopping|khareed|kharid|بجٹ|خرید|روپے|long.term useful|دیرپا/.test(q))return '';
 const money=q.replace(/[۰-۹]/g,c=>String(c.charCodeAt(0)-1776)).replace(/[٠-٩]/g,c=>String(c.charCodeAt(0)-1632)).match(/(?:pkr|rs\.?|روپے)\s*([\d,]+)|([\d,]+)\s*(?:pkr|rupees|rupay|روپے)/);
 const f=L.finances(b,start.slice(0,7)),available=[money?Number((money[1]||money[2]).replaceAll(',',''))*100:null,f.available].filter(v=>v!=null),cap=available.length?Math.min(...available):null;
 const ctx=L.scene(m,'University',season),candidates=b.items.filter(L.open).map(i=>({i,a:L.assess(i,m,index,ctx,f)})).concat(L.recommendations(m,index,season));
 const first=candidates.filter(({a})=>!a.close.some(W.canWear)&&a.priority!=='Not recommended at present'&&(cap==null||a.cost==null||a.cost<=cap)).sort((a,b)=>(a.a.cost==null)-(b.a.cost==null)||L.priorities.indexOf(a.a.priority)-L.priorities.indexOf(b.a.priority));
 let left=cap;const selected=[];for(const row of first){if(selected.some(r=>r.i.name===row.i.name)||(left!=null&&row.a.cost!=null&&row.a.cost>left))continue;selected.push(row);if(left!=null&&row.a.cost!=null)left-=row.a.cost;if(selected.length===3)break;}
 const pricing=a=>a.cost==null?local('price unknown','قیمت درج نہیں','qeemat maloom nahin'):L.amount(a.cost)+' · '+local('planning estimate','تخمینہ','andaza');
 let reply=local('Spending limit','خرچ کی حد','Kharch ki had')+' · '+(cap==null?local('unset','درج نہیں','darj nahin'):L.amount(cap))+'\n'+(selected.length?selected.map(({i,a})=>i.name+' · '+pricing(a)+' · '+a.combos.length+' '+local('checked combinations','موزوں جوڑے','munasib joray')).join('\n'):local('Use your current wardrobe. No suitable addition fits the recorded constraints.','موجودہ الماری استعمال کریں۔ درج حدود میں موزوں اضافہ نہیں ملا۔','Apni almari istemal karein. Darj hudood mein koi munasib izafa nahin mila.'));
 if(/202[7-9]|forecast|رجحان/.test(q)){const year=q.match(/202[7-9]/)?.[0];const ev=m.radar?.trends?.flatMap(t=>t.evidence).find(e=>(!year||String(e.year)===year)&&e.url&&RadarEngine.hasSeason(e,season));if(ev)reply+='\n'+[ev.classification,ev.published,ev.url].filter(Boolean).join(' · ');}
 return reply;
};

'use strict';
const test=require('node:test'), A=require('node:assert/strict');
require('../NativeRehearsal/ClassPilotPro/ColourStudio/catalogue.js');
require('../NativeRehearsal/ClassPilotPro/ColourStudio/engine.js');
const C=ColourCatalogue,E=ColourEngine,p={undertone:'',traits:{},styles:['Minimalist']},n={tested:[],favourites:[],weather:'Summer',wardrobe:[]};
test('All catalogue links, groups and twelve complete seasons resolve',()=>{
 A.equal(C.groups.length,9);A.equal(C.seasons.length,12);A.equal(C.colours.length,41);
 for(const c of C.colours){A.equal(E.hex(c.hex),c.hex);c.pairs.forEach(x=>A.ok(C.byName[x]));A.ok(c.garments&&c.occasions&&c.groups.length);}
 for(const s of C.seasons){for(const k of ['primary','secondary','neutral','accent','complement'])s[k].forEach(x=>A.ok(C.byName[x]));A.ok(s.frames&&s.accessories&&s.example&&s.intensity&&s.contrast);}
});
test('sRGB, nearest colour, HSL and adjustment round-trip',()=>{
 for(const c of C.colours){A.equal(E.nearest(c.hex),c);A.equal(E.fromHSL(...E.hsl(c.hex)),c.hex);A.equal(E.adjust(c.hex,0,1),c.hex);}
 A.equal(E.fromHSV(0,1,1),'#FF0000');A.equal(E.fromHSV(120,1,1),'#00FF00');A.equal(E.fromHSV(240,1,.5),'#000080');
 A.equal(E.hex(' abc '),'#AABBCC');A.throws(()=>E.hex('blue'));A.equal(E.hsl('#666666')[1],0);
});
test('Season ranking uses explicit observations independent of ethnicity and tan',()=>{
 A.equal(E.rankSeason({...p,location:'Punjab',complexion:'Tanned'}).evidence,0);
 const r=E.rankSeason({...p,undertone:'Warm',traits:{depth:'Deep',intensity:'Rich',contrast:'High'}});A.equal(r.rank[0].season.name,'Deep Autumn');A.equal(r.evidence,4);
});
test('Confirmed selections and real-life observations personalize ranking',()=>{
 const c=C.byName.Cobalt,rank=E.ranked(C.colours,p,{...n,tested:[c.hex]});A.equal(rank[0],c);
 A.ok(E.reasons(c,{...p,undertone:'Cool'},n).some(r=>r[1].includes('undertone')));
 A.deepEqual(E.ranked(C.colours,p,n),E.ranked(C.colours,{...p,complexion:'Tanned',location:'Punjab'},n));
});
test('Questionnaire handles warm, cool, neutral, mixed and missing evidence',()=>{
 for(const [a,u] of [[['right','left','right'],'Warm'],[['left','right','left'],'Cool'],[['equal','equal','equal'],'Neutral'],[['right','right','unsure'],'Mixed'],[[],'']])A.equal(E.questionnaire(a).undertone,u);
 A.equal(E.questionnaire(['right','left','right']).confidence,'Moderate');
});
test('Local histogram preserves dominant and secondary colours, rejects transparent pixels',()=>{
 const block=(r,g,b,a,n)=>Array(n).fill([r,g,b,a]).flat();
 A.deepEqual(E.extract([...block(9,34,60,255,90),...block(208,180,92,255,30),...block(100,100,100,0,140)]),['#09223C','#D0B45C']);A.throws(()=>E.extract([0,0,0,0]));
});
test('Photo quality gates include neutral reference, filters, exposure and mixed light',()=>{
 const s={skin:'#A87F62',grey:'#999A98',brow:'#413421',eye:'#4B3A29'},q={filtered:false,light:'Indirect daylight'};
 const r=E.photoAnalysis(s,q);A.ok(r.usable);A.equal(r.confidence,'Low');A.ok(!('undertone' in r));
 A.throws(()=>E.photoAnalysis({skin:s.skin},q));A.equal(E.photoAnalysis(s,{...q,filtered:true}).usable,false);
 for(const bad of [{grey:'#0077EE'},{skin:'#FFFFFF'},{grey:'#121212'}])A.equal(E.photoAnalysis({...s,...bad},q).usable,false);
 A.equal(E.photoAnalysis(s,{...q,light:'Mixed lighting'}).usable,false);
});
test('Seven drape presets and independent adjustments',()=>{
 A.equal(C.comparisons.length,7);for(const pair of C.comparisons){const [a,b]=pair.map(E.value);A.notEqual(a,b);A.notEqual(E.adjust(a,-.15,.8),a);A.equal(E.adjust(b,0,1),b);}
});
test('All nine harmonies support eight independently replaceable roles and non-top anchors',()=>{
 A.equal(C.modes.length,9);for(const mode of C.modes){const o=E.outfit('#984930',mode,p,n);A.deepEqual(Object.keys(o.colours),C.roles);A.ok(E.harmonyNotes[mode]);for(const v of Object.values(o.colours))A.equal(v,E.hex(v));
 for(const role of C.roles)A.equal(E.anchoredOutfit('#214F87',role,mode,p,n).colours[role],'#214F87');}
 const x=E.outfit('#984930','Complementary',p,n);A.ok(Math.abs(Math.abs(E.hsl(x.colours.Top)[0]-E.hsl(x.colours.Trousers)[0])-180)<2);
});
test('Ten independent editable seeds, adaptation reuses matching owned clothes',()=>{
 A.equal(C.seeds.length,10);for(let i=0;i<10;i++){const o=E.seed(i,p,n);A.equal(Object.keys(o.colours).length,8);A.equal(o.name,C.seeds[i][0]);}
 const o=E.seed(1,p,n),g={id:'1',role:'Trousers',name:'Owned chinos',hex:o.colours.Trousers},before=JSON.stringify(o);
 const a=E.adaptOutfit(o,p,{...n,wardrobe:[g],weather:'Winter'});A.equal(a.outfit.garments.Trousers,g.name);A.equal(JSON.stringify(o),before);A.ok(a.note.includes(g.name));
});
test('Separate weather rotations and Eastern garment, occasion and fabric combinations',()=>{
 for(const [s,w] of Object.entries(C.weather)){A.ok(w.note.length>30);for(const x of w.names)A.ok(C.byName[x]);for(const item of E.easternItems)for(const event of E.events)for(const style of ['Traditional','Contemporary','Minimalist']){
 const o=E.eastern(item,event,style,s,p,n);A.equal(Object.keys(o.outfit.colours).length,8);A.ok(o.note);if(['Khussa','Peshawari chappal'].includes(item))A.equal(o.outfit.garments.Shoes,item);
 }}
});
test('Seven capsule types respect item counts, budget, user quote and single-use ownership',()=>{
 for(const kind of E.capsuleTypes){const cfg={kind,style:'Minimalist',count:15,preferred:['#9D7663'],budget:2000,quote:1000};
 const owned=[{id:'1',role:'Top',name:'My top',hex:'#9D7663'}],plan=E.capsulePlan(cfg,owned,p,n);
 A.equal(plan.rows.length,15);A.equal(plan.owned,1);A.equal(plan.reserved,2000);A.equal(plan.rows.filter(r=>r.status==='Within estimate').length,2);A.ok(plan.rows.some(r=>r.status==='Defer'));
 A.ok(E.capsulePlan({...cfg,quote:null},[],p,n).rows.every(r=>r.status==='Get quote'));
 A.equal(E.capsulePlan({...cfg,budget:0},[],p,n).reserved,0);}
});

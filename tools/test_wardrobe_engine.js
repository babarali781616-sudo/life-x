'use strict';
const test=require('node:test'),assert=require('node:assert/strict');
for(const name of ['catalogue','engine','seasonalFabrics','rackEngine'])require('../NativeRehearsal/ClassPilotPro/ColourStudio/'+name+'.js');
const W=WardrobeEngine,E=ColourEngine;
const defaults={status:'Available',colourKnown:true,styles:[],occasions:[],seasons:[],tags:[],secondary:[],collections:[],measurements:{},added:'',size:'',fabric:'',fit:''};
const p={body:'Trapezoid',undertone:'Cool',styles:['Minimalist'],bodyMeasures:{chest:92},traits:{}},n={tested:[],favourites:[]},day='2026-06-15';
const c={mode:'University',season:'Summer',temp:30,humidity:70,occasion:'University'},ledger={outfits:[],wears:[],collections:[],retired:[]};
const item=(id,category,subcategory,hex,d={})=>({id,name:id,role:W.role(category,subcategory),hex,details:{...defaults,category,subcategory,...d}});
const top=item('shirt','Tops','Oxford shirt','#FFFFFF'),leg=item('chino','Trousers','Chinos','#A3A27D'),shoe=item('sneaker','Footwear','Sneakers','#FFFFFF'),set=[top,leg,shoe];
const make=(items,l=ledger)=>W.build(items,l,defaults);
test('legacy role mapping, category taxonomy, all nine statuses, 11 positions, 10 briefs',()=>{
 assert.equal(Object.values(W.catalogue).flat().length,48);assert.equal(W.statuses.length,9);assert.equal(W.slots.length,11);assert.equal(W.modes.length,10);
 const ix=make([{id:'old',role:'Layer',name:'Original',hex:'#FFFFFF'}]);assert.equal(ix.by.get('old').details.category,'Winter clothing');assert.equal(ix.items.length,1);
 assert.equal(W.search(ix,{text:'white Original'}).length,1);assert.equal(W.starters.length,5);
});
test('generation uses owned eligible pieces, outfit context, personal preferences and lock',()=>{
 const fav=item('navy','Tops','Polo shirt','#142C4B',{styles:['Minimalist'],fit:'Regular',measurements:{Chest:98},favourite:true});
 const dirty=item('wash','Trousers','Chinos','#888888',{status:'Washing'}),tooHot=item('heat','Tops','Casual shirt','#FFFFFF',{high:20});
 const ix=make([...set,fav,dirty,tooHot]),a=W.generate(ix,c,p,{...n,tested:[fav.hex]},[],day,()=>0);
 assert.equal(a.pieces[0].item,'navy');assert.deepEqual(a.missing,[]);assert.equal(W.factors(a.pieces,ix,c,p,n).length,8);
 const b=W.generate(ix,c,p,n,[{slot:'Shirt or T-shirt',item:'shirt'}],day,()=>0);assert.equal(b.pieces[0].item,'shirt');
 assert.ok(W.conflict(tooHot,c));assert.ok(W.conflict(dirty,c));assert.ok(!W.conflict(top,c));
 for(const status of W.statuses.slice(2)){const shut=make([top,leg,{...shoe,details:{...shoe.details,status}}]);const v=W.generate(shut,c,p,n,[],day);assert.ok(v.missing.includes('Footwear'));assert.ok(!v.pieces.some(i=>i.item===shoe.id));}
 assert.ok(W.score(fav,c,ix,p,n,day)>W.score(top,c,ix,p,n,day));
});
test('full base wins over an incompatible favourite, Shalwar kameez can cover lower position',()=>{
 const red=item('red','Tops','Casual shirt','#FF0000',{favourite:true}),orange=item('orange','Trousers','Chinos','#FF7300');
 const v=W.generate(make([red,top,orange,shoe]),c,p,n,[],day,()=>0);assert.deepEqual(v.missing,[]);assert.equal(v.pieces[0].item,top.id);
 const suit=item('suit','Eastern clothing','Shalwar kameez','#ECE6D7');
 assert.equal(W.generate(make([suit,shoe]),{...c,mode:'Eastern'},p,n,[],day).pieces.length,2);
 const weather=W.generate(make(set),{...c,temp:6,season:'Winter'},p,n,[],day);assert.ok(weather.missing.includes('Jacket or coat'));
});
test('capsules count checked combinations and gaps compare actual companions and duplicates',()=>{
 const ix=make(set);const a=W.capsule(ix,10,c,p,n,day);assert.equal(a.shortfall,7);assert.deepEqual(a.combos,[set.map(g=>g.id)]);
 const empty=W.gaps(make([]),c,defaults);assert.equal(empty.length,7);assert.ok(empty.every(row=>!row.combos.length&&!row.estimate));
 const gap=W.gaps(ix,c,defaults).find(r=>r.g.name==='Navy polo');assert.equal(gap.combos.length,1);assert.deepEqual(new Set(gap.companions),new Set(['chino','sneaker']));
 const beige=item('Beige chino','Trousers','Chinos',E.value('Beige'),{price:2100});const r=W.gaps(make([...set,beige]),c,defaults).find(r=>r.g.name==='Beige chinos');assert.equal(r.priority,'Already covered');assert.equal(r.estimate,2100);
});
test('usage periods, repeated combinations, historic dates, costs and missing values',()=>{
 const items=[{...top,details:{...top.details,price:2400}},leg,shoe],wears=[{day:'2026-05-31',season:'Spring',items:['shirt','chino']},{day:'2026-06-01',season:'Summer',items:['chino','shirt']}];
 const ix=make(items,{...ledger,wears});assert.deepEqual(W.usage(ix,'shirt'),{count:2,last:'2026-06-01'});assert.equal(W.periods(ix,'2026-06').events.length,1);assert.equal(W.periods(ix,'2026').repeat[0][1],2);assert.equal(W.costPerWear(items[0],2),1200);
 assert.equal(W.costPerWear(items[0],0),null);assert.equal(W.costPerWear(leg,1),null);assert.equal(W.stats(ix).spend,2400);
});
test('3,000-item search and selection benchmark, no synthetic ownership',()=>{
 const many=Array.from({length:3000},(_,i)=>({...set[i%3],id:'sample-'+i,name:'Campus '+i}));let t=performance.now();const ix=make(many);const built=performance.now()-t;
 t=performance.now();for(let i=0;i<50;i++)assert.ok(W.search(ix,{text:'Campus 299'}).length);const search=(performance.now()-t)/50;
 t=performance.now();const a=W.generate(ix,c,p,n,[],day,()=>0);const gen=performance.now()-t;assert.equal(a.pieces.length,3);assert.ok(a.pieces.every(p=>ix.by.has(p.item)));
 console.log('3,000 simulated garments (Node, Linux) · index '+built.toFixed(1)+' ms · mean search '+search.toFixed(2)+' ms · generate '+gen.toFixed(1)+' ms');
});

'use strict';
const test=require('node:test'),assert=require('node:assert/strict'),{randomUUID}=require('node:crypto');
for(const n of ['catalogue','engine','seasonalFabrics','rackEngine','stylistEngine'])require('../NativeRehearsal/ClassPilotPro/ColourStudio/'+n+'.js');
const T=StylistEngine,W=WardrobeEngine,id=()=>randomUUID().toUpperCase();
const d={category:'Tops',subcategory:'Casual shirt',colourKnown:true,secondary:[],collections:[],occasions:[],styles:[],seasons:[],tags:[],measurements:{},status:'Available',fit:'',fabric:'',system:'Unspecified'};
const g=(name,role,cat,sub,hex,extra={})=>({id:id(),name,hex,role,details:{...d,category:cat,subcategory:sub,...extra}});
const shirt=g('White shirt','Top','Tops','Oxford shirt','#FFFFFF'),top=g('Navy polo','Top','Tops','Polo shirt','#18284C'),pants=g('Chinos','Trousers','Trousers','Chinos','#B7AA88'),jeans=g('Jeans','Trousers','Trousers','Jeans','#515A64'),shoes=g('Sneakers','Shoes','Footwear','Sneakers','#FFFFFF');
const list=[shirt,top,pants,jeans,shoes],l={wears:[],retired:[],collections:[],outfits:[]};const ix=W.build(list,l,d);
const model={profile:{body:'Trapezoid',face:'Diamond',provisional:true,styles:['Minimalist'],frames:[],traits:{},undertone:''},notebook:{tested:[],favourites:[]},seasonal:{season:'Summer',temperature:30,humidity:70,rain:'Dry',activity:'University',tolerance:'Balanced'},stylist:{preferences:{weights:Object.fromEntries(T.keys.map(k=>[k,3])),learning:true,additions:false,grooming:true},cards:[],feedback:[]},bodyMeasures:{},fitGuidance:'Check shoulder ease.',itemDefaults:d,groom:{selected:{'Hairstyle Studio':'Saved side part'},texture:'Wavy'},lookChoices:{hair:'Crop',beard:'Short beard',frames:'Soft rectangular'}};
const b={...T.brief(model),day:'2026-12-06'},rank=(ix,b,m=model)=>T.rank(ix,b,m,id,()=>.2);
test('multilingual budget, anchor, seasonal follow-up and unknown input',()=>{
 const a=T.interpret('Meri white shirt ke sath kya pehnun?',null,model,ix);assert.equal(a.language,'Roman Urdu');assert.deepEqual(a.b.locks,[shirt.id]);
 const z=T.interpret('سردیوں میں کیا پہنوں؟',a.b,model,ix);assert.equal(z.language,'Urdu');assert.equal(z.b.season,'Winter');assert.deepEqual(z.b.locks,a.b.locks);
 const u=T.interpret('Formal outfit under PKR 5,000',null,model,ix);assert.equal(u.b.cap,5000);assert.equal(u.b.mode,'Formal');
 assert.equal(T.interpret('Tell me about the moon',null,model,ix).known,false);
 const missing=T.interpret('wear my white shirt',null,model,W.build([],l,d));assert.equal(missing.b.anchorMissing,true);
});
test('rank alternatives are distinct, retain multiple locks, exclude dirty items, use live grooming',()=>{
 const dirty={...jeans,details:{...jeans.details,status:'Washing'}},i=W.build([shirt,top,pants,dirty,shoes],l,d);
 const a=rank(i,{...b,locks:[pants.id,shoes.id]});assert.ok(a.length>=2);assert.equal(new Set(a.map(T.signature)).size,a.length);
 for(const c of a){assert.ok([pants,shoes].every(g=>c.pieces.some(p=>p.item===g.id)));assert.ok(!c.pieces.some(p=>p.item===jeans.id));assert.equal(c.factors.length,8);assert.ok(c.grooming.some(x=>x.includes('Saved side part')));assert.deepEqual(c.purchases,[]);}
 const locked=rank(i,{...b,locks:[dirty.id]})[0];assert.deepEqual(locked.pieces,[]);assert.match(locked.uncertainty.join(),/Locked/);
});
test('eight weights, explicit feedback, budget sources and unconfirmed profile',()=>{
 const a=rank(ix,b),m=structuredClone(model);m.stylist.cards=a;m.stylist.feedback=[{id:id(),kind:'Wrong colour',detail:'',card:a[0].id}];assert.ok(T.learned(m).size>0);
 const changed=rank(ix,b,m);assert.ok(changed.some(c=>c.factors[0].value<a[0].factors[0].value));m.stylist.preferences.learning=false;assert.equal(T.learned(m).size,0);
 const onlyColour={...a[0],factors:a[0].factors.map(f=>({...f,weight:f.key==='Colour'?5:0}))};assert.equal(T.score(onlyColour),onlyColour.factors[0].value);
 const shop=rank(ix,{...b,additions:true});assert.ok(shop.some(c=>!c.purchases.length));assert.ok(shop.some(c=>c.purchases.length));assert.ok(shop.flatMap(c=>c.purchases).every(p=>p.minPKR==null&&p.source.includes('No comparable')));assert.ok(a[0].uncertainty.some(x=>x.includes('Undertone')));
});
test('local image outline declines uniform photos and measures contrast without physical units',()=>{
 const a=new Uint8ClampedArray(40*40*4).fill(255);assert.equal(T.outline(a,40,40),null);for(let y=5;y<35;y++)for(let x=9;x<30;x++)a[(y*40+x)*4]=20;
 const edge=T.outline(a,40,40);assert.equal(edge.height,30);assert.equal(edge.width,21);
});
test('bounded ranking on 3,000 synthetic records; no private or remote data',()=>{
 const full=W.build(Array.from({length:3000},(_,i)=>({...list[i%5],id:id()})),l,d),start=performance.now(),r=rank(full,b);
 console.log('Phase 06 3000 items · rank '+(performance.now()-start).toFixed(1)+' ms');assert.ok(r.length>=2);assert.ok(r.every(c=>c.pieces.every(p=>full.by.has(p.item))));
});

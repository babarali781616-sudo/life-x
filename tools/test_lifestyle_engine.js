'use strict';
const test=require('node:test'),assert=require('node:assert/strict');
for(const lib of ['catalogue','engine','seasonalFabrics','rackEngine','radarEngine','lifestyleEngine','shoppingConsult'])require('../NativeRehearsal/ClassPilotPro/ColourStudio/'+lib+'.js');
const L=LifestyleEngine,W=WardrobeEngine;
const defaults={status:'Available',colourKnown:true,styles:[],seasons:[],secondary:[],tags:[],occasions:[],collections:[],care:[],alterations:[],images:[]};
const book=()=>({budgets:[],expenses:[],items:[],listings:[],dismissed:[],rotations:[],entries:[],maintenance:[],products:[],settings:{itemRepeat:1,outfitRepeat:2,laundryDays:7}});
const model=()=>({shopping:book(),profile:{name:'Fixture',body:'Trapezoid',styles:['Minimalist'],traits:{}},seasonal:{season:'Winter',temperature:15,humidity:50},notebook:{tested:[],favourites:[],wardrobe:[]},itemDefaults:defaults,calendarDay:'2026-12-07'});
const search=(arr=[])=>W.build(arr,{wears:[],outfits:[],collections:[],retired:[]},defaults);
const garment=(id,role,sub,extra={})=>({id,name:id,role,hex:'#535854',details:{...defaults,subcategory:sub,...extra}});
const closet=()=>[garment('White Oxford','Top','Oxford shirt'),garment('Olive chinos','Trousers','Chinos'),garment('Derby','Shoes','Formal shoes')];
const proposal={id:'p',name:'Linen shirt',category:'Clothing',subtype:'Linen shirt',role:'Top',hex:'#EEEEDD',fit:'Regular',fabric:'Linen',status:'Planned',season:'Summer',occasion:'University',due:'',target:null};
test('paisa preserves cents, rejects invalid values and separates zero from unknown',()=>{
 assert.equal(L.paisa('000.01'),1);assert.equal(L.paisa('0'),0);assert.equal(L.paisa(''),null);assert.equal(L.paisa('1000000000.00'),100000000000);
 for(const raw of ['1e2','-5','1.111','9999999999','1,000'])assert.throws(()=>L.paisa(raw));
});
test('effective budgets, rollover, spending, season and annual headroom use dated records',()=>{
 const b=book();b.budgets=[{month:'2026-11',limits:{Monthly:10000,Annual:16000,Winter:8000},rollover:true}];
 b.expenses=[{day:'2026-11-20',category:'Clothing',season:'Winter',total:5000},{day:'2026-12-02',category:'Grooming',season:'',total:2500}];
 b.items=[proposal,{...proposal,id:'known',target:4000},{...proposal,id:'x',status:'Wishlist',target:600},{...proposal,id:'other',due:'2027-01-01',target:900}];
 const f=L.finances(b,'2026-12');assert.equal(f.available,8500);assert.equal(f.carry,5000);assert.equal(f.yearLeft,8500);assert.equal(f.remaining,12500);
 assert.equal(f.annual,7500);assert.equal(f.spent,2500);assert.equal(f.planned,4000);assert.equal(f.unpriced,1);assert.equal(f.seasonal.Winter,5000);
 b.budgets.push({month:'2026-12',limits:{Monthly:0},rollover:false});assert.equal(L.finances(b,'2026-12').available,-2500);
 assert.equal(L.finances(book(),'2026-12').available,null);
});
test('comparisons separate stock, shipping, latest quote and alternative products',()=>{
 const b=book(),q=(price,shipping,day='2026-06-01',stock='Available')=>({price,shipping,stock,day});
 const l=(history,comparable=false)=>({item:'p',comparable,history});
 b.listings=[l([q(900,300),q(800,null,'2026-06-04')]),l([q(1,0)],true),l([q(2,0,'2026-06-01','Unavailable')])];
 assert.equal(L.quoted(b,proposal).price,800);assert.match(L.quoted(b,proposal).label,/unknown/);
 b.listings.push(l([q(750,25)]));assert.equal(L.quoted(b,proposal).price,775);
});
test('simulation counts unique wearable core outfits and highlights duplicate holdings',()=>{
 const m=model(),g=closet();g.push(garment('Archived','Trousers','Chinos',{status:'Archived'}),garment('Laundry','Shoes','Sneakers',{status:'Washing'}));
 const ix=search(g),ctx=L.scene(m,'University','Summer');const z=L.simulate(proposal,m,ix,ctx);
 assert.deepEqual(z.combos,[['proposal','Olive chinos','Derby']]);assert.equal(z.companions.length,2);
 m.shopping.budgets=[{month:'2026-12',limits:{Monthly:0},rollover:false}];
 assert.equal(L.assess(proposal,m,ix,ctx,L.finances(m.shopping,'2026-12')).priority,'Not recommended at present');
 assert.equal(L.simulate(proposal,m,search([]),ctx).combos.length,0);
});
test('timetable uses stable event IDs and combines dated gym records with weekly activities',()=>{
 const m=model();m.timetable=[{id:'c',name:'Lab practical',periods:[{id:'p',weekday:2,time:'10:15'}]}];
 m.scheduleActivities=[{id:'g',day:'2026-12-07',time:'',title:'Gym'},{id:'r',weekend:false,time:'14:00',title:'Group meeting'}];
 assert.deepEqual(L.classes(m,'2026-12-07').map(x=>x.id),['c/p','r','g']);assert.equal(L.eventType('Lab practical'),'Practical lab');
 assert.deepEqual(L.classes(m,'2026-12-13'),[]);assert.equal(L.dateSeason(m,'2027-08-05'),'Monsoon');
});
test('rotations respect repeat gaps, recurring care, occupied slots and closed ranges',()=>{
 const m=model(),ix=search(closet());m.shopping.maintenance=[{day:'2026-12-06',interval:2,kind:'Laundry',garment:'Derby',rest:[],done:false}];
 assert.equal(L.outfits(m,ix,'2026-12-08','University').length,0);
 assert.equal(L.outfits(m,ix,'2026-12-09','University').length,1);
 m.shopping.entries=[{day:'2026-12-09',time:'09:00',activity:'Gym',pieces:[]}];let id=0;
 const r=L.rotation(m,ix,'2026-12-07','2026-12-13',()=>String(id++));
 assert.equal(r.rows.length+r.skipped.length,7);assert.ok(r.skipped.some(s=>s.includes('already planned')));assert.ok(!r.rows.some(e=>e.day==='2026-12-08'));
 assert.throws(()=>L.rotation(m,ix,'2027-02-01','2026-12-01',()=>''));assert.throws(()=>L.rotation(m,ix,'2026-12-01','2028-12-01',()=>''));
});
test('reports use recorded wear, actual spend and guard CSV spreadsheet formulas',()=>{
 const m=model(),ix=search(closet());ix.ledger.wears.push({id:'a',day:'2026-12-07',items:['White Oxford']});m.shopping.expenses.push({day:'2026-12-01',total:1005,category:'Grooming',name:'Product'});
 const rows=L.report(m,ix,'2026-12');assert.deepEqual(rows[1],['Recorded spending (PKR)',10.05]);assert.equal(rows.find(r=>r[1]==='White Oxford')[3],1);
 assert.match(L.csv([['=x, "quoted"']]),/"'=x, ""quoted"""/);
});
test('stylist uses the recorded limit, language and wardrobe, while keeping earlier Radar questions available',()=>{
 const m=model(),ix=search(closet());m.shopping.budgets=[{month:'2026-12',limits:{Monthly:500000},rollover:false}];
 assert.match(shoppingAnswer('Mere paas 10,000 PKR hain, kya khareedun?',m,ix,'Roman Urdu'),/Kharch ki had · PKR 5,000/);
 assert.match(shoppingAnswer('خریداری کا بجٹ ۲۰۰۰ روپے ہے',m,ix,'Urdu'),/خرچ کی حد · PKR 2,000/);
 assert.match(shoppingAnswer('Next week using my existing wardrobe',m,ix,'English'),/2026-12-14/);
 assert.match(shoppingAnswer('Mujhe naye kapray khareeday baghair outfits do',m,ix,'Roman Urdu'),/White Oxford/);
 assert.match(shoppingAnswer('University presentation outfit and grooming',m,ix,'English'),/clean your shoes/);
 assert.equal(shoppingAnswer('Which colour forecast for Summer 2027?',m,ix,'English'),'');
});

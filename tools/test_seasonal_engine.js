'use strict';
const test=require('node:test'),assert=require('node:assert/strict'),dir='../NativeRehearsal/ClassPilotPro/ColourStudio/';
for(const name of ['catalogue','engine','seasonalFabrics','seasonalCatalogue','seasonalTemplates','seasonalEngine'])require(dir+name+'.js');
const F=SeasonalEngine,C=ColourCatalogue,p={name:'Babar Ali',body:'Trapezoid',undertone:'Cool',styles:['Minimalist','Modern Eastern'],traits:{}},n={favourites:[],tested:[],wardrobe:[],weather:'Summer'};
const s={temperature:22,humidity:40,wind:5,season:'Spring',activity:'University',setting:'Outdoor',commute:'Car',tolerance:'Balanced',rain:'Dry',airConditioned:false,lifestyle:'University and gym',spending:'Student-friendly',thresholds:[5,12,20,27,35]};
test('all 32 fabric records have complete construction, care, range, price and handling guides',()=>{
 assert.equal(FabricBook.list.length,32);for(const f of FabricBook.list){assert.match(f.gsm,/^\d+–\d+$/);for(const k of ['weave','care','fibre','identify','advantage','limitation','comfort','texture','garments','cost','season','moisture'])assert.ok(f[k]);for(const k of ['air','warmth','dry','recovery','wear'])assert.ok(f[k]>=1&&f[k]<=5);}
});
test('temperature boundaries include 35 in hot, support adjustment and invalid inputs',()=>{
 for(const [v,i] of [[-25,0],[5,1],[12,2],[20,3],[27,4],[35,4],[35.1,5]])assert.equal(F.band(v,s.thresholds),i);
 assert.equal(F.band(26,[4,12,19,25,34]),4);assert.throws(()=>F.band(20,[5,12,20,17,36]));
});
test('humidity, wind, activity, AC, tolerance, rain and commute influence output',()=>{
 const guide=change=>F.conditions({...s,...change});
 assert.ok(guide({temperature:25,humidity:85}).effective>guide({temperature:25}).effective);
 assert.ok(guide({wind:22}).effective<guide({}).effective);
 assert.ok(guide({setting:'Indoor',airConditioned:true}).effective<guide({}).effective);
 assert.ok(guide({temperature:26,activity:'Gym'}).effective>guide({temperature:26}).effective);
 assert.ok(guide({tolerance:'Runs cold'}).effective<guide({}).effective);
 assert.match(guide({rain:'Showers'}).outer,/rain/i);assert.notEqual(guide({commute:'Bus'}).travel,guide({commute:'Cycle'}).travel);
 assert.notEqual(guide({temperature:40}).middle,guide({temperature:1}).middle);
});
test('60 distinct editable templates resolve garments, eight colours, fits and fabrics',()=>{
 const list=CampusLibrary.list;assert.deepEqual(CampusLibrary.groups.map(g=>list.filter(x=>x.group===g).length),[20,15,10,10,5]);assert.equal(new Set(list.map(t=>t.name)).size,60);
 for(const t of list){const o=F.outfit(t,p,n);assert.equal(Object.keys(o.colours).length,8);assert.equal(Object.keys(o.garments).length,8);assert.ok(o.seasonal.fit&&o.seasonal.explanation&&o.seasonal.low<=o.seasonal.high);for(const v of Object.values(o.colours))assert.match(v,/^#[0-9A-F]{6}$/);for(const k of ['Top','Trousers','Layer','Shoes'])assert.ok(o.seasonal.fabrics[k]);}
});
test('condition ranking and shared colour observations alter candidates deterministically',()=>{
 const list=CampusLibrary.list;assert.equal(F.rank(list,p,n,{...s,temperature:37,season:'Summer'})[0].group,'Summer');
 assert.equal(F.rank(list,p,n,{...s,temperature:5,season:'Winter'})[0].group,'Winter');
 const fav=C.byName['Dusty blue'].hex;assert.equal(F.phaseColour(p,{...n,tested:[fav]},'Summer')[0].hex,fav);
});
test('12 collections, every styling group and all Eastern cuts, collars and shoes resolve',()=>{
 assert.equal(FashionCatalogue.collections.length,12);for(const c of FashionCatalogue.collections){assert.ok(FabricBook.byName[c.fabric]);for(const x of c.palette)assert.ok(C.byName[x]);assert.ok(c.budget&&c.fit&&c.mistake&&c.accessory);}
 for(const c of F.cuts)for(const collar of F.collars)for(const shoe of F.feet){const r=F.eastern(c,collar,F.waistcoats[1],shoe,'Weddings','Winter',p,n,'Shorter');assert.equal(r.o.garments.Shoes,shoe);assert.ok(r.collarGuide.includes('low stand'));assert.ok(r.cloth.every(f=>FabricBook.byName[f]));}
});
test('capsules honour budget, quote, ownership, laundry and all six contexts',()=>{
 const wallet={...n,wardrobe:[{id:'a',role:'Top',hex:'#FFFFFF',name:'Owned Oxford'}]};
 const cfg={count:19,preferred:[],style:'Quiet Luxury',budget:3000,quote:1500,laundryDays:4};
 for(const kind of F.capsuleKinds){const r=F.capsule({...cfg,kind},wallet,p,s);assert.equal(r.rows.length,19);assert.equal(r.owned,1);assert.equal(r.allocated,3000);assert.ok(r.rows.some(x=>x.status==='Defer'));assert.equal(new Set(r.rows.map(x=>x.category)).size,3);}
 assert.equal(F.capsule({...cfg,budget:0},wallet,p,s).allocated,0);
 assert.ok(F.capsule({...cfg,quote:null},n,p,s).rows.every(x=>x.status==='Get local quote'));
 const freq=d=>F.capsule({...cfg,laundryDays:d},n,p,s).rows.filter(x=>x.role==='Top').length;assert.ok(freq(14)>freq(2));
});

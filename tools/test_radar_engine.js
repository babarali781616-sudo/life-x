'use strict';
const test=require('node:test'),assert=require('node:assert/strict');
for(const name of ['catalogue','engine','seasonalFabrics','rackEngine','radarEngine'])require('../NativeRehearsal/ClassPilotPro/ColourStudio/'+name+'.js');
const X=RadarEngine,W=WardrobeEngine;
const e={id:'record-1',source:'Test review',url:'https://publisher.example/collection',year:2027,through:2027,season:'Spring/Summer',published:'2026-06-22',shown:'2026-06-21',verified:'2026-12-06',classification:'Emerging Trend',kind:'Runway observation',summary:'Fixture collection.',uncertainty:'Limited sample.'};
const trend={id:'t',title:'Slim trousers',category:'Clothing shape',keyword:'trousers',region:'International',evidence:[e]};
const defs={status:'Available',colourKnown:true,styles:[],occasions:[],seasons:[],tags:[],secondary:[],collections:[]};
const model={profile:{body:'Trapezoid',location:'Gujrat, Punjab',styles:['Minimalist'],traits:{},age:'20'},notebook:{tested:['#FFFFFF'],favourites:[]},radar:{trends:[trend],journal:{preferences:{city:'Gujranwala',weights:Array(11).fill(1)}}},occupation:'University student',budget:'Student-friendly',bodyMeasures:{chest:90},groom:{},seasonal:{}};
const index=items=>W.build(items,{wears:[],retired:[],collections:[]},defs);
const owned=(name,role,id)=>({id,name,role,hex:'#FFFFFF',details:{...defs,category:role==='Top'?'Tops':'Trousers',subcategory:name}});
test('scope belongs to collection or forecast period, independent of article date',()=>{
 assert.ok(X.relevant(e,2027)&&X.hasSeason(e,'Summer'));assert.ok(!X.relevant(e,2026)&&!X.hasSeason(e,'Winter'));
 assert.ok(X.relevant({...e,through:2028},2028));
});
test('publisher independence, dated uncertainty and conflicting directions',()=>{
 const other={...e,id:'b',url:'https://second.example/style'};
 assert.equal(X.status({...trend,evidence:[e,other]},'2026-12-06').confidence,'Corroborated');
 assert.equal(X.status({...trend,evidence:[e,{...other,url:e.url+'b'}]},'2026-12-06').publishers,1);
 const conflict={...trend,evidence:[e,{...other,classification:'Declining Trend'}]};
 assert.equal(X.assessment(conflict,model,index([]),'2026-12-06').label,'Insufficient evidence');
 assert.equal(X.status(trend,'2028-04-20').older,true);
});
test('weights and owned alternatives change results, with no invented ownership',()=>{
 const shirt=owned('Oxford shirt','Top','A'),trousers=owned('Straight trousers','Trousers','B');
 const empty=X.assessment(trend,model,index([]),'2026-12-06'),full=X.assessment(trend,model,index([shirt,trousers]),'2026-12-06');
 assert.equal(empty.owned.length,0);assert.equal(full.label,'Already own a suitable alternative');assert.equal(full.compatible[0].id,'A');
 const change=structuredClone(model);change.radar.journal.preferences.weights=[0,0,0,0,0,0,0,5,0,0,0];
 assert.equal(X.assessment(trend,change,index([shirt,trousers]),'2026-12-06').score,96);
});
test('seasonal plan keeps practical advice distinct from evidence and reserves owned identifiers',()=>{
 const shirt=owned('Oxford shirt','Top','A'),t=owned('Cotton trousers','Trousers','B'),ix=index([shirt,t]);
 const p=X.plan(X.summer[0],'Summer 2027',model,ix);
 assert.deepEqual(p.garments,['A','B']);assert.equal(p.colour,'#FFFFFF');assert.deepEqual(p.evidence,[]);
 const winter=X.plan(X.winter.find(r=>r[1]==='trousers'),'Winter 2027–2028',model,ix);assert.deepEqual(winter.evidence,[]);
 const empty=X.plan(X.summer[3],'Summer 2027',model,index([]));assert.deepEqual(empty.garments,[]);assert.deepEqual(empty.evidence,[e.id]);
});
test('stylist answers cite stored evidence and leave unsupported years empty',()=>{
 assert.match(X.answer('Which emerging trends for 2027?',model,index([])),/record-1.*publisher.example/);
 assert.match(X.answer('Which trends in 2030?',model,index([])),/no matching verified/);
 assert.equal(X.answer('What should I wear today?',model,index([])),'');
});

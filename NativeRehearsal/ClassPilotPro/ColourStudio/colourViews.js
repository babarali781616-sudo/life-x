'use strict';
const unconfirmed='Unconfirmed', temperatures=[['','Unconfirmed'],'Warm','Cool','Neutral','Olive','Mixed'];
const grades=[unconfirmed,'Low','Medium','High'],depths=[unconfirmed,'Light','Medium','Deep'],intensities=[unconfirmed,'Muted','Soft','Clear','Vibrant','Rich'];
function incl(list,v){return v&&!list.some(x=>(Array.isArray(x)?x[0]:x)===v)?[...list,v]:list;}
screen.profile=()=>{
 const p=model.profile,t=p.traits;
 return title(views.profile,'The same local profile supplies STYLE X and LOOKS X Eyewear Studio.')+
 panel(p.name||'Personal details',tags([p.age&&p.age+' years',p.gender,p.location,p.body,p.face+(p.provisional?' · subject to confirmation':'')].filter(Boolean))+actionsRow(btn('Edit personal details','editIdentity')))+
 panel('Complexion & contrast','<div class="fields">'+input('Current complexion','complexion',p.complexion,'text','maxlength="200"')+input('Natural complexion','skinTone',p.skinTone,'text','maxlength="200" placeholder="Not yet confirmed"')+select('Undertone','undertone',incl(temperatures,p.undertone),p.undertone)+input('Temporary tanning / season','tanning',t.tanning)+input('Hair colour','hair',t.hair)+input('Eye colour','eyes',t.eyes)+select('Colour depth','depth',depths,t.depth)+select('Facial contrast','contrast',grades,t.contrast)+select('Hair / eyebrow contrast','browContrast',grades,t.browContrast)+select('Eye contrast','eyeContrast',grades,t.eyeContrast)+select('Colour intensity','intensity',intensities,t.intensity)+select('Confidence','confidence',incl([unconfirmed,'Low','Moderate','High'],t.confidence),t.confidence)+'</div><h3>Preferred styles</h3><div class="checks">'+p.choices.map(x=>'<label><input type="checkbox" name="style" value="'+esc(x)+'" '+(p.styles.includes(x)?'checked':'')+'> '+esc(x)+'</label>').join('')+'</div>'+input('Observation notes','evidence',t.evidence,'text','maxlength="500"')+'<small>Last analysis · '+esc(t.method)+' · '+esc(t.confidence)+'</small>'+actionsRow(btn('Save shared profile','saveManual','','primary'),btn('Compare undertones','go','analysis')))+
 panel('Local data',note('The profile JSON includes identity and colour observations. The LOOKS X backup includes the colour notebook and saved private photos. Clearing the profile also updates LOOKS X.')+actionsRow(btn('Export profile','profileExport'),btn('Restore profile…','profileRestore'),btn('Clear colour profile…','eraseTraits')));
};
actions.saveManual=()=>saveProfile(v=>{
 const before=[v.undertone,v.skinTone,...['depth','contrast','browContrast','eyeContrast','intensity','confidence','evidence'].map(k=>v.traits[k])];
 ['complexion','skinTone','undertone'].forEach(k=>v[k]=val(k));
 ['hair','eyes','tanning','depth','contrast','browContrast','eyeContrast','intensity','confidence','evidence'].forEach(k=>v.traits[k]=val(k));
 const after=[v.undertone,v.skinTone,...['depth','contrast','browContrast','eyeContrast','intensity','confidence','evidence'].map(k=>v.traits[k])];
 if(JSON.stringify(before)!==JSON.stringify(after))v.traits.method='Manual';
 v.styles=[...document.querySelectorAll('input[name=style]:checked')].map(el=>el.value);
}).then(()=>inform('Shared profile saved.'));
screen.analysis=()=>{
 const q=E.questionnaire(ui.answers),ready=ui.answers.length===5&&E.drapeQs.every((_,i)=>!!ui.answers[i]);
 return title(views.analysis,'Choose comparisons in consistent light. You can review and correct every estimate in your profile.')+
 panel('Guided comparison',E.drapeQs.map((q,i)=>'<div class="tile"><div class="pair">'+q.pair.map(x=>'<span style="background:'+E.value(x)+'"></span>').join('')+'</div>'+select(q.prompt,'q'+i,[['','Choose…'],['left',q.pair[0]],['right',q.pair[1]],['equal','Both equally'],['unsure','Unsure']],ui.answers[i]||'',true)+'</div>').join('')+(ready?note((q.undertone||unconfirmed)+' · '+q.confidence+' confidence. '+q.evidence)+btn('Apply reviewed comparison','applyQuiz','','primary'):'<small>Complete all five comparisons to review the estimate. Olive can be selected manually.</small>'))+
 panel('Local photograph analysis',note('Use indirect daylight, switch off filters and include a neutral grey reference in the same light. Click a cheek, then the reference. Hair, brow and eye samples are optional. This estimate is private and temporary.')+actionsRow(btn('Choose local photo…','pickAnalysis'),btn('Manual profile','go','profile'))+
 (ui.analysisImage?'<div class="fields">'+select('Lighting','light',['Indirect daylight','Mixed lighting','Artificial lighting'],ui.light,true)+select('Camera filter','filtered',[['off','Off'],['on','Applied or unsure']],ui.filtered?'on':'off',true)+select('Next sample','sample',[['skin','Cheek'],['grey','Neutral grey reference'],['hair','Hair'],['brow','Eyebrow'],['eye','Iris']],ui.sample,true)+'</div><img alt="Click to sample the selected area" class="samples" id="analysisPhoto" src="'+esc(ui.analysisImage)+'">'+actionsRow(...Object.entries(ui.samples).map(([k,x])=>'<span>'+dot(x)+esc(k)+'</span>'))+actionsRow(btn('Estimate depth & contrast','estimatePhoto'),btn('Discard analysis photo','dropAnalysis')):'')+
 (ui.photoResult?note(ui.photoResult.why+(ui.photoResult.usable?' Depth '+ui.photoResult.depth+' · facial contrast '+ui.photoResult.contrast+' · low confidence.':''))+(ui.photoResult.usable?photoComparisons()+btn('Apply reviewed estimate','applyPhoto'):''):''));
};
actions.applyQuiz=async()=>{const q=E.questionnaire(ui.answers);await saveProfile(v=>{if(q.undertone)v.undertone=q.undertone;Object.assign(v.traits,{method:'Guided comparison',confidence:q.confidence,evidence:q.evidence});for(const k of ['intensity','depth'])if(q[k]!==unconfirmed)v.traits[k]=q[k];});inform('Comparison evidence saved.');};
actions.pickAnalysis=async()=>{const src=await pick('analysis');if(src){ui.analysisImage=src;ui.photoVotes=[];ui.photoPair=0;ui.samples={};ui.sample='skin';ui.photoResult=null;render();}};
actions.dropAnalysis=()=>{ui.analysisImage='';ui.photoVotes=[];ui.photoPair=0;ui.samples={};ui.photoResult=null;render();};
actions.estimatePhoto=()=>{ui.photoResult=E.photoAnalysis(ui.samples,ui);render();};
function photoComparisons(){
 const questions=E.drapeQs.slice(0,3),i=ui.photoPair||0,pair=questions[i].pair;
 const complete=questions.every((_,j)=>!!ui.photoVotes[j]),estimate=E.questionnaire(ui.photoVotes);
 return '<h3>Optional photo-assisted undertone comparison</h3><p>Compare the same photograph against three cloth pairs. Your choices supply the temperature evidence.</p>'+
   select('Compare near the face','photoPair',questions.map((q,j)=>[String(j),q.pair.join(' / ')]),String(i),true)+
   '<div class="drapes">'+pair.map(name=>'<div><div class="portrait" style="--drape:'+E.value(name)+'"><img alt="Same photograph with '+esc(name)+' drape" src="'+esc(ui.analysisImage)+'"><div class="cloth" style="--c:'+E.value(name)+'"></div></div><small>'+esc(name)+'</small></div>').join('')+'</div>'+
   select('Which do you prefer?','photoVote',[['','Choose…'],['left',pair[0]],['right',pair[1]],['equal','Both equally'],['unsure','Unsure']],ui.photoVotes[i]||'',true)+
   note(complete?'Photo-assisted undertone: '+(estimate.undertone||'Unconfirmed')+' · low confidence. '+estimate.evidence:ui.photoVotes.filter(Boolean).length+' of 3 pairs reviewed. You can apply depth and contrast separately.');
}
changes.photoPair=v=>{ui.photoPair=+v;render();};
changes.photoVote=v=>{ui.photoVotes[ui.photoPair||0]=v;render();};
actions.applyPhoto=async()=>{
 const r=ui.photoResult;if(!r?.usable)return;
 const complete=[0,1,2].every(i=>!!ui.photoVotes[i]), q=E.questionnaire(ui.photoVotes);
 await saveProfile(v=>{
   for(const k of ['depth','contrast','browContrast','eyeContrast'])if(r[k]!==unconfirmed)v.traits[k]=r[k];
   if(complete&&q.undertone)v.undertone=q.undertone;
   Object.assign(v.traits,{method:complete?'Local photo and drape comparison':'Local photo estimate',confidence:'Low',evidence:r.why+(complete?' '+q.evidence:'')});
 });
 inform('Reviewed observations saved.');
};
screen.seasons=()=>{
 const p=model.profile,r=E.rankSeason(p);const s=C.seasons.find(s=>s.name===(ui.season||p.traits.season))||r.rank[0].season;
 return title(views.seasons,'Seasonal colour analysis is a styling framework. Use it to compare clothes in your own light.')+
 panel('Your comparison',note(r.confidence+' · '+r.evidence+' of 4 indicators supplied.'+(r.evidence>=2?' Compare '+r.rank.slice(0,2).map(v=>v.season.name).join(' and ')+'.':' Record depth, intensity, undertone and contrast to narrow the comparison.'))+
 '<div class="fields">'+select('Explore all twelve seasons','season',C.seasons.map(x=>x.name),s.name,true)+fact('Saved season',p.traits.season||'Unconfirmed')+'</div>'+actionsRow(btn('Use this season','applySeason',s.name),btn('Clear season','applySeason','')))+
 panel(s.name,tags([s.temp,s.depth+' depth',s.intensity+' intensity',s.contrast+' contrast'])+['primary','secondary','neutral','accent','complement'].map(k=>'<h3>'+({complement:'Complementary colours'}[k]||k[0].toUpperCase()+k.slice(1)+' colours')+'</h3>'+swatches(s[k].map(x=>C.byName[x]))).join('')+fact('Clothing',s.example)+fact('Eyewear',s.frames)+fact('Accessories',s.accessories));
};
actions.applySeason=async name=>{await saveProfile(v=>{v.traits.season=name;});inform(name?'Season saved.':'Season cleared.');};
function weatherFor(c){return Object.entries(C.weather).filter(([,w])=>w.names.includes(c.name)).map(([s])=>s).join(' · ')||'Year-round accent; choose fabric for the weather.';}
screen.palette=()=>{
 const p=model.profile,n=model.notebook,c=C.byName[ui.selected],list=E.ranked(C.colours.filter(x=>x.groups.includes(ui.group)),p,n);
 return title(views.palette,'Compare opaque sRGB swatches, open a colour for garment pairings and collect the shades you want to repeat.')+
 panel('Swatch index',select('Palette group','group',C.groups,ui.group,true)+swatches(list))+
 panel(c.name,'<div class="evaluate">'+strip([c.hex])+'</div><code>'+c.hex+'</code><div class="fields">'+fact('Compatible garments',c.garments)+fact('Occasions',c.occasions)+fact('Seasonal suitability',weatherFor(c))+'</div><h3>Pair it with</h3>'+swatches(c.pairs.map(k=>C.byName[k]))+note(E.reasons(c,p,n).map(r=>r[1]).join(' ')||'Try it in daylight with one of the pairings above.')+
 actionsRow(btn(n.favourites.includes(c.hex)?'Remove favourite':'Save favourite','fav',c.hex),btn(n.tested.includes(c.hex)?'Unmark real-life result':'Works in real life','tested',c.hex),btn(ui.basket.includes(c.hex)?'Remove from palette draft':'Add to palette draft','basket',c.hex),btn('Use in an outfit','anchor',c.hex)))+
 panel('Custom palette',input('Palette name','paletteName',ui.paletteName||'','text','maxlength="150" data-draft="paletteName"')+
 (ui.basket.length?strip(ui.basket):'<p>Collect swatches above or add a custom HEX colour.</p>')+
 '<div class="fields">'+input('Custom HEX','customHex',ui.customHex||'#8CA7B9','text','data-draft="customHex"')+'</div>'+actionsRow(btn('Add custom HEX','customBasket'),btn('Save palette','saveBasket','','primary'),btn('Saved combinations','go','saved')));
};
actions.showColour=name=>{ui.selected=name;if(!C.byName[name].groups.includes(ui.group))ui.group=C.byName[name].groups[0];go('palette');document.querySelectorAll('section.panel')[1]?.scrollIntoView({block:'start'});};
actions.basket=x=>{ui.basket=ui.basket.includes(x)?ui.basket.filter(v=>v!==x):[...ui.basket,x];render();};
actions.customBasket=()=>{const x=E.hex(val('customHex'));if(!ui.basket.includes(x))ui.basket.push(x);render();};
actions.saveBasket=async()=>{if(!ui.basket.length)throw Error('Collect at least one swatch.');await addSet(val('paletteName'),'Custom',ui.basket);ui.basket=[];ui.paletteName='';render();};
const drapeColour=i=>E.adjust(ui.drapeHex[i],ui.brightness[i],ui.intensity[i]);
function drapeCard(i){const x=drapeColour(i);return '<div class="panel"><h3>Comparison '+(i?'B':'A')+'</h3><div class="portrait" style="--drape:'+x+'">'+(ui.drapeImage?'<img alt="Same original portrait" src="'+esc(ui.drapeImage)+'">':'<svg viewBox="0 0 140 150" aria-label="Neutral comparison form"><path fill="#777" d="M9 154q7-34 48-40l3-17q-12-9-12-31 0-31 22-31t22 31q0 22-12 31l3 17q41 6 48 40z"/></svg>')+'<div class="cloth" id="cloth'+i+'" style="--c:'+x+'"></div></div><div class="fields">'+input('Cloth colour','dhex'+i,ui.drapeHex[i],'color','data-change="dhex'+i+'"')+input('Brightness','bright'+i,ui.brightness[i],'range','min="-.4" max=".4" step=".01" data-drape="'+i+'"')+input('Intensity','sat'+i,ui.intensity[i],'range','min="0" max="2" step=".05" data-drape="'+i+'"')+'</div><code id="dlabel'+i+'">'+x+'</code>'+btn(model.notebook.tested.includes(x)?'Unmark real-life result':'Works in real life','testDrape',String(i))+'</div>';}
screen.drape=()=>title(views.drape,'Compare the same portrait under the same conditions. Brightness and intensity adjust the cloth only.')+
 panel('Comparison settings',select('Starting pair','drapePair',C.comparisons.map((a,i)=>[String(i),a.join(' / ')]),String(ui.drapePair),true)+actionsRow(btn('Import portrait…','pickDrape'),...(ui.unsavedPhoto?[btn('Keep portrait locally','keepDrape'),btn('Discard preview','dropDrape')]:[]),...(model.notebook.photoID?[btn('Delete saved portrait','erasePhoto')]:[]),btn(model.notebook.neutral?'Neutral background on':'Use neutral background','neutral')))+
 '<div class="drapes">'+drapeCard(0)+drapeCard(1)+'</div>'+panel('Keep this pair',input('Combination name','drapeName',ui.drapeName||'Draping comparison','text','maxlength="150" data-draft="drapeName"')+btn('Save combination','saveDrape','','primary'));
actions.pickDrape=async()=>{const src=await pick('drape');if(src){ui.drapeImage=src;ui.unsavedPhoto=true;render();}};
actions.keepDrape=async()=>{await native('savePhoto',{rev:model.bookRev});ui.unsavedPhoto=false;await reload(true);inform('Portrait saved locally.');};
actions.dropDrape=async()=>{await native('forgetPreview');ui.drapeImage='';ui.unsavedPhoto=false;ui.photoKey='';await reload(true);};
actions.erasePhoto=async()=>{await native('erasePhoto',{rev:model.bookRev});ui.drapeImage='';ui.unsavedPhoto=false;ui.photoKey='';await reload(true);};
actions.testDrape=i=>toggleHex('tested',drapeColour(+i));
actions.saveDrape=()=>addSet(val('drapeName'),'Draping',[drapeColour(0),drapeColour(1)]);

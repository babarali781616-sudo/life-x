'use strict';
function currentOutfit(){if(!ui.outfit)ui.outfit=E.outfit(ui.anchor,ui.mode,model.profile,model.notebook);return ui.outfit;}
function outfitControls(o){return '<div class="two"><div class="evaluate">'+outfitArt(o)+'</div><div class="column">'+select('Edit one piece','role',C.roles,ui.role,true)+fact(o.garments[ui.role]||ui.role,E.named(o.colours[ui.role]))+'<div class="fields">'+input('Colour picker','rolePicker',o.colours[ui.role],'color','data-change="rolePicker"')+input('Editable HEX','roleHex',o.colours[ui.role])+'</div>'+btn('Replace this colour','replaceRole')+note(E.harmonyNotes[o.harmony]||'Repeat a base colour across two pieces and adjust the contrast of your top and layer.')+'</div></div><div class="fields">'+C.roles.map(k=>'<button data-action="role" data-v="'+k+'">'+dot(o.colours[k])+esc(k)+' <code>'+o.colours[k]+'</code></button>').join('')+'</div>';}
function clash(o){const a=E.hsl(o.colours.Top),b=E.hsl(o.colours.Layer),diff=Math.min(Math.abs(a[0]-b[0]),360-Math.abs(a[0]-b[0]));if(a[1]>.45&&b[1]>.45&&diff>10&&diff<55)return 'The vivid neighbouring hues may compete. Try the quieter pairing below or move one colour to an accessory.';if(Math.abs(a[2]-b[2])<.13)return 'The shirt and layer have similar lightness. Use texture or a lighter neckline if you want more separation.';return 'The shirt and layer have distinct depths. To reduce contrast, choose a mid-tone knit or repeat the shirt colour in an accessory.';}
screen.matcher=()=>{
 const p=model.profile,n=model.notebook,o=currentOutfit();
 const owned=n.wardrobe.filter(g=>g.role!=='Top'&&(!g.details||['Available','Recently worn'].includes(g.details.status))).map(g=>({g,delta:Math.hypot(...E.lab(g.hex).map((v,i)=>v-E.lab(o.colours[g.role])[i]))})).sort((a,b)=>a.delta-b.delta).slice(0,3);
 return title(views.matcher,'Start with a garment colour. Generate eight coordinated roles, then change any single piece.')+
 panel('Starting garment','<div class="fields">'+select('Owned garment','existing',[['','Choose an item…'],...n.wardrobe.map(g=>[g.id,g.name+' · '+g.role])],'',true)+select('Starting piece','anchorRole',C.roles,ui.anchorRole,true)+input('Colour picker','anchorPick',ui.anchor,'color','data-change="anchorPick"')+input('Garment HEX','anchorHex',ui.anchorDraft??ui.anchor,'text','data-draft="anchorDraft"')+select('Harmony','mode',C.modes,ui.mode,true)+'</div>'+actionsRow(btn('Generate outfit','generate','','primary'),btn('Choose garment photo…','pickGarment'))+
 (ui.garmentImage?'<img class="samples" alt="Click garment fabric to extract local colours" id="garmentPhoto" src="'+esc(ui.garmentImage)+'"><small>The initial sample covers the middle half of the image. Click a fabric area to resample.</small>':'')+
 (ui.extracted.length?'<h3>Image colours · dominant first</h3>'+actionsRow(...ui.extracted.map(x=>hexButton(x,'useExtract')),btn('Discard garment photo','dropGarment')):''))+
 panel(o.name,outfitControls(o)+(ui.adaptNote?note(ui.adaptNote):'')+note(clash(o))+'<h3>Compatible with the top</h3>'+actionsRow(...E.compatible(o.colours.Top,p,n).map(c=>hexButton(c.hex,'useRole')))+
 fact('Summer alternative','Cotton or linen · '+E.named(E.compatible(o.colours.Top,p,{...n,weather:'Summer'})[0].hex)+' trousers')+
 fact('Winter alternative','Brushed knit · '+E.named(E.compatible(o.colours.Top,p,{...n,weather:'Winter'})[0].hex)+' layer')+
 (owned.length?'<h3>Use your wardrobe</h3>'+actionsRow(...owned.map(({g})=>btn('Use '+g.name+' · '+g.role,'useOwned',g.id))):'')+
 input('Outfit name','outfitName',ui.outfitName??o.name,'text','maxlength="150" data-draft="outfitName"')+actionsRow(btn('Save outfit','saveOutfit','','primary'),btn('Adapt a copy to my profile','adaptOutfit'),btn('Browse outfit library','go','saved')));
};
function loadOutfit(o,anchorRole='Top'){ui.adaptNote='';ui.anchorRole=anchorRole;ui.outfit=clone(o);ui.outfitName=o.name;ui.role='Top';ui.anchor=o.colours[anchorRole];ui.mode=o.harmony;ui.anchorDraft=ui.anchor;go('matcher');}
actions.generate=()=>{const anchor=E.hex(val('anchorHex'));loadOutfit(E.anchoredOutfit(anchor,ui.anchorRole,ui.mode,model.profile,model.notebook),ui.anchorRole);};
actions.adaptOutfit=()=>{const r=E.adaptOutfit(currentOutfit(),model.profile,model.notebook);loadOutfit(r.outfit);ui.adaptNote=r.note;render();};
actions.role=k=>{ui.role=k;render();};
actions.replaceRole=()=>{currentOutfit().colours[ui.role]=E.hex(val('roleHex'));render();};
actions.useRole=x=>{currentOutfit().colours[ui.role]=E.hex(x);render();};
actions.useOwned=id=>{const g=model.notebook.wardrobe.find(v=>v.id===id);if(g){currentOutfit().colours[g.role]=g.hex;currentOutfit().garments[g.role]=g.name;ui.role=g.role;render();}};
actions.anchor=x=>loadOutfit(E.outfit(x,ui.mode,model.profile,model.notebook));
actions.useExtract=x=>{ui.anchor=x;ui.anchorDraft=x;render();};
actions.pickGarment=async()=>{const src=await pick('garment');if(src){const img=new Image();await new Promise((ok,fail)=>{img.onload=ok;img.onerror=()=>fail(Error('Could not read this photo.'));img.src=src;});ui.extracted=sampleArea(img,.5,.5,.5);ui.garmentImage=src;ui.anchor=ui.extracted[0];ui.anchorDraft=ui.anchor;render();}};
actions.dropGarment=()=>{ui.garmentImage='';ui.extracted=[];render();};
actions.saveOutfit=async()=>{const o=clone(currentOutfit());o.name=val('outfitName');if(!o.name)throw Error('Name the outfit first.');o.id=o.id||uid();await saveBook(n=>{const i=n.outfits.findIndex(x=>x.id===o.id);if(i===-1)n.outfits.push(o);else n.outfits[i]=o;});ui.outfit=o;render();inform('Outfit saved.');};
screen.weather=()=>{
 const n=model.notebook,p=model.profile,s=ui.weather||n.weather,w=C.weather[s],rank=E.ranked(w.names.map(x=>C.byName[x]),p,{...n,weather:s}),saved=n.palettes.filter(x=>x.category===s);
 return title(views.weather,'Plan around heat, humidity and layering in Pakistan. Your natural complexion stays independent of the weather setting.')+
 panel('Pakistan wardrobe rotation',select('Weather','weather',Object.keys(C.weather),s,true)+note(w.note)+swatches(rank)+actionsRow(btn('Use '+s+' recommendations','applyWeather',s),btn('Save '+s+' palette','saveWeather',s),btn('Save favourites for '+s,'saveWeatherFav',s)))+
 panel('Your '+s.toLowerCase()+' palettes',saved.length?saved.map(paletteTile).join(''):'<p>No palette saved for this weather yet.</p>');
};
actions.applyWeather=async s=>{await saveBook(n=>n.weather=s);inform('Weather preference saved.');};
actions.saveWeather=s=>addSet(s+' rotation',s,E.ranked(C.weather[s].names.map(k=>C.byName[k]),model.profile,{...model.notebook,weather:s}).map(c=>c.hex));
actions.saveWeatherFav=s=>{if(!model.notebook.favourites.length)throw Error('Save at least one favourite first.');return addSet(s+' favourites',s,model.notebook.favourites);};
function easternResult(){return E.eastern(ui.eItem,ui.eEvent,ui.eStyle,ui.eWeather,model.profile,model.notebook);}
screen.eastern=()=>{
 const {outfit:o,note:guide}=easternResult();
 return title(views.eastern,'Coordinate a kameez, trousers, waistcoat and footwear for the occasion and fabric.')+
 panel('Build a combination','<div class="fields">'+select('Garment','eItem',E.easternItems,ui.eItem,true)+select('Occasion','eEvent',E.events,ui.eEvent,true)+select('Direction','eStyle',['Traditional','Contemporary','Minimalist'],ui.eStyle,true)+select('Weather','eWeather',Object.keys(C.weather),ui.eWeather,true)+'</div>')+
 panel(o.name,'<div class="two"><div class="study">'+outfitArt(o,false)+'</div><div>'+['Top','Trousers','Layer','Shoes'].map(k=>fact(o.garments[k],E.named(o.colours[k])+' · '+o.colours[k])).join('')+'</div></div>'+note(guide)+btn('Edit this outfit','editEastern','','primary'));
};
actions.editEastern=()=>loadOutfit(easternResult().outfit);
const finishes=['Matte brown','Medium brown','Black','Charcoal','Silver','Gold','Gunmetal','Tortoiseshell'];
const accessoryTypes=['Eyeglasses','Sunglasses','Watches','Belts','Shoes','Bags','Rings','Other accessories'];
const accessoryHints=['Try the rim against your brows in indirect daylight.','Check the frame and lens separately in outdoor light.','Repeat the watch case metal in a buckle or ring.','Echo the shoe leather, varying the texture.','Compare leather against the trouser hem outdoors.','Repeat a quiet shoe or layer colour in the bag.','Try the metal against bare skin in indirect daylight.','Repeat one finish in a cufflink, pin or buckle.'];
screen.accessories=()=>{
 const p=model.profile,n=model.notebook,k=accessoryTypes.indexOf(ui.acc),leather=[3,4,5].includes(k),metal=[2,6,7].includes(k);
 const applicable=leather?['Matte brown','Medium brown','Black','Charcoal']:metal?['Silver','Gold','Gunmetal']:finishes;
 const suggestions=[...new Set([...p.frames.filter(x=>applicable.includes(x)),...applicable])],s=ui.finish||suggestions[0],c=C.byName[s];
 return title(views.accessories,'Use the shared undertone recorded in LOOKS X, then compare the actual finish in daylight.')+
 panel('Finish study',select('Accessory','acc',accessoryTypes,ui.acc,true)+note(accessoryHints[k]+' '+(p.undertone?'Shared undertone · '+p.undertone+'.':'Undertone is unconfirmed. Compare both metals and record your preference.'))+
 '<h3>Suggested order</h3>'+actionsRow(...suggestions.map(x=>btn(x,'finish',x)))+
 select('Explore all finishes','finish',finishes,s,true)+strip([c.hex])+fact(s,c.hex+' · '+c.garments)+fact('Pair with',c.pairs.join(', '))+actionsRow(btn(n.tested.includes(c.hex)?'Unmark real-life result':'Works in real life','tested',c.hex),btn('Open colour details','showColour',s)));
};
actions.finish=x=>{ui.finish=x;render();};
function capsuleCfg(){const c=model.notebook.capsule;return ui.capsuleDraft||c;}
function readCapsule(){const num=id=>val(id)===''?null:Number(val(id));const c={...model.notebook.capsule,kind:val('kind'),style:val('capsuleStyle'),count:Number(val('count')),preferred:val('preferred').split(/[,\s]+/).filter(Boolean).map(E.hex),budget:num('budget'),quote:num('quote')};if(!Number.isInteger(c.count)||c.count<1||c.count>60)throw Error('Choose 1–60 garments.');if([c.budget,c.quote].some(v=>v!=null&&(!Number.isFinite(v)||v<0||v>1e8)))throw Error('Enter a budget or quote between 0 and 100,000,000 PKR.');return c;}
screen.capsule=()=>{
 const n=model.notebook,c=capsuleCfg(),plan=E.capsulePlan(c,n.wardrobe,model.profile,n);
 return title(views.capsule,'Reuse an owned piece before allocating money to a new garment. Enter your own price estimate in PKR.')+
 panel('Plan settings','<div class="fields">'+select('Capsule type','kind',incl(E.capsuleTypes,c.kind),c.kind)+select('Fashion style','capsuleStyle',model.profile.choices,c.style)+input('Garment count','count',c.count,'number','min="1" max="60"')+input('Budget (PKR)','budget',c.budget??'','number','min="0"')+input('Estimate per new item (PKR)','quote',c.quote??'','number','min="0"')+input('Preferred HEX colours (comma separated)','preferred',c.preferred.join(', '))+'</div>'+actionsRow(btn('Save and generate plan','saveCapsule','','primary')))+
 panel('Existing garments','<div class="fields">'+input('Garment name','wardName',ui.wardName||'','text','maxlength="150" data-draft="wardName"')+select('Role','wardRole',C.roles,ui.wardRole||'Top')+input('Garment colour','wardHex',ui.wardHex||E.value('Navy blue'),'color')+'</div>'+btn('Add owned garment','addGarment')+
 n.wardrobe.map(g=>'<div class="lineitem"><span>'+dot(g.hex)+esc(g.name)+' · '+esc(g.role)+'</span>'+(ui.removeCandidate===g.id?actionsRow(note('Removing this shared item also removes its wardrobe photos.'),btn('Confirm removal','deleteGarment',g.id),btn('Keep garment','keepGarment')):btn('Remove','deleteGarment',g.id))+'</div>').join(''))+
 panel('Coordinated plan',tags([plan.owned+' owned',plan.rows.length+' pieces','Estimated allocation · PKR '+plan.reserved.toLocaleString()])+
 plan.rows.map((r,i)=>'<div class="lineitem"><span>'+dot(r.hex)+esc(r.name)+' <code>'+r.hex+'</code></span><span class="tag">'+esc(r.status)+'</span></div>').join('')+note('Repeat the base trousers and shoes across tops. Enter a local price estimate to see which new pieces fit your budget.'));
};
actions.saveCapsule=async()=>{const c=readCapsule();ui.capsuleDraft=null;await saveBook(n=>n.capsule=c);inform('Capsule plan saved.');};
actions.addGarment=async()=>{const g={id:uid(),name:val('wardName'),role:val('wardRole'),hex:E.hex(val('wardHex'))};if(!g.name)throw Error('Enter a garment name.');ui.capsuleDraft=readCapsule();ui.wardName='';await saveBook(n=>n.wardrobe.push(g));inform('Garment added.');};
actions.keepGarment=()=>{ui.removeCandidate='';render();};
actions.deleteGarment=async id=>{ui.capsuleDraft=readCapsule();if(model.notebook.wardrobe.find(g=>g.id===id)?.details&&ui.removeCandidate!==id){ui.removeCandidate=id;render();return;}ui.removeCandidate='';await saveBook(n=>n.wardrobe=n.wardrobe.filter(g=>g.id!==id));};
function paletteTile(p){return '<div class="tile">'+strip(p.colours)+'<strong>'+esc(p.name)+'</strong> <small>'+esc(p.category)+'</small>'+actionsRow(btn('Open swatches','openSet',p.id),btn('Delete','deleteSet',p.id))+'</div>';}
screen.saved=()=>{
 const n=model.notebook;
 return title(views.saved,'Your saved colour sets, editable outfits and the ten starting combinations.')+
 panel('Outfit library','<div class="grid">'+C.seeds.map((s,i)=>'<div class="tile">'+strip(s.slice(1,5).map(E.value))+'<h3>'+esc(s[0])+'</h3>'+btn('Edit starting outfit','seed',String(i))+'</div>').join('')+'</div>')+
 panel('Saved outfits',n.outfits.length?n.outfits.map(o=>'<div class="tile">'+strip(C.roles.map(k=>o.colours[k]))+'<h3>'+esc(o.name)+'</h3>'+actionsRow(btn('Open outfit','openOutfit',o.id),btn('Delete','deleteOutfit',o.id))+'</div>').join(''):'<p>Save an outfit from the matcher to keep your changes.</p>')+
 panel('Palettes & draping pairs',n.palettes.length?n.palettes.map(paletteTile).join(''):'<p>Saved swatches and draping pairs appear here.</p>')+
 panel('Favourites & real-life results','<h3>Favourites</h3>'+actionsRow(...n.favourites.map(x=>'<span>'+hexButton(x,'anchor')+btn('Remove','fav',x)+'</span>'))+(n.favourites.length?'':'<small>No favourites saved.</small>')+'<h3>Works in real life</h3>'+actionsRow(...n.tested.map(x=>'<span>'+hexButton(x,'anchor')+btn('Unmark','tested',x)+'</span>'))+(n.tested.length?'':'<small>No results marked yet.</small>'))+
 panel('Notebook backup',note('Export and restore use the existing LOOKS X SQLite backup, including all LOOKS X notes, colour records and kept photos. Profile observations travel in the separate STYLE X profile JSON.')+actionsRow(btn('Export LOOKS X backup…','bookExport'),btn('Restore LOOKS X backup…','bookRestore'),btn('Delete colour notebook…','eraseNotebook'),btn('Profile backup','go','profile')));
};
actions.seed=i=>loadOutfit(E.seed(+i,model.profile,model.notebook));
actions.openOutfit=id=>loadOutfit(model.notebook.outfits.find(o=>o.id===id));
actions.deleteOutfit=id=>saveBook(n=>n.outfits=n.outfits.filter(o=>o.id!==id));
actions.deleteSet=id=>saveBook(n=>n.palettes=n.palettes.filter(o=>o.id!==id));
actions.openSet=id=>{const set=model.notebook.palettes.find(p=>p.id===id);ui.paletteName=set.name+' copy';ui.basket=[...set.colours];go('palette');document.querySelectorAll('section.panel')[2]?.scrollIntoView();};

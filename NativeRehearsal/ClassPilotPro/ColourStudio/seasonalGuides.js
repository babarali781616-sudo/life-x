'use strict';
screen.plan=()=>{
 const n=book(),c=n.capsule,plan=F.capsule(c,n,pers(),prefs()),types=[...new Set([...F.capsuleKinds,c.kind])];
 return intro(rooms.plan,'Plan a practical rotation around clothes you already own, your laundry schedule and a budget in PKR.')+
 panel('Capsule settings',inside(select('Wardrobe','planKind',types,c.kind),select('Preferred style','planStyle',pers().choices,c.style),input('Garments','planCount',c.count,'number','min="1" max="60"'),input('Days between washes','laundry',c.laundryDays??4,'number','min="1" max="21"'),input('Budget (PKR)','planBudget',c.budget??'','number','min="0"'),input('Your estimate per new piece (PKR)','planQuote',c.quote??'','number','min="0"'),input('Preferred colours (HEX, comma separated)','planPalette',c.preferred.join(', ')))+note('The estimate is yours. Unpriced pieces need a local quote. A zero budget defers new purchases with a positive estimated cost.')+actionsRow(btn('Save and generate capsule','savePlan','','primary'),jump('Manage shared owned garments','capsule'))) +
 panel('Rotation and purchase categories','<div class="sku">'+st('Owned pieces reused',plan.owned)+st('Estimated allocation','PKR '+plan.allocated.toLocaleString())+st('Possible top + trouser pairings',plan.combinations)+'</div>'+
 plan.rows.map(r=>'<div class="lineitem"><span>'+dot(r.hex)+esc(r.name)+' · '+esc(r.role)+' <code>'+r.hex+'</code></span>'+tags([r.category,r.status])+'</div>').join('')+
 note('Start with essential pieces. Optional pieces increase rotation. Premium additions can wait until a real gap remains. Pairing counts cover the planned pieces before a final fit check.'));
};
actions.savePlan=async()=>{
 const count=readNum('planCount',1,60),days=readNum('laundry',1,21);if(!Number.isInteger(count)||!Number.isInteger(days))throw Error('Use whole garment and laundry counts.');
 const c={kind:val('planKind'),style:val('planStyle'),count,laundryDays:days,budget:val('planBudget')===''?null:readNum('planBudget',0,1e8),quote:val('planQuote')===''?null:readNum('planQuote',0,1e8),preferred:val('planPalette').split(/[,\s]+/).filter(Boolean).map(E.hex)};
 await saveBook(n=>n.capsule=c);inform('Capsule settings saved.');
};
actions.careFor=n=>{sUI.careFabric=n;go('care');};
screen.care=()=>{
 const f=FB.byName[sUI.careFabric],topic=careTopics[sUI.careTopic];
 return intro(rooms.care,'Start with the manufacturer’s care label. Construction, dyes, trims and lining can change the right method.')+
 panel('Hostel care routine',inside(choose('Fabric','careFabric',FB.list.map(f=>f.name),f.name),choose('Task','careTopic',careTopics.map(([k],i)=>[String(i),k]),String(sUI.careTopic)))+'<div class="two"><div class="fabricbig">'+A.swatch(f,true)+'</div><div>'+fact(topic[0],topic[1])+fact(f.name,f.care)+'</div></div>'+note('If the label specifies professional cleaning, follow it. A swatch test helps with a washable piece. Keep shared irons clean and store dry clothes only.')+btn('Open fabric record','openFabric',f.name));
};
changes.careFabric=v=>{sUI.careFabric=v;render();};changes.careTopic=v=>{sUI.careTopic=Number(v);render();};
const lessons4=[
 ['Shirt fit','Set the shoulder seam at the tip and reach forward. Look for ease across the back and a flat placket.','کندھے کی سلائی سرے پر ہو۔ ہاتھ آگے کر کے پشت کی گنجائش اور سامنے کی پٹی دیکھیں۔','A linen shirt pulls across the buttons when seated.','Pin more chest ease','Shorten the sleeves','Extra chest ease relieves the horizontal pull.','Slim / regular shirt'],
 ['Trouser fit','Sit before choosing the rise. Pin the taper and hem over the footwear you wear to class.','بیٹھ کر کمر کی اونچائی دیکھیں۔ جوتے پہن کر پائنچا اور لمبائی پن کریں۔','Chinos fit standing but dig into the waist during a lecture.','Recheck rise and waistband seated','Narrow the ankle','The seated test checks the part that binds.','Straight / tapered trousers'],
 ['Fabric quality','Look for stable yarns, suitable opacity and recovery at a cuff. Check the fibre label and a hidden seam.','دھاگے، شفافیت، کف کی واپسی اور لیبل دیکھیں۔ اندرونی سلائی بھی چیک کریں۔','You want a pale summer kurta.','Check one layer in daylight','Choose the heaviest roll','Opacity and airflow both matter for a single-layer kurta.','Lawn'],
 ['Garment construction','Inspect the side seams, buttonholes, lining and pattern alignment. Pull gently at a pocket opening.','اندرونی سلائی، بٹن کے کاج اور جیب دیکھیں۔ سلائی پر ہلکا کھنچاؤ دے کر جانچیں۔','A checked shirt pocket looks crooked.','Inspect grain and stitch alignment','Choose a larger collar','Aligned pattern and secure pocket corners show careful assembly.','Flannel'],
 ['Colour coordination','Repeat one neutral and use one accent. Try the top near your face in daylight.','ایک سادہ رنگ دہرائیں، ایک نمایاں رنگ رکھیں۔ قمیص چہرے کے پاس دن کی روشنی میں دیکھیں۔','A deep teal shirt is your anchor.','Try stone trousers and brown shoes','Add three vivid accents','The quiet base leaves attention on the shirt.','palette'],
 ['Winter layering','Start thin, add one insulating layer and choose the outer layer for wind or rain. Test your reach.','پہلی تہہ ہلکی، درمیانی گرم اور باہر کی تہہ موسم کے مطابق رکھیں۔ بازو آگے کر کے دیکھیں۔','You walk to a warm lecture hall on a cold morning.','Use a removable cardigan','Double every heavy layer','A removable middle layer handles the change indoors.','Fitted / relaxed sweater'],
 ['Eastern and Western pieces','Repeat one colour between a straight kurta and modern shoes. Keep hems clear and collars simple.','کرتے اور جوتوں میں ایک رنگ دہرائیں۔ دامن اور کالر سادہ رکھیں۔','Pair a short sage kurta with sneakers.','Try straight cream trousers','Stack several ornate layers','A quiet trouser line balances the contemporary footwear.','Short / long kameez'],
 ['Dressing for proportions','Compare garment lengths on the same outline. Pin the hem on your body before making changes.','ایک ہی خاکے پر مختلف لمبائی دیکھیں۔ اصل لباس پہن کر دامن پن کریں۔','A jacket feels too long over a long shirt.','Compare both hems at the fitting','Assume a size from height','The trial shows where each layer ends on you.','Short / long jacket'],
 ['Student-budget shopping','List owned pieces and laundry frequency first. Get the real local quote and identify at least two outfits for a new piece.','پہلے موجود لباس اور دھلائی کا وقفہ لکھیں۔ قیمت معلوم کریں اور نئی چیز کے دو جوڑ بنائیں۔','A second blazer would use most of the budget.','Compare it with the owned blazer first','Treat it as an essential purchase','An existing layer may cover the same presentation outfits.','plan']
];
screen.lessons=()=>{
 const l=lessons4[sUI.lesson],f=FB.byName[l[7]],comp=A.comparisons[l[7]],art=f?'<div class="fabricbig">'+A.swatch(f,true)+'</div>':comp?'<div class="drapes">'+A.shape(comp[0],comp[1],comp[2],false,'#839581')+A.shape(comp[0],comp[3],comp[4],false,'#9B8971')+'</div>':shareArt(F.outfit(CL.list[l[7]==='plan'?1:17],pers(),book()));
 return intro(rooms.lessons,'Use each visual comparison to make one practical fitting or shopping decision.')+
 panel('Learning notebook',choose('Lesson','sLesson',lessons4.map((l,i)=>[String(i),l[0]]),String(sUI.lesson))+art+note(l[1])+'<p class="urdu" dir="rtl" lang="ur">'+esc(l[2])+'</p><h3>'+esc(l[3])+'</h3>'+actionsRow(btn(l[4],'lessonAnswer','a'),btn(l[5],'lessonAnswer','b'))+(sUI.answer?note(sUI.answer==='a'?l[6]:'Try the other comparison. '+l[6]):'')+
 (f?btn('Inspect the weave','openFabric',f.name):comp?btn('Try adjustable silhouettes','studyShape',l[7]):jump('Open related tool',l[7])));
};
changes.sLesson=v=>{sUI.lesson=Number(v);sUI.answer='';render();};actions.lessonAnswer=v=>{sUI.answer=v;render();};actions.studyShape=k=>{sUI.shape=k;sUI.dimensions=null;go('shapes');};

'use strict';
globalThis.CampusLibrary=(()=>{
 // Top and trouser finishes are fixed starting swatches. A user can adapt or replace each piece.
 const groups={
 Summer:[
 'Linen shirt|White|Lightweight chinos|Olive green|White sneakers',
 'Piqué polo|Navy blue|Straight trousers|Beige|Loafers',
 'Cotton poplin shirt|Cream|Pleated trousers|Chocolate brown|Loafers',
 'Piqué polo|Black|Cotton trousers|Stone grey|Minimalist sneakers',
 'Casual button-down shirt|Sage green|Lightweight chinos|Cream|White sneakers',
 'Camp collar shirt|Dusty blue|Linen trousers|Off-white|Sandals',
 'Crew-neck T-shirt|White|Pleated trousers|Navy blue|Minimalist sneakers',
 'Short-sleeve shirt|Deep teal|Cotton trousers|Light beige|Loafers',
 'Lightweight striped shirt|Light blue|Straight-fit trousers|Charcoal|Loafers',
 'Henley T-shirt|Ivory|Relaxed trousers|Light olive|Breathable casual shoes',
 'Cuban collar shirt|Beige|Linen trousers|Dark brown|Peshawari chappal',
 'Lightweight Oxford shirt|White|Slim-straight jeans|Dusty blue|White sneakers',
 'Knitted polo|Sage green|Pleated trousers|Stone grey|Suede loafers',
 'Relaxed-fit T-shirt|Charcoal|Cotton trousers|Light beige|Minimalist sneakers',
 'Linen shirt|Dusty blue|Straight trousers|Cream|Brown loafers',
 'Piqué polo|Off-white|Lightweight chinos|Chocolate brown|Loafers',
 'Chambray shirt|Light blue|Relaxed trousers|Olive green|Breathable casual shoes',
 'Athletic-fit T-shirt|Deep teal|Straight-fit trousers|Navy blue|Minimalist sneakers',
 'Seersucker shirt|Muted lavender|Cotton trousers|Stone grey|White sneakers',
 'Camp collar shirt|Rust|Linen trousers|Cream|Sandals'],
 Winter:[
 'Heavyweight Oxford shirt|White|Chinos|Olive green|Loafers|Sleeveless sweater vest|Charcoal',
 'Cotton poplin shirt|White|Chinos|Beige|Loafers|Quarter-zip sweater|Navy blue',
 'Crew-neck T-shirt|Cream|Straight trousers|Charcoal|Minimalist sneakers|Harrington jacket|Chocolate brown',
 'Flannel shirt|Forest green|Straight jeans|Navy blue|Sneakers|Field jacket|Camel',
 'Oxford shirt|Light blue|Dress trousers|Charcoal|Derbies|V-neck sweater|Burgundy',
 'Henley T-shirt|Off-white|Cotton trousers|Dark olive|Sneakers|Denim jacket|Navy blue',
 'Long-sleeve cotton shirt|White|Pleated trousers|Chocolate brown|Loafers|Crew-neck sweater|Deep teal',
 'Mock-neck sweater|Charcoal|Chinos|Light beige|Loafers|Wool-blend coat|Camel',
 'Twill shirt|Dusty blue|Straight trousers|Navy blue|Derbies|Cardigan|Cool grey',
 'Crew-neck T-shirt|Stone grey|Chinos|Dark olive|Sneakers|Lightweight puffer|Navy blue',
 'Knitted polo|Ivory|Dress trousers|Charcoal|Suede loafers|Casual blazer|Dark brown',
 'Cotton poplin shirt|White|Cotton trousers|Dark olive|Loafers|Cable-knit sweater|Cream',
 'Turtleneck|Black|Pleated trousers|Cool grey|Derbies|Single-breasted coat|Charcoal',
 'Corduroy shirt|Camel|Straight jeans|Navy blue|Minimalist sneakers|Bomber jacket|Dark brown',
 'Oxford shirt|Light blue|Chinos|Stone grey|Loafers|Overshirt|Burgundy'],
 Transitional:[
 'Crew-neck T-shirt|White|Versatile chinos|Navy blue|White sneakers|Unlined overshirt|Sage green',
 'Piqué polo|Deep teal|Cotton trousers|Beige|Loafers|Fine cardigan|Navy blue',
 'Oxford shirt|Light blue|Chinos|Chocolate brown|Derbies|Cotton jacket|Camel',
 'Henley T-shirt|Cream|Slim-straight jeans|Navy blue|Breathable casual shoes|Overshirt|Olive green',
 'Camp collar shirt|Dusty blue|Lightweight trousers|Charcoal|Rain-friendly shoes|Ventilated rain shell|Navy blue',
 'Casual button-down shirt|White|Pleated trousers|Light olive|Loafers|Cardigan|Stone grey',
 'Relaxed-fit T-shirt|Off-white|Straight trousers|Black|Minimalist sneakers|Bomber jacket|Dark olive',
 'Chambray shirt|Light blue|Chinos|Cream|Suede loafers|Fine cardigan|Chocolate brown',
 'Piqué polo|Navy blue|Cotton trousers|Stone grey|Rain-friendly shoes|Ventilated rain shell|Forest green',
 'Linen shirt|Ivory|Straight-fit trousers|Olive green|Loafers|Unlined overshirt|Dusty blue'],
 Eastern:[
 'Kameez|Cream|Shalwar|Cream|Peshawari chappal|Traditional waistcoat|Dark brown',
 'Kurta|Sage green|Straight trousers|White|Minimalist sneakers',
 'Band-collar kurta|Dusty blue|Straight trousers|Cream|Khussa',
 'Straight-cut kameez|Navy blue|Shalwar|Navy blue|Formal shoes|Tailored waistcoat|Stone grey',
 'Short kurta|Off-white|Straight trousers|Light olive|Loafers',
 'Long kurta|Forest green|Straight trousers|Ivory|Khussa|Textured waistcoat|Camel',
 'Kameez|Light blue|Shalwar|White|Peshawari chappal',
 'Band-collar kurta|Chocolate brown|Straight trousers|Beige|Loafers|Minimalist waistcoat|Dark brown',
 'Kameez|Maroon|Shalwar|Cream|Khussa|Formal wedding waistcoat|Chocolate brown',
 'Kurta|Charcoal|Straight trousers|Stone grey|Minimalist sneakers|Tailored waistcoat|Black'],
 Presentation:[
 'Formal shirt|White|Dress trousers|Charcoal|Derbies|Tailored blazer|Navy blue',
 'Cotton poplin shirt|Light blue|Dress trousers|Navy blue|Formal shoes|Casual blazer|Cool grey',
 'Oxford shirt|Ivory|Pleated trousers|Dark brown|Loafers|Casual blazer|Camel',
 'Band-collar kurta|Cream|Straight trousers|Cream|Formal shoes|Tailored waistcoat|Charcoal',
 'Formal shirt|White|Dress trousers|Cool grey|Derbies|Single-breasted blazer|Charcoal']
 };
 const items=Object.values(FashionCatalogue.items).flat();
 function fabric(piece,group){
  const hit=items.find(g=>g.name===piece);
  if(hit)return hit.fabric;
  if(/waistcoat/i.test(piece))return /textured|wedding/i.test(piece)?'Wool blend':'Cotton twill';
  if(/kurta|kameez|shalwar/i.test(piece))return group==='Winter'?'Khaddar':'Cotton-linen blend';
  if(/denim|jeans/i.test(piece))return group==='Winter'?'Denim':'Medium-weight denim';
  if(/formal shirt/i.test(piece))return 'Cotton poplin';
  if(/chambray/i.test(piece))return 'Chambray';if(/seersucker/i.test(piece))return 'Seersucker';
  if(/oxford/i.test(piece))return 'Lightweight Oxford cotton';
  if(/dress trousers|blazer|coat/i.test(piece))return 'Wool blend';
  if(/trousers|chinos/i.test(piece))return group==='Summer'?'Lightweight cotton twill':'Cotton twill';
  if(/sneaker|sandals|shoes|derbies|loafer|khussa|chappal/i.test(piece))return /rain/i.test(piece)?'Textured rubber sole':/suede/i.test(piece)?'Suede':/sneaker/i.test(piece)?'Canvas or mesh upper':'Leather upper';
  return 'Medium-weight cotton';
 }
 const weather={Summer:[27,38],Winter:[5,19],Transitional:[15,28],Eastern:[20,32],Presentation:[16,27]};
 const list=Object.entries(groups).flatMap(([group,rows])=>rows.map((row,i)=>{
  const [top,tc,trousers,bc,shoes,layer,lc]=row.split('|'),cold=group==='Winter',formal=group==='Presentation';
  const eastern=group==='Eastern'||/kurta/i.test(top);
  const occasion=formal?(i%2?'Interview':'Presentation'):group==='Eastern'&&i===8?'Wedding':group==='Eastern'&&i===5?'Eid':'University';
  const fit=eastern?'Natural shoulder and seated ease through both side slits.':formal?'Smooth collar, clean trouser crease and a slight break over the shoe.':cold?'Test reach over the planned base. Keep bulk clear of the armhole.':'Float the chest away from skin and allow thigh room when seated.';
  const sc=/white|minimalist/i.test(shoes)?'White':/formal|derbies/i.test(shoes)?'Black':'Medium brown';
  const season=group==='Transitional'?(i===4||i===8?'Monsoon':i%2?'Autumn':'Spring'):cold?'Winter':formal?'Transitional':eastern&&layer?'Transitional':'Summer';
  let range=eastern&&layer?[16,26]:weather[group];
  if(group==='Summer' && /jeans|knitted/i.test(top+' '+trousers))range=[22,30];
  if(group==='Winter' && /coat|puffer/i.test(layer))range=[2,13];
  if(group==='Winter' && /vest|cardigan/i.test(layer))range=[10,20];
  if(season==='Monsoon')range=[23,33];
  return {id:group.toLowerCase()+'-'+(i+1),group,season,occasion,low:range[0],high:range[1],top,tc,trousers,bc,shoes,sc,layer:layer||'Optional light overshirt',lc:lc||'Stone grey',fit,
   explanation:tc+' at the neckline pairs with '+bc.toLowerCase()+' below. '+(layer?'Use the '+layer.toLowerCase()+' as the removable outer piece.':'Keep the base airy and carry a light layer for cooled rooms.'),
   name:tc+' '+top.toLowerCase()+' & '+bc.toLowerCase()+' '+trousers.toLowerCase()};
 }));
 return {list,fabric,groups:Object.keys(groups)};
})();

'use strict';
const FashionArt=(()=>{
 let sequence=0;
 const motifs={
  plain:'<path d="M0 1h14M0 5h14M0 9h14M0 13h14"/><path opacity=".55" d="M2 0v14m4-14v14m4-14v14"/>',
  slub:'<path d="M0 3l14-1M0 8h14M0 12l14 1M3 0v14M10 0l1 14"/><path stroke-width="2.8" d="M2 7h5m4 6h4"/>',
  basket:'<path stroke-width="2.3" d="M0 2h7m0 4h7M0 10h7m0 4h7M3 0v6m7 1v7"/>',
  twill:'<path stroke-width="2" d="m-7 7 14-14M-7 14 14-7M0 14 14 0m-7 21 14-14"/>',
  ripple:'<path stroke-width="3" d="M2-2q5 4 0 8t0 10M10-2q5 4 0 8t0 10"/><path opacity=".4" d="M0 3h14m-14 6h14"/>',
  pique:'<path d="m0 3 4-3 4 3-4 4zm7 7 4-3 4 3-4 4z"/>',
  knit:'<path stroke-width="2" d="m1-2 3 5 3-5M1 4l3 5 3-5m1-4 3 5 3-5m-6 7 3 5 3-5"/>',
  wool:'<path d="m-1 1 6 3 4-3 6 4M0 9l3-2 8 4 5-3M4 1l-2 4m6 3 4-2"/>',
  checks:'<path stroke-width="3" d="M3 0v14M0 3h14"/><path opacity=".6" d="M10 0v14M0 10h14"/>',
  wale:'<path stroke-width="4" d="M2 0v14m7-14v14"/><path opacity=".45" d="M5 0v14m7-14v14"/>',
  nap:'<path d="m1 1 4 2m2 1 5-3M1 6l3 3m4-2 4 3m-12 2 4-1m4 1 4 2"/>',
  herringbone:'<path stroke-width="2" d="m-3 0 7 7 7-7m-14 6 7 7 7-7m-14 6 7 7 7-7"/>',
  cable:'<path stroke-width="2.5" d="M3-4q10 6 2 12t2 12M9-4Q0 2 8 8t-1 12"/>',
  loops:'<path stroke-width="1.5" d="M1 4c0-5 7-5 6 0S0 9 1 4m6 7c0-5 7-5 6 0s-7 5-6 0"/>'
 };
 const colours={Summer:['#b7ba9d','#d6c4a3','#93aaac','#d8c9ab'],Winter:['#7d8986','#978173','#99a293','#9c9394'],Transitional:['#aaa28c','#9bafa3','#a9b6bd','#b8a590']};
 function swatch(f,large=false){
  const id='weave'+(++sequence),index=FabricBook.list.indexOf(f),c=colours[f.season][index%4],tile=large?13:10;
  return '<svg class="woven" viewBox="0 0 220 125" preserveAspectRatio="xMidYMid slice" role="img" aria-label="'+esc(f.name+' illustrated weave')+'"><defs><pattern id="'+id+'" width="'+tile+'" height="'+tile+'" patternUnits="userSpaceOnUse" viewBox="0 0 14 14"><rect width="14" height="14" fill="'+c+'"/><g fill="none" stroke="#354640" opacity=".53">'+motifs[f.weave]+'</g><path d="M0 5h14M6 0v14" stroke="white" stroke-width=".9" opacity=".28"/></pattern></defs><rect width="100%" height="100%" fill="url(#'+id+')"/></svg>';
 }
 const comparisons={
 'Slim / regular shirt':['shirt',94,96,106,98],'Tailored / oversized shirt':['shirt',98,99,119,110],'Short / long shirt':['shirt',102,86,102,115],
 'Straight / tapered trousers':['trousers',105,100,80,100],'Slim-straight / wide leg':['trousers',87,98,119,102],
 'Short / long jacket':['jacket',104,84,106,119],'Fitted / relaxed sweater':['sweater',94,97,117,106],
 'Short / long kameez':['kameez',102,76,103,119],'Narrow / full shalwar':['shalwar',82,100,120,101]};
 function shape(kind,width,length,side,fill){
  const lower=['trousers','shalwar'].includes(kind),x=100,w=width/100,l=length/100;
  const a=(side?18:32)*w,hem=(kind==='kameez'?60:kind==='jacket'?53:46)*w*(side?.48:1),bottom=lower?70+102*l:47+(kind==='kameez'?127:82)*l;
  let d,detail='';
  if(lower){const waist=side?16:28,leg=(kind==='shalwar'?31:18)*w;
   d=side?'M'+(x-waist)+' 68 Q'+(x-a*1.5)+' 110 '+(x-leg*.8)+' '+bottom+' L'+(x+leg*.8)+' '+bottom+' Q'+(x+a*1.2)+' 105 '+(x+waist)+' 68Z':
   'M72 68H128Q'+(143+(w-1)*40)+' 96 '+(111+leg)+' '+bottom+'h-'+(leg*1.4)+'L100 100  '+(89+leg*.15)+' '+bottom+'H'+(89-leg)+'Q'+(55-(w-1)*45)+' 100 72 68Z';
   detail='<path d="M'+(x-waist)+' 74h'+2*waist+'m-'+waist+' 0v17"/>';
  }else{
   d='M'+(x-9)+' 41L'+(x-a)+' 48l-'+(side?7:14)+' 36 13 6 7-22L'+(x-hem*.66)+' '+bottom+'H'+(x+hem*.66)+'L'+(x+a-8)+' 68l7 22 13-6-'+(side?7:14)+'-36L109 41Q100 51 91 41Z';
   detail='<path d="M91 42q9 16 18 0M'+(x-hem*.64)+' '+(bottom-4)+'h'+(hem*1.28)+'"/>'+(kind==='jacket'||kind==='shirt'||kind==='kameez'?'<path d="M100 48v'+(kind==='kameez'?21:bottom-49)+'"/>':'')+(side?'<path d="M99 55q15 21 0 45"/>':'');
  }
  let mannequin='<ellipse cx="100" cy="27" rx="11" ry="14"/><path d="M95 37h10l3 8 13 6 7 48-12 5-5 83h-8l-3-65-5 65h-9l-6-83-9-5 9-48 13-6z"/>';
  if(side){
   mannequin='<path d="M96 13q15-3 16 12l5 7-5 1q0 9-8 9l3 5q13 11 11 24l-4 30 3 31-9 54h-7l3-57-7-15 2 30-8 43h-7l5-50-4-37 5-34 1-24 5-4q-10-9-6-19z"/>';
   if(lower){
    const leg=15*w,seat=kind==='shalwar'?8:3;
    d='M87 69q12 3 24-1l6 21q2 10-5 32l'+(w>1?2:0)+' '+(bottom-121)+'h-'+(leg*1.5)+'l3-'+(bottom-134)+'-7-24q-'+(8*w+seat)+'-12-4-26z';
    detail='<path d="M87 75q13 4 25-1m-7 2q0 9-9 12"/>';
   }else{
    const back=99-15*w,front=103+17*w;
    d='M95 41q5 6 10 2l8 7q8 10 '+(front-112)+' 20l-'+(kind==='sweater'?0:2)+' 17 '+(2*w)+' '+(bottom-88)+'q-18 5-'+(front-back+3)+' 0l4-'+(bottom-79)+'q-2-18 4-30z';
    detail='<path d="M98 49q10 2 11 12l-3 34-10 0-1-36m1 33h10M'+back+' '+(bottom-4)+'q17 4 '+(front-back)+' 0"/>';
    if(kind==='kameez')detail+='<path d="M97 '+(bottom-2)+'v-19"/>';
   }
  }
  return '<svg class="shape" role="img" aria-label="'+esc((side?'Side':'Front')+' '+kind+' silhouette')+'" viewBox="0 0 200 208"><g stroke="#a3aaa1" stroke-dasharray="2 4"><path d="M24 68h152M24 119h152M24 176h152"/></g><g fill="#abb2a8">'+mannequin+'</g><path fill="'+E.hex(fill)+'" stroke="#47574c" stroke-width="1.5" stroke-linejoin="round" d="'+d+'"/><g fill="none" stroke="#516052" stroke-width="1.3">'+detail+'</g></svg>';
 }
 function flatlay(o){
  const g=o.garments,c=o.colours,top=g.Top||'',layer=g.Layer||'',shoe=g.Shoes||'';
  const east=/kurta|kameez|traditional regular|tailored fit|contemporary minimalist/i.test(top);
  const formal=/oxford|poplin|shirt|kameez|kurta/i.test(top),polo=/polo|henley/i.test(top),tee=/tee|t-shirt|polo|short.sleeve|camp collar/i.test(top),vest=/vest|waistcoat/i.test(layer),coat=/coat|blazer/i.test(layer)&&!vest;
  const hem=east?157:tee?107:118,pants=/shalwar|relaxed|wide/i.test(g.Trousers)?23:15;
  const piece=(role,d)=>'<path fill="'+E.hex(c[role])+'" stroke="#435046" stroke-width="1.5" stroke-linejoin="round" d="'+d+'"><title>'+esc(g[role]||role)+'</title></path>';
  const seams=d=>'<path d="'+d+'" fill="none" stroke="#555d52" stroke-width="1.3" opacity=".82"/>';
  const topShape='M40 25l18-9q8 7 16 0l18 9 '+(tee?'13 22-15 8-6-12':'14 61-12 4-11-40')+' 2 '+(hem-(tee?44:48))+'q-21 4-43 0l2-'+(hem-(tee?44:48))+' '+(tee?'-6 12-15-8z':'-10 40-12-4z');
  let collar=formal?seams('m57 17 9 12 9-12m-9 12v'+(east?'21':String(hem-37))):polo?seams('m57 17 8 9 10-9m-10 9v12'):seams('M56 19q10 12 20 0');
  if(east)collar+=seams('m43 '+(hem-3)+' 2-15m39 15-2-15');
  const layerShape=vest?'M125 26l16-8 9 14 11-14 13 7q-9 18 0 28v46l-18 5-7-8-6 8-20-5V52q9-13 2-26z':
   'M124 26l16-8 13 3 12-3 16 7 17 57-13 6-13-39 2 '+(coat?'82':'55')+'h-48l2-'+(coat?'83':'56')+'-10 39-13-5z';
  const sneakers=/sneaker|trainer|casual|rain/i.test(shoe);
  return '<svg viewBox="0 0 350 202" role="img" aria-label="'+esc(o.name+' garment flat lay')+'">'+piece('Top',topShape)+collar+
   piece('Layer',layerShape)+seams(vest?'m141 21 9 19 11-19m-11 20v51m-20-26h11m16 0h12':'m140 20 11 18 11-18m-11 18v62m-19-39h10m17 0h10')+
   piece('Trousers','M216 18h52l3 60-2 80h-'+pants+'l-8-80-7 80h-'+pants+'l-1-83z')+seams('M216 24h52m-27 0v14m-17-12-8 9m45-9 7 8')+
   piece('Shoes','M112 152q5-5 12 0l10 10 18 7q5 6-1 9l-41-3q-6-6 2-23z M159 148q6-5 12 0l9 10 19 7q6 6-1 9l-40-3q-6-7 1-23z')+
   seams(sneakers?'m112 172 39 4m9-8 38 4m-75-15 7 0m-4 4h7m37-10h7m-4 4h7':/khussa|chappal/i.test(shoe)?'m114 155 18 13m-4-12-11 12m44-16 18 13m-4-12-11 12':'m114 158q9 5 16 1m31-4q10 5 16 1')+
   piece('Bag','M289 122l4-8q0-19 12-20 13 0 14 20l5 6 3 47-41-1z M299 114h14q-1-14-8-14-6 0-6 14z')+
   piece('Belt','M211 173l55-1v7h-55z')+
   piece('Watch','M299 23h9l1 12q8 7 0 15l-1 13h-9l-1-13q-8-8 0-15z')+
   piece('Glasses','M37 172q10-4 20-1l4 2 4-2q10-3 22 0l-2 8q-3 7-13 4l-6-8h-8l-4 8q-12 5-16-6z')+'</svg>';
 }
 return {swatch,shape,comparisons,flatlay};
})();

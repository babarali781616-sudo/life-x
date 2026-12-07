'use strict';
globalThis.GarmentProcessing=(()=>{
 const worker=typeof document==='undefined';
 function canvas(w,h){if(worker)return new OffscreenCanvas(w,h);const c=document.createElement('canvas');c.width=w;c.height=h;return c;}
 async function decode(file){
  if(typeof createImageBitmap==='function'){try{return await createImageBitmap(file,{imageOrientation:'from-image'});}catch(e){if(worker)throw e;}}
  const url=URL.createObjectURL(file);try{const img=new Image();img.src=url;await img.decode();return img;}finally{URL.revokeObjectURL(url);}
 }
 function removeBackdrop(ctx,w,h){
  const im=ctx.getImageData(0,0,w,h),a=im.data,bg=[0,0,0],corners=[0,w-1,(h-1)*w,w*h-1];
  for(let j=0;j<3;j++){const v=corners.map(k=>a[4*k+j]).sort((a,b)=>a-b);bg[j]=(v[1]+v[2])/2;}
  const seen=new Uint8Array(w*h),queue=new Int32Array(w*h);let lo=0,hi=0;
  function test(k){if(seen[k])return;seen[k]=1;const i=k*4;if(Math.max(...bg.map((v,j)=>Math.abs(a[i+j]-v)))>31)return;queue[hi++]=k;}
  for(let x=0;x<w;x++){test(x);test((h-1)*w+x);}for(let y=1;y<h-1;y++){test(y*w);test(y*w+w-1);}
  while(lo<hi){const k=queue[lo++],x=k%w;if(x)test(k-1);if(x<w-1)test(k+1);if(k>=w)test(k-w);if(k<w*(h-1))test(k+w);}
  if(hi<.025*w*h||hi>.88*w*h)return false;
  for(let k=0;k<hi;k++){const i=4*queue[k];a[i]=232;a[i+1]=232;a[i+2]=222;}ctx.putImageData(im,0,0);return true;
 }
 function samples(ctx,w,h){
  const c=canvas(48,48),g=c.getContext('2d');g.drawImage(ctx.canvas,w*.18,h*.18,w*.64,h*.64,0,0,48,48);const a=g.getImageData(0,0,48,48).data;
  let dx=0,dy=0;const l=i=>.30*a[i]+.59*a[i+1]+.11*a[i+2];
  for(let y=1;y<48;y++)for(let x=1;x<48;x++){const i=(48*y+x)*4;dx+=Math.abs(l(i)-l(i-4));dy+=Math.abs(l(i)-l(i-192));}
  const mean=Math.max(dx,dy)/(47*47);const pattern=mean<5?'Solid':dx>dy*1.8?'Vertical stripe':dy>dx*1.8?'Horizontal stripe':mean>22?'Check or textured':'Mixed or uncertain';
  return {pixels:Array.from(a),pattern};
 }
 async function bytes(c,q){const b=worker?await c.convertToBlob({type:'image/jpeg',quality:q}):await new Promise((ok,fail)=>c.toBlob(x=>x?ok(x):fail(Error('Image encoding failed.')),'image/jpeg',q));return await b.arrayBuffer();}
 async function process(file,p={}){
  if(file.size>24*1024*1024)throw Error('Choose an image under 24 MiB.');
  const im=await decode(file);try{
   const w=im.width||im.naturalWidth,h=im.height||im.naturalHeight,z=Math.max(1,Math.min(4,Number(p.zoom)||1)),sw=w/z,sh=h/z;
   const sx=(w-sw)*(p.x??.5),sy=(h-sh)*(p.y??.5),scale=Math.min(1,960/Math.max(sw,sh)),rw=Math.max(1,Math.round(sw*scale)),rh=Math.max(1,Math.round(sh*scale)),turn=((p.rotation||0)%4+4)%4;
   const c=canvas(turn%2?rh:rw,turn%2?rw:rh),g=c.getContext('2d',{willReadFrequently:true});g.fillStyle='#e8e8de';g.fillRect(0,0,c.width,c.height);
   g.save();g.translate(c.width/2,c.height/2);g.rotate(turn*Math.PI/2);g.drawImage(im,sx,sy,sw,sh,-rw/2,-rh/2,rw,rh);g.restore();
   const removed=p.remove?removeBackdrop(g,c.width,c.height):false;
   const swatch=samples(g,c.width,c.height),k=Math.min(1,220/Math.max(c.width,c.height)),t=canvas(Math.max(1,Math.round(c.width*k)),Math.max(1,Math.round(c.height*k)));t.getContext('2d').drawImage(c,0,0,t.width,t.height);
   const preview=await bytes(c,.79),thumbnail=await bytes(t,.72);return {preview,thumbnail,removed,ratio:c.width/c.height,...swatch};
  }finally{if(im.close)im.close();}
 }
 return {process};
})();
if(typeof WorkerGlobalScope!=='undefined'&&self instanceof WorkerGlobalScope){
 self.onmessage=async event=>{try{const result=await GarmentProcessing.process(event.data.file,event.data.params);self.postMessage({result},[result.preview,result.thumbnail]);}catch(e){self.postMessage({error:String(e.message||e)});}};
}

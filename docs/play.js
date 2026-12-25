'use strict';
const el = id => document.getElementById(id);
const field = el('field'), pet = el('pet'), ball = el('ball');
const names = ['Sophie','Pip','Marmalade'];
const clips = ['Idle','Walk','Run','Sit','Yawn','Nap','Stretch','Left paw','Right paw','Hearts','Roll','Wiggle','Speak','Waiting','Pounce'];
const duration = [2.42,.63,.35,2.42,1.2,1.82,.95,.65,.65,.46,.95,.95,.95,2.42,.65];
const tricks = [7,8,9,12,11,10,14,2,13,3,6,5];
const sheets = [], calls = [], cards = [], tiles = new Map();
const clamp = (n,min,max) => Math.max(min,Math.min(max,n));
let chosen = 0, paused = false, audible = false, nextCall = 0, now = 0, idle = 0;
let x,y,tx,ty,w,h,size,offset,face = 1, action = null, pose = -1, phase = 0;
let bx,by,vx=0,vy=0,spin=0,held=null,flying=false,lastDrag=0;
let prevX=0, direction=0, turns=0, turnAt=-1, nextRoll=0, lastMove=-1, runUntil=0;
function notice(text) {
  const msg=el('message');
  msg.textContent=text; msg.hidden=false;
  clearTimeout(notice.timeout);
  notice.timeout=setTimeout(()=>msg.hidden=true,3500);
}
function stamp(canvas, pal, row, frame, mirror=false) {
  const sheet=sheets[pal];
  if(!sheet.naturalWidth) return;
  const c=canvas.getContext('2d'), n=canvas.width;
  c.clearRect(0,0,n,n);
  c.save();
  if(mirror && row!==12){c.translate(n,0);c.scale(-1,1)}
  c.drawImage(sheet,224*frame,224*row,224,224,0,0,n,n);
  c.restore();
}
function tile(title,handler,parent) {
  const b=document.createElement('button'), icon=document.createElement('canvas');
  icon.width=icon.height=144;
  icon.setAttribute('aria-hidden','true');
  b.append(icon,title);
  b.onclick=handler;
  el(parent).append(b);
  return b;
}
function paintCards() {
  cards.forEach((b,i)=>{
    stamp(b.firstChild,i,0,0);
    b.setAttribute('aria-pressed',String(i===chosen));
  });
  tiles.forEach((b,row)=>stamp(b.firstChild,chosen,row,row===11?7:8));
  pet.setAttribute('aria-label',names[chosen]);
  pose=-1;
  if(paused)draw(0,0);
}
function silence() {
  calls.forEach(a=>{a.pause();a.currentTime=0});
}
function call(force=false) {
  if(!audible || paused || (!force && now<nextCall)) return;
  silence();
  const a=calls[chosen];
  a.volume=force ? .67 : .42;
  a.play().catch(e=>{if(e.name!=='AbortError')notice('Sound unavailable. Check your browser’s audio settings.')});
  nextCall=now+2.5;
}
function perform(row,manual=false) {
  if(paused) return;
  idle=now;
  action=row?{row,start:now,length:[2,3,5,13].includes(row)?2.42:duration[row]}:null;
  if(manual && row===12)call(true);
}
function choose(i) {
  silence();nextCall=0;chosen=i;
  paintCards();perform(9);
}
for(const [i,name] of names.entries()){
  const image=new Image();
  image.onload=paintCards;
  image.onerror=()=>notice('Could not load '+name+'’s artwork.');
  sheets.push(image);
  image.src='art/'+name+'.webp';
  calls.push(new Audio('sounds/'+name+'.wav'));
  cards.push(tile(name,()=>choose(i),'pals'));
}
for(const row of tricks)tiles.set(row,tile(clips[row],()=>perform(row,true),'tricks'));
paintCards();
function measure(){
  w=field.clientWidth;h=field.clientHeight;
  size=Math.min(224,w*.38,h*.48,Math.max(116,w*.16)*el('size').value/100);
  pet.style.width=pet.style.height=size+'px';
  offset=Math.min(w*.17,size*.52);
  tx=x=w/2;ty=y=h*.61;
  bx=w*.79;by=h*.73;flying=false;
}
new ResizeObserver(measure).observe(field);
el('size').oninput=measure;
measure();
function target(px,py){
  const r=size/2;
  if(px<r+offset)face=-1;
  if(px>w-r-offset)face=1;
  tx=clamp(px-face*offset,r,w-r);ty=clamp(py+size*.19,r,h-r-40);
}
function point(e){
  const rect=field.getBoundingClientRect();
  return [e.clientX-rect.left,e.clientY-rect.top];
}
field.onpointermove=e=>{
  if(paused || e.target.closest('.controls'))return;
  const [px,py]=point(e);
  if(held!==null){
    if(held!==e.pointerId)return;
    const dt=Math.max(.016,now-lastDrag);
    vx=clamp((px-bx)/dt,-850,850);vy=clamp((py-by)/dt,-500,500);
    spin+=(px-bx)/24;bx=clamp(px,27,w-27);by=clamp(py,27,h-68);
    lastDrag=now;target(bx,by);idle=now;return;
  }
  if(flying || Math.hypot(e.movementX,e.movementY)<1)return;
  if(pose===5)perform(6);
  if(Math.abs(e.movementX)>2)face=Math.sign(e.movementX);
  const dx=px-prevX;
  if(Math.abs(dx)>24){
    if(now-turnAt>.36)turns=0;
    if(Math.sign(dx)!==direction){
      direction=Math.sign(dx);turnAt=now;turns++;
      if(el('gestures').checked && turns===4)perform(11);
      if(el('gestures').checked && turns>=6){perform(10);turns=0}
    }
    prevX=px;
  }
  if(Math.hypot(e.movementX,e.movementY)>Math.max(9,680*(now-lastMove)))runUntil=now+.18;
  lastMove=idle=now;target(px,py);
};
field.onpointerdown=e=>{
  if(paused || e.target.closest('button'))return;
  target(...point(e));
  const reaction=el('reaction').value;
  perform(reaction==='paws'?([7,9,8][e.button]||9):Number(reaction));
  call();
};
field.oncontextmenu=e=>e.preventDefault();
field.onauxclick=e=>e.preventDefault();
field.onwheel=()=>{
  if(el('gestures').checked && now>nextRoll){perform(10);nextRoll=now+1.1}
};
ball.onpointerdown=e=>{
  if(paused || held!==null)return;
  ball.setPointerCapture(e.pointerId);
  held=e.pointerId;lastDrag=idle=now;vx=vy=0;flying=false;
};
function toss(){
  if(paused)return;
  if(now-lastDrag>.09 || Math.abs(vx)<100)vx=(bx>w/2?-1:1)*Math.min(600,w*.68);
  vy=Math.min(-280,vy);held=null;flying=true;idle=now;action=null;
}
ball.onpointerup=e=>{if(held===e.pointerId)toss()};
ball.onpointercancel=()=>{held=null};
ball.onclick=e=>{if(!e.detail)toss()};
function bounce(dt){
  vy+=1200*dt;bx+=vx*dt;by+=vy*dt;spin+=vx*dt/25;
  if(bx<27||bx>w-27){bx=clamp(bx,27,w-27);vx*=-.66}
  if(by<27){by=27;vy=Math.abs(vy)}
  if(by>=h*.75){
    by=h*.75;vx*=.75;vy*=-.52;
    if(Math.abs(vy)<42){flying=false;perform(14)}
  }
  face=bx<x?-1:1;target(bx,by);idle=now;
}
function draw(row,f){
  const mirror=face<0;
  stamp(pet,chosen,mirror && (row===7||row===8)?15-row:row,f,mirror);
  if(pose!==row){
    pose=row;
    el('state').textContent=names[chosen]+' · '+(paused?'Paused':clips[row]);
    tiles.forEach((b,n)=>b.classList.toggle('active',n===row));
  }
}
let last=performance.now(),prevFrame=-1,prevFace=0;
function animate(ms){
  requestAnimationFrame(animate);
  const dt=clamp((ms-last)/1000,0,.05);last=ms;
  if(paused || document.hidden)return;
  now+=dt;
  const speed=Number(el('rate').value);
  if(flying)bounce(dt);
  const dist=Math.hypot(tx-x,ty-y),mix=1-Math.exp(-dt*Number(el('speed').value));
  x+=(tx-x)*mix;y+=(ty-y)*mix;
  const still=now-idle,bed=Number(el('bed').value);
  if(action && (now-action.start)*speed>=action.length)action=null;
  const row=action?action.row:still>=bed?5:still>=bed-1.2?4:still>=Math.min(1.5,bed*.35)?3:dist>2?(dist>130||now<runUntil?2:1):0;
  if(row!==pose)phase=0;
  phase=(phase+dt*speed/duration[row])%1;
  const progress=action && ![2,3,5,13].includes(row)?(now-action.start)*speed/action.length:row===4?(still-bed+1.2)/1.2:phase;
  const frame=clamp(Math.floor(progress*16),0,15);
  if(row!==pose || frame!==prevFrame || prevFace!==face)draw(row,frame);
  prevFrame=frame;prevFace=face;
  pet.style.transform='translate('+(x-size/2)+'px,'+(y-size/2)+'px)';
  ball.style.transform='translate('+(bx-27)+'px,'+(by-27)+'px) rotate('+spin+'rad)';
}
requestAnimationFrame(animate);
el('sound').onclick=()=>{
  audible=!audible;
  el('sound').setAttribute('aria-pressed',String(audible));
  if(!audible)silence();
  nextCall=0;
};
el('pause').onclick=()=>{
  paused=!paused;
  const title=paused?'Resume':'Pause';
  el('pause').title=title;
  el('pause').setAttribute('aria-label',title);
  el('pause').setAttribute('aria-pressed',String(paused));
  field.dataset.paused=String(paused);
  ball.disabled=el('surprise').disabled=paused;
  tiles.forEach(b=>b.disabled=paused);
  if(paused){silence();held=null;el('state').textContent=names[chosen]+' · Paused'}
  else {pose=-1;idle=now}
};
el('surprise').onclick=()=>perform(tricks[Math.floor(Math.random()*tricks.length)],true);
el('settings').onclick=()=>el('options').showModal();
el('get').onclick=()=>el('mac').showModal();
document.addEventListener('visibilitychange',()=>{if(document.hidden)silence()});

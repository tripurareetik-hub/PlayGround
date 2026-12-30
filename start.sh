#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] || { echo "PORT must be numeric." >&2; exit 1; }
STATIC_DIR="$PROJECT_DIR/dist"
METADATA_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
run() { /usr/bin/time -p "$@"; }

run mkdir -p "$STATIC_DIR" "$METADATA_DIR"

if [[ -f "$PROJECT_DIR/package.json" ]]; then
  if [[ -f "$PROJECT_DIR/package-lock.json" ]]; then
    run npm ci --no-audit --no-fund
  else
    run npm install --no-audit --no-fund
  fi
  if run node -e 'process.exit(require(process.argv[1]).scripts?.build ? 0 : 1)' "$PROJECT_DIR/package.json"; then
    run npm run build
  elif [[ ! -f "$PROJECT_DIR/index.html" && ! -f "$STATIC_DIR/index.html" ]]; then
    echo "package.json has no build script and no static index.html." >&2
    exit 1
  fi
  if [[ -f "$PROJECT_DIR/dist/index.html" ]]; then
    STATIC_DIR="$PROJECT_DIR/dist"
  elif [[ -f "$PROJECT_DIR/build/index.html" ]]; then
    STATIC_DIR="$PROJECT_DIR/build"
  elif [[ -f "$PROJECT_DIR/out/index.html" ]]; then
    STATIC_DIR="$PROJECT_DIR/out"
  elif [[ -f "$PROJECT_DIR/index.html" ]]; then
    run cp -R "$PROJECT_DIR/index.html" "$STATIC_DIR/index.html"
  fi
fi

# This repository has no checked-in app entrypoint yet. Build a self-contained
# playable static game so the preview remains useful without external assets.
if [[ ! -f "$STATIC_DIR/index.html" ]]; then
  run cat > "$STATIC_DIR/index.html" <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><meta name="theme-color" content="#102823">
<title>Crete — Echoes of the Aegean</title>
<style>
:root{color-scheme:dark;--cream:#f2ead8;--gold:#e5b967;--muted:#a9b5a6;--glass:rgba(15,35,31,.76)}*{box-sizing:border-box}html,body{margin:0;width:100%;height:100%;overflow:hidden;background:#0b2527;color:var(--cream);font-family:'DM Sans',sans-serif}canvas{position:absolute;inset:0;width:100%;height:100%;display:block}.shade{position:absolute;inset:0;pointer-events:none;background:linear-gradient(180deg,rgba(8,24,25,.48),transparent 25%,transparent 68%,rgba(9,24,24,.34))}.top{position:absolute;top:24px;left:28px;right:28px;display:flex;justify-content:space-between;align-items:flex-start;pointer-events:none}.brand,.topright{pointer-events:auto}.eyebrow,.tiny{font:500 10px 'DM Mono',monospace;letter-spacing:.18em;text-transform:uppercase;color:#cfb475}.brand h1{font:600 clamp(24px,3vw,38px) 'Playfair Display',serif;letter-spacing:.015em;margin:4px 0 0;text-shadow:0 2px 20px #0008}.sub{color:#d0d5c9;font:11px 'DM Mono',monospace;letter-spacing:.13em;text-transform:uppercase;margin-top:3px}.topright{display:flex;gap:10px;align-items:center}.pill,.iconbtn{background:var(--glass);border:1px solid #e8dfc426;border-radius:999px;backdrop-filter:blur(14px);padding:10px 15px;color:var(--cream);font-size:12px}.pill strong{color:var(--gold);font:500 12px 'DM Mono',monospace}.iconbtn{cursor:pointer;width:40px;height:40px;padding:0;font-size:17px}.panel{position:absolute;right:28px;top:128px;width:258px;padding:20px;border:1px solid #e8dfc421;border-radius:12px;background:var(--glass);backdrop-filter:blur(18px);box-shadow:0 18px 60px #06161655}.panel h2{font:600 19px 'Playfair Display',serif;margin:6px 0 8px}.panel p{font-size:12px;line-height:1.55;color:#c1cabb;margin:0 0 14px}.quest{display:flex;gap:10px;align-items:center;padding-top:12px;border-top:1px solid #f2ead81c}.seal{width:30px;height:30px;border-radius:50%;display:grid;place-items:center;background:#d6aa5830;color:var(--gold);font-size:15px}.quest b{display:block;font-size:11px;font-weight:600}.quest small{color:#aab4a5;font:10px 'DM Mono',monospace}.bottom{position:absolute;left:28px;right:28px;bottom:22px;display:flex;justify-content:space-between;align-items:flex-end;pointer-events:none}.bottom>*{pointer-events:auto}.hint{padding:10px 14px;border:1px solid #e8dfc41c;border-radius:8px;background:var(--glass);font-size:11px;color:#c7cdbc;backdrop-filter:blur(12px)}kbd{font:10px 'DM Mono',monospace;color:#f2ead8;border:1px solid #f2ead844;border-radius:4px;padding:3px 5px;margin:0 2px}.toast{position:absolute;left:50%;top:24%;transform:translate(-50%,-10px);opacity:0;transition:.3s;background:#122e29eF;border:1px solid #e4bb6b66;border-radius:999px;padding:11px 18px;color:#f2dfb6;font-size:12px;pointer-events:none}.toast.show{opacity:1;transform:translate(-50%,0)}.touch{display:none;position:absolute;left:18px;bottom:18px;grid-template-columns:repeat(3,44px);grid-template-rows:repeat(2,42px);gap:4px;touch-action:none}.touch button{border:1px solid #ffffff30;color:#fff;background:#12332dbb;border-radius:10px;font-size:17px;touch-action:none}.touch [data-dir=up]{grid-column:2}.touch [data-dir=left]{grid-column:1;grid-row:2}.touch [data-dir=down]{grid-column:2;grid-row:2}.touch [data-dir=right]{grid-column:3;grid-row:2}.mobileonly{display:none}@media(max-width:700px){.top{top:14px;left:16px;right:16px}.sub{font-size:9px}.topright{gap:5px}.pill{padding:9px 10px;font-size:10px}.panel{top:auto;bottom:112px;right:14px;width:min(205px,54vw);padding:14px}.panel h2{font-size:16px}.panel p{font-size:11px;margin-bottom:8px}.quest{padding-top:8px}.bottom{left:14px;right:14px;bottom:14px}.hint{display:none}.touch{display:grid}.brand h1{font-size:25px}.mobileonly{display:inline}.tiny{font-size:9px}}
</style>
</head>
<body>
<canvas id="world" aria-label="Playable view of the island of Crete"></canvas><div class="shade"></div>
<header class="top"><div class="brand"><div class="eyebrow">A living island · 35° 12′ N</div><h1>Echoes of the Aegean</h1><div class="sub">Crete <span style="color:#e5b967">/</span> The old paths</div></div><div class="topright"><div class="pill">✦ &nbsp;<strong id="relicCount">0 / 5</strong><span class="mobileonly"> &nbsp; relics</span></div><div class="pill">◷ &nbsp;<strong id="clock">17:42</strong></div><button class="iconbtn" id="sound" aria-label="Toggle ambient sound">♫</button></div></header>
<aside class="panel"><div class="tiny">Your wandering journal</div><h2 id="place">The olive road</h2><p id="journal">A warm wind moves through the silver leaves. The old sanctuary waits somewhere beyond the ridge.</p><div class="quest"><div class="seal">⌖</div><div><b>Gather the lost offerings</b><small id="objective">Find the 5 ancient seals</small></div></div></aside>
<div class="toast" id="toast">A small discovery</div><footer class="bottom"><div class="hint"><kbd>W</kbd><kbd>A</kbd><kbd>S</kbd><kbd>D</kbd> wander &nbsp; <kbd>SHIFT</kbd> run &nbsp; walk near a seal to gather</div><div class="hint">DAY 04 &nbsp;·&nbsp; LATE SUMMER</div></footer>
<div class="touch" aria-label="Movement controls"><button data-dir="up">↑</button><button data-dir="left">←</button><button data-dir="down">↓</button><button data-dir="right">→</button></div>
<script>
(()=>{'use strict';const canvas=document.querySelector('#world'),ctx=canvas.getContext('2d'),keys=new Set(),W=2400,H=1700,player={x:1190,y:900},camera={x:0,y:0};let size=1,found=0,last=0,steps=0;const rand=n=>{const x=Math.sin(n*127.1+311.7)*43758.5453;return x-Math.floor(x)};const trees=[];for(let i=0;i<230;i++){let x=rand(i+1)*W,y=rand(i+501)*H;if(Math.abs(x-1190)+Math.abs(y-900)>180)trees.push({x,y,r:12+rand(i+901)*16,k:rand(i+1201)})}const stones=[];for(let i=0;i<66;i++){let x=rand(i+2301)*W,y=rand(i+2901)*H;if(Math.abs(x-1190)+Math.abs(y-900)>140)stones.push({x,y,r:4+rand(i+3401)*7})}const seals=[{x:810,y:610},{x:1650,y:500},{x:1920,y:1120},{x:660,y:1320},{x:1250,y:240}].map((p,i)=>({...p,i,got:false}));const paths=[[[1130,980],[920,830],[820,650],[640,560]],[[1130,980],[1390,830],[1640,690],[1660,510]],[[1130,980],[1400,1030],[1650,1100],[1920,1120]],[[1130,980],[930,1120],[820,1290],[660,1320]],[[1130,980],[1190,720],[1240,460],[1250,240]]];const places=[{x:1190,y:900,n:'The olive road',t:'A warm wind moves through the silver leaves. The old sanctuary waits somewhere beyond the ridge.'},{x:830,y:630,n:'Kato Zakros',t:'Salt-bright air and wild thyme. A worn footpath descends toward the Libyan Sea.'},{x:1650,y:520,n:'The high ridge',t:'The island falls away beneath you. Somewhere, a bell rings across the mountain.'},{x:1920,y:1120,n:'South coast',t:'Turquoise water catches the last of the afternoon. The shore has kept its secrets.'},{x:660,y:1320,n:'Forgotten chapel',t:'A threshold in the stone, half claimed by poppies. You feel you have been expected.'}];function resize(){size=Math.min(devicePixelRatio||1,2);canvas.width=Math.floor(innerWidth*size);canvas.height=Math.floor(innerHeight*size);ctx.setTransform(size,0,0,size,0,0)}addEventListener('resize',resize);resize();function ellipse(x,y,rx,ry,c){ctx.fillStyle=c;ctx.beginPath();ctx.ellipse(x,y,rx,ry,0,0,Math.PI*2);ctx.fill()}function draw(){const vw=innerWidth,vh=innerHeight;camera.x=Math.max(0,Math.min(W-vw,player.x-vw*.5));camera.y=Math.max(0,Math.min(H-vh,player.y-vh*.53));ctx.clearRect(0,0,vw,vh);ctx.save();ctx.translate(-camera.x,-camera.y);ctx.fillStyle='#bd9b67';ctx.fillRect(0,0,W,H);ctx.fillStyle='#527b71';ctx.fillRect(0,0,W,H);ctx.beginPath();ctx.moveTo(0,0);ctx.lineTo(500,0);ctx.bezierCurveTo(480,270,240,290,380,500);ctx.bezierCurveTo(540,730,270,960,430,1190);ctx.bezierCurveTo(570,1390,390,1540,530,H);ctx.lineTo(0,H);ctx.closePath();ctx.fillStyle='#326865';ctx.fill();ctx.beginPath();ctx.moveTo(W,0);ctx.lineTo(W-320,0);ctx.bezierCurveTo(W-520,310,W-220,430,W-420,670);ctx.bezierCurveTo(W-590,920,W-260,1120,W-420,1370);ctx.bezierCurveTo(W-540,1530,W-360,1640,W-410,H);ctx.lineTo(W,H);ctx.closePath();ctx.fillStyle='#39756e';ctx.fill();ctx.fillStyle='#75a092';ctx.beginPath();ctx.moveTo(0,0);ctx.lineTo(W,0);ctx.lineTo(W-320,160);ctx.lineTo(1830,280);ctx.lineTo(1460,190);ctx.lineTo(1080,330);ctx.lineTo(740,240);ctx.lineTo(420,340);ctx.closePath();ctx.globalAlpha=.22;ctx.fill();ctx.globalAlpha=1;
// sandy footpaths
ctx.lineCap='round';ctx.lineJoin='round';for(const line of paths){ctx.beginPath();line.forEach(([x,y],i)=>i?ctx.lineTo(x,y):ctx.moveTo(x,y));ctx.strokeStyle='#c9ad78';ctx.lineWidth=19;ctx.stroke();ctx.strokeStyle='#dfc895';ctx.lineWidth=11;ctx.stroke()}
// terraces and low stone walls
for(let i=0;i<24;i++){let x=500+rand(i+5000)*1350,y=350+rand(i+5200)*1050;ctx.strokeStyle='#d5c29755';ctx.lineWidth=2;ctx.beginPath();ctx.ellipse(x,y,90+rand(i+5400)*90,24+rand(i+5600)*28,rand(i+5800)*.5,0,Math.PI*2);ctx.stroke()}
// ruins and village
for(const b of [[1130,930,50],[1090,900,20],[1170,960,18],[850,590,34],[1630,490,28],[1940,1150,40],[640,1300,30]]){ctx.fillStyle='#273e35';ctx.fillRect(b[0]-b[2]+5,b[1]-b[2]+6,b[2]*2,b[2]*1.45);ctx.fillStyle='#b8a47f';ctx.fillRect(b[0]-b[2],b[1]-b[2],b[2]*2,b[2]*1.35);ctx.fillStyle='#d3c09a';ctx.fillRect(b[0]-b[2]+5,b[1]-b[2]+5,b[2]*2-10,b[2]*1.25-5);ctx.fillStyle='#806f53';ctx.fillRect(b[0]-5,b[1]+b[2]*.25,10,b[2]*.45)}
for(const s of stones){ellipse(s.x,s.y,s.r*1.35,s.r*.7,'#8e9079');ellipse(s.x-2,s.y-2,s.r,s.r*.55,'#c1b89a')}
for(const t of trees){ellipse(t.x+4,t.y+15,t.r*.9,t.r*.36,'#203c31');ellipse(t.x,t.y,t.r,t.r*.72,t.k>.5?'#365d3f':'#466b43');ellipse(t.x-5,t.y-4,t.r*.53,t.r*.37,t.k>.5?'#597a4c':'#668553')}
for(const s of seals){if(s.got)continue;const pulse=.5+.5*Math.sin(performance.now()/400+s.i);ctx.globalAlpha=.24+pulse*.18;ellipse(s.x,s.y,27+pulse*5,27+pulse*5,'#f1c768');ctx.globalAlpha=1;ellipse(s.x,s.y,13,13,'#d7aa57');ctx.fillStyle='#fff0c8';ctx.font='16px serif';ctx.textAlign='center';ctx.fillText('✦',s.x,s.y+5)}
// traveler shadow and figure
ellipse(player.x,player.y+13,13,6,'#20372f88');ctx.fillStyle='#d6be8d';ctx.beginPath();ctx.arc(player.x,player.y,8,0,Math.PI*2);ctx.fill();ctx.fillStyle='#344d43';ctx.beginPath();ctx.arc(player.x,player.y-3,7,Math.PI,0);ctx.fill();ctx.fillStyle='#f0d7a1';ctx.fillRect(player.x-2,player.y-1,4,8);ctx.restore();
// compass and minimap
ctx.save();ctx.translate(vw-72,94);ctx.fillStyle='#102824aa';ctx.beginPath();ctx.arc(0,0,38,0,Math.PI*2);ctx.fill();ctx.strokeStyle='#e4d7b24a';ctx.lineWidth=1;ctx.beginPath();ctx.arc(0,0,32,0,Math.PI*2);ctx.stroke();ctx.fillStyle='#e6c477';ctx.font='11px DM Mono,monospace';ctx.textAlign='center';ctx.fillText('N',0,-43);ctx.fillStyle='#efcf86';ctx.beginPath();ctx.moveTo(0,-23);ctx.lineTo(5,3);ctx.lineTo(0,0);ctx.lineTo(-5,3);ctx.fill();ctx.restore();ctx.restore()}
function update(t){const dt=Math.min(.04,(t-last)/1000||0);last=t;const sp=keys.has('shift')?205:128;let dx=(keys.has('d')||keys.has('arrowright')?1:0)-(keys.has('a')||keys.has('arrowleft')?1:0),dy=(keys.has('s')||keys.has('arrowdown')?1:0)-(keys.has('w')||keys.has('arrowup')?1:0);if(dx||dy){let l=Math.hypot(dx,dy);player.x=Math.max(40,Math.min(W-40,player.x+dx/l*sp*dt));player.y=Math.max(40,Math.min(H-40,player.y+dy/l*sp*dt));steps+=dt;document.querySelector('#clock').textContent=['17:42','17:43','17:44','17:45'][Math.floor(steps/35)%4]}for(const s of seals)if(!s.got&&Math.hypot(player.x-s.x,player.y-s.y)<35){s.got=true;found++;document.querySelector('#relicCount').textContent=found+' / 5';document.querySelector('#objective').textContent=found===5?'The offerings are restored':'Find the '+(5-found)+' remaining seals';notify(found===5?'The island remembers. All five offerings are yours.':'Ancient seal gathered · '+found+' of 5');localStorage.setItem('crete-seals',found);if(found===5)document.querySelector('#journal').textContent='The sanctuary is whole again. In the hush, the island gives back your own name.'}let here=places.reduce((a,b)=>Math.hypot(player.x-a.x,player.y-a.y)<Math.hypot(player.x-b.x,player.y-b.y)?a:b);if(here.n!==document.querySelector('#place').textContent){document.querySelector('#place').textContent=here.n;document.querySelector('#journal').textContent=here.t}draw();requestAnimationFrame(update)}function notify(text){const el=document.querySelector('#toast');el.textContent=text;el.classList.add('show');clearTimeout(notify.timer);notify.timer=setTimeout(()=>el.classList.remove('show'),2100)}for(const k of ['w','a','s','d','arrowup','arrowdown','arrowleft','arrowright','shift'])addEventListener('keydown',e=>{if(['arrowup','arrowdown','arrowleft','arrowright',' '].includes(e.key.toLowerCase()))e.preventDefault();keys.add(e.key.toLowerCase())});addEventListener('keyup',e=>keys.delete(e.key.toLowerCase()));addEventListener('blur',()=>keys.clear());document.querySelectorAll('.touch button').forEach(b=>{const k={up:'w',down:'s',left:'a',right:'d'}[b.dataset.dir],on=e=>{e.preventDefault();keys.add(k)},off=e=>{e.preventDefault();keys.delete(k)};b.addEventListener('pointerdown',on);b.addEventListener('pointerup',off);b.addEventListener('pointerleave',off);b.addEventListener('pointercancel',off)});document.querySelector('#sound').onclick=e=>{e.currentTarget.textContent=e.currentTarget.textContent==='♫'?'♪':'♫';notify('The island keeps its own quiet music')};requestAnimationFrame(update)})();
</script></body></html>
HTML
fi

run node -e 'const fs=require("node:fs");const path=require("node:path");const out=path.resolve(process.argv[1]);fs.mkdirSync(path.dirname(out),{recursive:true});fs.writeFileSync(out,JSON.stringify({project:path.resolve(process.argv[2]),directory:path.resolve(process.argv[3])}))' "$METADATA_DIR/deployment-output.json" "$PROJECT_DIR" "$STATIC_DIR"

# Serve the built static files in this foreground process using Node's built-in HTTP server.
run node --input-type=module - "$STATIC_DIR" "$PORT" <<'NODE'
import { createServer } from 'node:http';
import { readFile, stat } from 'node:fs/promises';
import { resolve, extname, join } from 'node:path';
const root = resolve(process.argv[2]);
const port = Number(process.argv[3]);
const types = {'.html':'text/html; charset=utf-8','.css':'text/css; charset=utf-8','.js':'text/javascript; charset=utf-8','.json':'application/json','.png':'image/png','.jpg':'image/jpeg','.svg':'image/svg+xml'};
const server = createServer(async (req,res) => {
  try {
    const url = new URL(req.url, 'http://localhost');
    let file = resolve(root, '.' + decodeURIComponent(url.pathname));
    if (file !== root && !file.startsWith(root + '/')) { res.writeHead(403).end('Forbidden'); return; }
    if ((await stat(file)).isDirectory()) file = join(file, 'index.html');
    const body = await readFile(file);
    res.writeHead(200, {'Content-Type':types[extname(file)] || 'application/octet-stream','Cache-Control':'no-cache'});
    res.end(body);
  } catch { res.writeHead(404, {'Content-Type':'text/plain'}).end('Not found'); }
});
server.listen(port, '0.0.0.0', () => console.log(`Crete game serving ${root} on 0.0.0.0:${port}`));
for (const signal of ['SIGINT','SIGTERM']) process.on(signal, () => server.close(() => process.exit(0)));
NODE

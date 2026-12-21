/* La montagne de Kairno. Flutter détient l'état et les règles ; ici on ne fait que le montrer.
   Flutter -> scène : kairno.setState({done, day, base, seed, mode}), pause(), resume(), stats(actif)
   scène -> Flutter : messages JSON sur le canal KairnoBridge : ready, arrivedAtCamp, stats, error */
{
const post2flutter=(type,data={})=>window.KairnoBridge?.postMessage(JSON.stringify({type,...data}));
addEventListener('error',e=>post2flutter('error',{message:String(e.message)}));
const V=(x=0,y=0,z=0)=>new THREE.Vector3(x,y,z);
const clamp=(v,a=0,b=1)=>Math.min(b,Math.max(a,v)), mix=(a,b,t)=>a+(b-a)*t;
const ss=(a,b,x)=>{x=clamp((x-a)/(b-a));return x*x*(3-2*x)};
const still=matchMedia('(prefers-reduced-motion: reduce)');

/* ---------- État reçu de Flutter ---------- */
const GRADE=.6, SPAN=6.6; // pente, distance à l'écran entre le bas gauche et le haut droit
const S={done:[],day:1,base:0,seed:23,mode:'walk'};
const count=()=>S.done.filter(Boolean).length;
const share=()=>S.done.length?count()/S.done.length:0;

/* ---------- Bruit ---------- */
let seed=0;
const hash=(i,j)=>{const s=Math.sin(i*127.1+j*311.7+seed*17.3)*43758.5453;return s-Math.floor(s)};
const noise=(x,y)=>{const i=Math.floor(x),j=Math.floor(y),u=ss(0,1,x-i),v=ss(0,1,y-j);
  return mix(mix(hash(i,j),hash(i+1,j),u),mix(hash(i,j+1),hash(i+1,j+1),u),v)};

const scene=new THREE.Scene(); scene.fog=new THREE.Fog(0xffffff,30,330);
const flat=g=>{const n=g.index?g.toNonIndexed():g;n.computeVertexNormals();return n};
const lam=(c,o={})=>new THREE.MeshLambertMaterial({color:c,...o});
const mesh=(g,c,p)=>{const m=new THREE.Mesh(flat(g),typeof c==='number'?lam(c):c);m.castShadow=m.receiveShadow=true;p&&p.add(m);return m};

/* ---------- Terrain infini : x suit le sentier, z vient vers la caméra ----------
   Il est découpé en tronçons de 6 m, créés devant le randonneur et effacés derrière lui. */
const CH=6, STEP=.6, FLAT=4.8, BACK=16, AHEAD=20;
const chunks=new Map(), camps=[], cairns=[], gyCache={}, steps={};
const ray=new THREE.Raycaster(), DOWN=V(0,-1,0);
const trail=x=>.75*Math.sin(x*.42+seed)+.3*Math.sin(x*.9+seed*2.3);
const plateau=x=>camps.reduce((m,c)=>Math.max(m,ss(c-.7,c+.1,x)*(1-ss(c+FLAT-.4,c+FLAT+.6,x))),0);
/* pente moyenne constante, ondulations, et un replat à chaque bivouac */
const profile=x=>{let u=x;for(const c of camps)u-=clamp(x-c,0,FLAT);return GRADE*u+.34*Math.sin(u*.62+seed*1.7)+.1*Math.sin(u*1.6+seed)};
const height=(x,w)=>{const c=plateau(x),a=mix(.5,2.1,c),b=mix(.8,1.7,c);
  const cross=w>a?-.36*(w-a)-.004*(w-a)**2:w<-b?-.62*(-w-b):0, far=ss(.4,3.5,w>0?w-a:-w-b);
  return profile(x)+cross+far*((noise(x*.38+20,w*.38+9)-.5)*2.3+(noise(x*.95,w*.95+30)-.5)*.9)};
const WS=[];for(let w=-15;w<-2;w+=1.1)WS.push(w);WS.push(-1.75,-1.05,-.42,.42,1,1.6);for(let w=2.3;w<27;w+=.85)WS.push(w);
function vertex(i,j){const w=WS[j],q=Math.abs(w)>1.7,k=q?.5:.08,X=i*STEP+(hash(i,j)-.5)*k,W=w+(hash(i+70,j)-.5)*k;
  return V(X,height(X,W)+(hash(i+9,j+77)-.5)*(q?.22:.05),trail(X)+W)}
function groundY(x,z){for(const d of[0,-1,1]){const c=chunk(Math.floor(x/CH)+d);ray.set(V(x,c.top+60,z),DOWN);const h=ray.intersectObject(c.ground)[0];if(h)return h.point.y}return height(x,z-trail(x))}
function tree(c,x,z,h,p){const g=new THREE.Group();g.position.set(x,onChunk(c,x,z)-.08,z);g.rotation.y=hash(x*9,z)*6;p.add(g);
  const t=mesh(new THREE.CylinderGeometry(.05*h,.07*h,.3*h,5),0x2a2f36,g);t.position.y=.12*h;
  for(let i=0;i<3;i++){const m=mesh(new THREE.ConeGeometry((.3-i*.075)*h,.46*h,6),[0x23404a,0x2b4c56,0x3a5f69][i],g);m.position.y=(.42+i*.24)*h;m.rotation.y=i;m.rotation.z=(hash(x,i)-.5)*.08}}
const onChunk=(c,x,z)=>{ray.set(V(x,c.top+60,z),DOWN);const h=ray.intersectObject(c.ground)[0];return h?h.point.y:height(x,z-trail(x))};
/* un seul objet pour tous les arbres et rochers d'un tronçon : bien plus léger à dessiner */
function bake(g){const P=[],K=[],v=V();g.updateMatrixWorld(true);
  g.traverse(o=>{if(!o.isMesh)return;const a=o.geometry.attributes.position,c=o.material.color;for(let i=0;i<a.count;i++){v.fromBufferAttribute(a,i).applyMatrix4(o.matrixWorld);P.push(v.x,v.y,v.z);K.push(c.r,c.g,c.b)}o.geometry.dispose();o.material.dispose()});
  g.clear();if(!P.length)return;const b=new THREE.BufferGeometry();b.setAttribute('position',new THREE.Float32BufferAttribute(P,3));b.setAttribute('color',new THREE.Float32BufferAttribute(K,3));mesh(b,lam(0xffffff,{vertexColors:true}),g)}
const landMat=lam(0xffffff,{vertexColors:true,side:THREE.DoubleSide});
function chunk(n){
  if(chunks.has(n))return chunks.get(n);
  const g=new THREE.Group(),i0=n*10,x0=n*CH,c={g,top:profile(x0+CH)};scene.add(g);chunks.set(n,c);
  const G=WS.map((_,j)=>[...Array(11)].map((_,i)=>vertex(i0+i,j))),pos=[],col=[],nn=V(),e=V();
  const tri=(a,b,d,k,path)=>{nn.subVectors(b,a).cross(e.subVectors(d,a)).normalize();
    const mx=(a.x+b.x+d.x)/3,cold=.05+noise(mx*.05+7,3)*.75,near=ss(.8,2.6,Math.abs((a.z+b.z+d.z)/3-trail(mx)));
    const snow=!path&&nn.y>.72&&hash(k,3)<cold*near,v=path?.8+.1*hash(k,1):.25+.17*hash(k,1)+.14*noise(a.x*.4,a.z*.4+80);
    const rgb=snow?[.95,.97,1]:path?[v*.96,v,v*1.02]:[v*.9,v,v*1.08];
    for(const p of[a,b,d]){pos.push(p.x,p.y,p.z);col.push(...rgb)}};
  for(let j=0;j<WS.length-1;j++)for(let i=0;i<10;i++){
    const a=G[j][i],b=G[j][i+1],d=G[j+1][i+1],f=G[j+1][i],k=j*7919+(i0+i)*2,path=WS[j]===-.42;
    if(hash(i0+i,j+500)>.5){tri(a,f,d,k,path);tri(a,d,b,k+1,path)}else{tri(a,f,b,k,path);tri(b,f,d,k+1,path)}}
  const geo=new THREE.BufferGeometry();geo.setAttribute('position',new THREE.Float32BufferAttribute(pos,3));geo.setAttribute('color',new THREE.Float32BufferAttribute(col,3));
  c.ground=mesh(geo,landMat,g);c.ground.updateMatrixWorld();
  const deco=new THREE.Group();g.add(deco);const R=(i,k)=>hash(i+n*31,k),wood=noise(x0*.045+50,8);
  for(let i=0;i<26;i++){const x=x0+CH*R(i,41),front=R(i,42)>.2,h=1.1+R(i,43)*1.6,w=front?h*2+.9+R(i,44)*13:-1.9-R(i,44)*4;
    if(R(i,45)>wood*1.1-.12||(!front&&camps.some(q=>x>q-2&&x<q+7)))continue;tree(c,x,trail(x)+w,h,deco)}
  for(let i=0;i<17;i++){const x=x0+CH*R(i,51),w=R(i,52)>.3?1.3+R(i,53)*9:-1.2-R(i,53)*2,q=.1+R(i,54)**3*.75;if(w<2.6&&plateau(x)>0)continue;
    const z=trail(x)+w+(w>0?q:-q),m=mesh(new THREE.IcosahedronGeometry(q,0),[0x5d6f7a,0x7c8d97,0x46565f][i%3],deco);m.scale.set(1.2,.75,1);m.rotation.set(i,i*2,0);m.position.set(x,onChunk(c,x,z)+q*.25,z)}
  bake(deco);return c}
function drop(n){const c=chunks.get(n);if(!c)return;c.g.traverse(o=>{o.geometry&&o.geometry.dispose();if(o.material&&o.material!==landMat)o.material.dispose()});scene.remove(c.g);chunks.delete(n)}
function stream(x,all){const a=Math.floor((x-BACK)/CH),b=Math.floor((x+AHEAD)/CH);
  for(const n of[...chunks.keys()])if(n<a-1||n>b+1)drop(n);
  for(let n=a;n<=b;n++)if(!chunks.has(n)){chunk(n);if(!all)break}
  for(const k in gyCache)if(Math.abs(k*.2-x)>12)delete gyCache[k];
  for(const k in steps)if(Math.abs(steps[k].x-x)>12)delete steps[k];
  while(cairns.length&&Math.abs(cairns[0].x-x)>25)dropCairn(cairns[0])}
const gyAt=i=>gyCache[i]??(gyCache[i]=groundY(i*.2,trail(i*.2)));
const gy=x=>{const i=Math.floor(x/.2);return mix(gyAt(i),gyAt(i+1),x/.2-i)};

/* un cairn se monte au bord du sentier pour chaque objectif coché, et se défait s'il est décoché */
function addCairn(habit){const last=cairns[cairns.length-1],at=Math.max(x+2.4,last&&last.x<x+12?last.x+1.3:-1/0);
  const z=trail(at)+.74,g=new THREE.Group();g.position.set(at,groundY(at,z),z);scene.add(g);let y=0;
  const stones=[.3,.24,.18,.13].map((q,k)=>{const m=mesh(new THREE.IcosahedronGeometry(q,1),k===3?0xff6a20:[0xdfe8ec,0xb9c8d0,0xe9eff1][k],g);m.rotation.y=k*2+at;y+=q*.5;m.position.y=y;y+=q*.46;m.scale.setScalar(.001);return m});
  cairns.push({g,x:at,stones,t:0,habit,gone:false})}
function dropCairn(c){c.stones.forEach(m=>{m.geometry.dispose();m.material.dispose()});scene.remove(c.g);cairns.splice(cairns.indexOf(c),1)}

/* bivouac : posé hors champ, plus haut sur le sentier, quand la journée est complète */
const camp=new THREE.Group();scene.add(camp);camp.visible=false;let seatX=0,flames=[];
{const tent=new THREE.Group();tent.name='tent';tent.rotation.y=-.95;tent.scale.setScalar(1.05);camp.add(tent);
  const t=new THREE.BufferGeometry(),w=.85,h=1.15,d=1.15,p=[[-w,0,d],[w,0,d],[0,h,d*.75],[-w,0,-d],[w,0,-d],[0,h,-d*.75]];
  t.setAttribute('position',new THREE.Float32BufferAttribute([[0,1,2],[4,3,5],[1,4,5],[1,5,2],[3,0,2],[3,2,5]].flat().flatMap(i=>p[i]),3));mesh(t,lam(0xe0622a,{side:THREE.DoubleSide}),tent);
  const o=new THREE.BufferGeometry();o.setAttribute('position',new THREE.Float32BufferAttribute([-.32,0,d+.02,.32,0,d+.02,0,.85,d*.82+.02],3));mesh(o,lam(0x1a1410,{side:THREE.DoubleSide}),tent);
  const seat=mesh(new THREE.IcosahedronGeometry(.36,0),0x6d7f8a,camp);seat.scale.set(1.1,.62,.9);seat.position.set(.1,.16,-.12);
  const fire=new THREE.Group();fire.position.set(-.2,.02,1.15);camp.add(fire);
  for(let i=0;i<3;i++){const l=mesh(new THREE.CylinderGeometry(.04,.045,.5,5),0x3a2a22,fire);l.rotation.order='YXZ';l.rotation.set(Math.PI/2,i*1.05,0);l.position.y=.06}
  for(let i=0;i<7;i++){const q=mesh(new THREE.IcosahedronGeometry(.085,0),0x59666f,fire);q.position.set(Math.cos(i*.9)*.31,.03,Math.sin(i*.9)*.31)}
  flames=[0xff5a14,0xff9a3c,0xffe0a0].map((c,i)=>{const m=new THREE.Mesh(new THREE.ConeGeometry(.19-i*.05,.6-i*.14,5),new THREE.MeshBasicMaterial({color:c}));m.position.y=.33-i*.06;fire.add(m);return m})}
function pitchCamp(from){
  const b=Math.ceil((from+9)/CH)*CH,c=b+.75;camps.push(c);if(camps.length>400)camps.shift();
  for(const n of[...chunks.keys()])if(n*CH>=b-.01)drop(n);
  seatX=c+1;const z=trail(seatX);camp.position.set(seatX,profile(seatX),z);
  camp.getObjectByName('tent').position.set(2.05,0,trail(seatX+2.05)-z-.7);camp.visible=true}

/* ---------- Lointains ---------- */
const VIEW=-.785; // cap de la caméra
const sky=new THREE.Mesh(new THREE.SphereGeometry(420,24,16),new THREE.ShaderMaterial({side:THREE.BackSide,depthWrite:false,fog:false,uniforms:{q:{value:0},s:{value:0}},
  vertexShader:'varying vec3 d;void main(){d=normalize(position);gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
  fragmentShader:'varying vec3 d;uniform float q,s;void main(){float t=smoothstep(-.1,.2,normalize(d).y);float l=mix(mix(mix(.86,.36,t),.62,s),mix(.17,.03,t),q);gl_FragColor=vec4(vec3(.94,1.,1.06)*l,1.);}'}));
scene.add(sky);
seed=5;
const far=new THREE.Group();scene.add(far);
for(let i=0;i<56;i++){
  const a=i/56*6.2832+(hash(i,1)-.5)*.08, dist=120+hash(i,2)*170, h=44+hash(i,3)*46, g=new THREE.ConeGeometry(h*(.8+hash(i,4)*.4),h,13,8),p=g.attributes.position;
  for(let k=0;k<p.count;k++){const y=p.getY(k),f=1-(y/h+.5),s=Math.round(Math.atan2(p.getZ(k),p.getX(k))*13),r=1+(hash(s+i*7,Math.round(y))-.5)*.62;
    p.setXYZ(k,p.getX(k)*r,y+(hash(s,i+Math.round(y))-.5)*h*.12*(f>.02?1:0),p.getZ(k)*r)}
  const f=flat(g),q=f.attributes.position,c=[];
  for(let k=0;k<q.count;k+=3){const y=(q.getY(k)+q.getY(k+1)+q.getY(k+2))/3/h,s=y>.2+(hash(k,i)-.5)*.34?.74:.3+hash(k+1,i)*.1;for(let z=0;z<3;z++)c.push(s*.95,s,s*1.05)}
  f.setAttribute('color',new THREE.Float32BufferAttribute(c,3));
  const m=new THREE.Mesh(f,lam(0xffffff,{vertexColors:true}));m.position.set(-Math.sin(a)*dist,h/2-60,-Math.cos(a)*dist);m.rotation.y=hash(i,6)*6;far.add(m)}
{const g=new THREE.PlaneGeometry(900,900,56,56);g.rotateX(-Math.PI/2);const p=g.attributes.position;
  for(let k=0;k<p.count;k++)p.setY(k,noise(p.getX(k)*.03+50,p.getZ(k)*.03+50)*16);
  const m=new THREE.Mesh(flat(g),lam(0xe8eef2));m.position.y=-46;far.add(m)}
const disc=new THREE.Mesh(new THREE.CircleGeometry(24,36),new THREE.MeshBasicMaterial({color:0xffffff,fog:false}));scene.add(disc);
const dots=(n,f,mat)=>{const a=[];for(let i=0;i<n;i++)a.push(...f(i));const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(a,3));const p=new THREE.Points(g,new THREE.PointsMaterial({sizeAttenuation:false,transparent:true,fog:false,...mat}));p.frustumCulled=false;scene.add(p);return p};
const stars=dots(900,i=>{const a=hash(i,11)*6.28,y=-.02+hash(i,12)*.6,r=Math.sqrt(1-y*y)*400;return[Math.cos(a)*r,y*400,Math.sin(a)*r]},{color:0xffffff,size:1.5,opacity:0});
const FN=700,fl=[...Array(FN)].map((_,i)=>[hash(i,21),hash(i,22),hash(i,23),.6+hash(i,24)]);
const flakes=dots(FN,()=>[0,0,0],{color:0xffffff,size:1.6});

/* ---------- Lumières ---------- */
const hemi=new THREE.HemisphereLight(0xcfe2f0,0x4a5a68,.62);scene.add(hemi);
const sun=new THREE.DirectionalLight(0xffffff,1);sun.castShadow=true;sun.shadow.mapSize.set(1536,1536);sun.shadow.bias=-.002;sun.shadow.normalBias=.04;
Object.assign(sun.shadow.camera,{left:-13,right:13,top:13,bottom:-13,near:1,far:70});scene.add(sun,sun.target);
const fireLight=new THREE.PointLight(0xff7a2a,0,8,1.5);scene.add(fireLight);

/* ---------- Randonneur ---------- */
const C={jacket:0xe84d14,pants:0x26343f,boot:0x161d25,glove:0x1b242d,skin:0xc98a63,hat:0x1c2832,pack:0xffc163,strap:0x141b22};
const man=new THREE.Group();scene.add(man);const body=new THREE.Group();man.add(body);
const lathe=(pts,c)=>{const m=mesh(new THREE.LatheGeometry(pts.map(p=>new THREE.Vector2(p[0],p[1])),8),c,body);m.scale.z=.7;return m};
lathe([[0,-.1],[.13,-.08],[.165,.02],[.155,.1]],C.pants);
lathe([[.172,.0],[.17,.12],[.165,.2],[.195,.38],[.205,.46],[.16,.53],[.07,.58],[0,.58]],C.jacket);
lathe([[.06,.54],[.1,.59],[.09,.65],[0,.65]],C.jacket);
const box=(w,h,d,c,x,y,z)=>{const b=mesh(new THREE.BoxGeometry(w,h,d),c,body);b.position.set(x,y,z);return b};
const pack=mesh(new THREE.CylinderGeometry(.175,.2,.56,7),C.pack,body);pack.scale.z=.85;pack.position.set(0,.33,-.28);
const lid=mesh(new THREE.CylinderGeometry(.12,.19,.12,7),0xd9822e,body);lid.scale.z=.85;lid.position.set(0,.67,-.28);
box(.25,.2,.09,0xd9822e,0,.2,-.46);
const mat=mesh(new THREE.CylinderGeometry(.085,.085,.5,8),0xe6edf0,body);mat.rotation.z=Math.PI/2;mat.position.set(0,.82,-.28);
const mat2=mesh(new THREE.CylinderGeometry(.07,.07,.42,8),0x3b5568,body);mat2.rotation.z=Math.PI/2;mat2.position.set(0,-.02,-.28);
for(const s of[-1,1]){box(.045,.42,.035,C.strap,s*.11,.34,.13);box(.045,.04,.26,C.strap,s*.11,.55,.01)}
const head=new THREE.Group();head.position.set(0,.66,.02);body.add(head);
const skull=mesh(new THREE.IcosahedronGeometry(.1,1),C.skin,head);skull.scale.set(.92,1.16,1);skull.position.y=.09;
const hat=mesh(new THREE.SphereGeometry(.125,8,4,0,6.2832,0,1.6),C.hat,head);hat.scale.set(.95,1.05,1.05);hat.position.set(0,.12,-.012);hat.rotation.x=-.1;
const limb=(r1,r2,len,c)=>{const g=new THREE.CylinderGeometry(r2,r1,len,6);g.translate(0,len/2,0);return mesh(g,c,man)};
const joint=(r,c)=>mesh(new THREE.IcosahedronGeometry(r,0),c,man);
const ARM=[.31,.29],LEG=[.45,.45],UP=V(0,1,0);
const limbs=[0,1,2,3].map(i=>{const s=i%2?1:-1,arm=i<2,L=arm?ARM:LEG;
  const o={s,arm,L,root:arm?V(s*.2,.46,0):V(s*.095,-.03,0),a:arm?limb(.07,.055,L[0],C.jacket):limb(.092,.068,L[0],C.pants),b:arm?limb(.056,.04,L[1],C.jacket):limb(.068,.05,L[1],C.pants),
    j:joint(arm?.057:.072,arm?C.jacket:C.pants),r:joint(arm?.082:.096,arm?C.jacket:C.pants)};
  if(arm){o.end=joint(.052,C.glove);const g=new THREE.CylinderGeometry(.017,.014,1,4);g.translate(0,.5,0);o.pole=mesh(g,0xf2f5f6,man)}
  else{o.end=new THREE.Group();man.add(o.end);const b=mesh(new THREE.BoxGeometry(.105,.09,.26),C.boot,o.end);b.position.set(0,-.015,.05);const k=mesh(new THREE.CylinderGeometry(.06,.058,.12,6),C.boot,o.end);k.position.y=.06}
  return o});
function solve(o,target,q,hip,bend){
  const A=o.root.clone().applyQuaternion(q).add(hip),d=target.clone().sub(A),[l1,l2]=o.L,len=clamp(d.length(),.12,l1+l2-.004);d.normalize();
  const T=A.clone().addScaledVector(d,len),pole=bend.clone().applyQuaternion(q);pole.addScaledVector(d,-pole.dot(d)).normalize();
  const c=(l1*l1+len*len-l2*l2)/(2*len),J=A.clone().addScaledVector(d,c).addScaledVector(pole,Math.sqrt(Math.max(0,l1*l1-c*c)));
  o.r.position.copy(A);o.a.position.copy(A);o.a.quaternion.setFromUnitVectors(UP,J.clone().sub(A).normalize());
  o.j.position.copy(J);o.b.position.copy(J);o.b.quaternion.setFromUnitVectors(UP,T.clone().sub(J).normalize());o.end.position.copy(T);return T}

/* pas : chaque pied, et chaque bâton, reste planté puis avance */
const STR=1.2;
const plant=(i,k,p,side)=>steps[i+'_'+k]||(steps[i+'_'+k]=(()=>{const x=(k-p)*STR+STR/4,z=trail(x)+side;return V(x,groundY(x,z),z)})());
function step(i,x,p,side,lift){const u=x/STR+p,k=Math.floor(u),e=ss(.5,.95,u-k),v=plant(i,k,p,side).clone().lerp(plant(i,k+1,p,side),e);v.y+=Math.sin(Math.PI*e)*lift;return v}

const SN=11,scarfG=new THREE.BufferGeometry(),lastStep=[0,0];let gust=0,printN=0;
scarfG.setAttribute('position',new THREE.BufferAttribute(new Float32Array(SN*6),3));{const ix=[];for(let i=0;i<SN-1;i++)ix.push(i*2,i*2+1,i*2+2,i*2+1,i*2+3,i*2+2);scarfG.setIndex(ix)}
const scarf=new THREE.Mesh(scarfG,new THREE.MeshBasicMaterial({color:0xf0561a,side:THREE.DoubleSide}));scarf.frustumCulled=false;scene.add(scarf);
const PN=44,prints=new THREE.InstancedMesh(new THREE.BoxGeometry(.3,.02,.13),lam(0x587484),PN),dummy=new THREE.Object3D();prints.frustumCulled=false;scene.add(prints);
dummy.scale.setScalar(0);dummy.updateMatrix();for(let i=0;i<PN;i++)prints.setMatrixAt(i,dummy.matrix);dummy.scale.setScalar(1);

/* ---------- Rendu tramé (Bayer 8×8, deux rampes de couleurs) ---------- */
const canvas=document.getElementById('view');let renderer;
try{renderer=new THREE.WebGLRenderer({canvas,antialias:false,powerPreference:'low-power'})}catch(e){post2flutter('error',{message:'webgl'});throw e}
renderer.setPixelRatio(1);renderer.shadowMap.enabled=true;renderer.shadowMap.type=THREE.BasicShadowMap;
const rt=new THREE.WebGLRenderTarget(4,4,{minFilter:THREE.NearestFilter,magFilter:THREE.NearestFilter});
const ramp=a=>a.map(c=>new THREE.Color(c));
const post=new THREE.ShaderMaterial({depthTest:false,uniforms:{t:{value:rt.texture},
  cold:{value:ramp(['#0d1620','#22384a','#4c6c80','#8fabb8','#c9d8dc','#f1f3ee'])},warm:{value:ramp(['#1d1016','#5e2418','#b8421a','#ff7a35','#ffb870','#fff0cf'])}},
  vertexShader:'varying vec2 u;void main(){u=uv;gl_Position=vec4(position.xy,0.,1.);}',
  fragmentShader:`varying vec2 u;uniform sampler2D t;uniform vec3 cold[6];uniform vec3 warm[6];
  float b2(vec2 a){a=floor(a);return fract(a.x*.5+a.y*a.y*.75);}
  float b8(vec2 a){return b2(a*.25)*.0625+b2(a*.5)*.25+b2(a);}
  void main(){vec3 c=texture2D(t,u).rgb;float l=pow(clamp(dot(c,vec3(.34,.5,.16)),0.,1.),.82);
    bool w=c.r>c.b*1.3+.02;if(w)l=clamp(l*1.12+.04,0.,1.);
    float k=floor(l*5.+b8(gl_FragCoord.xy)*.94+.03);vec3 o=w?warm[0]:cold[0];
    for(int i=1;i<6;i++)if(float(i)<=k)o=w?warm[i]:cold[i];gl_FragColor=vec4(o,1.);}`});
const postScene=new THREE.Scene(),quad=new THREE.Mesh(new THREE.PlaneGeometry(2,2),post);quad.frustumCulled=false;postScene.add(quad);
const flatCam=new THREE.Camera(),cam=new THREE.PerspectiveCamera(24,1,3,760);

const GRAIN=1.25;let fit=28; // grain fin : pixels CSS par pixel rendu
const FOV=24,EL=.035;
function resize(){
  const w=Math.max(2,Math.round(innerWidth/GRAIN)),h=Math.max(2,Math.round(innerHeight/GRAIN));
  renderer.setSize(w,h,false);rt.setSize(w,h);cam.aspect=w/h;cam.clearViewOffset();
  const k=2*Math.tan(FOV*Math.PI/360);fit=Math.max(SPAN*.707/.64/(k*cam.aspect),SPAN*.57/.42/k);
  cam.updateProjectionMatrix()}
addEventListener('resize',()=>{resize();if(started)draw()});

/* ---------- Animation ---------- */
let windX=0,windY=0,arrived=false,x=0,m=0,night=0,storm=0,face=1,prog=0,speed=0,az=0,azGoal=0,last=0,look=null;
const qe=(a,b,c)=>new THREE.Quaternion().setFromEuler(new THREE.Euler(a,b,c,'YXZ'));
const ELBOW=s=>V(s*.7,-.6,-.7),KNEE=s=>V(s*.12,.1,1);
const full=()=>S.mode==='walk'&&S.done.length>0&&count()===S.done.length;
function update(ms){
  const dt=Math.min(.05,(ms-last)/1000||.016),t=ms/1000;last=ms;const calm=still.matches,done=full(),bad=S.mode==='storm',home=bad&&camp.visible&&seatX<=x+.05,rest=done||home;
  /* il marche sans arrêt ; seul le bivouac l'arrête */
  if(done&&(!camp.visible||seatX<x-.01))pitchCamp(x);
  if(!rest&&m>0)m=calm?0:Math.max(0,m-dt/1.2);
  else if(rest&&calm){x=seatX;m=1;stream(x,true)}
  else{const d=seatX-x,want=home?-Math.min(1.35,-d*2.2+.12):rest?Math.min(Math.max(1.15,Math.min(2.1,d/4)),d*2.2+.12):bad?-1.35:1.05;
    speed=calm?0:speed+clamp(want-speed,-dt*2.4,dt*2.4);
    if(rest&&Math.abs(d)<=Math.abs(speed*dt)+.004){x=seatX;speed=0;m=Math.min(1,m+dt/1.8)}
    else{ // l'élan vient par à-coups : il transfère son poids, puis pousse
      const k=Math.sin(Math.PI*2*(x/STR+.1))**2;x+=speed*dt*(.3+1.5*k)}
    const f=bad?-1:1;face=calm?f:face+clamp(f-face,-dt*2.6,dt*2.6)}
  stream(x);if((m===1)!==arrived){arrived=m===1;if(arrived)post2flutter('arrivedAtCamp')}
  const ease=(a,b,r)=>calm?b:a+(b-a)*Math.min(1,dt*r);
  night=ease(night,done&&seatX-x<4?1:0,.9);storm=ease(storm,bad?1:0,1.6);prog=ease(prog,bad?0:share(),.55);
  /* marche */
  const feet=[step(2,x,.1,.12,.3),step(3,x,.6,-.12,.3)],tips=[step(0,x,.62,.42,.16),step(1,x,.12,-.42,.16)];
  const cyc=(x/STR+.1)*Math.PI*2,heavy=Math.cos(cyc)**2*(1-m),sway=Math.sin(cyc)*(1-m),up=ss(-.2,1,face),glance=ss(.72,.95,Math.sin(t*.55))*(1-m),w=ss(0,1,m),g=gy(x),low=Math.min(feet[0].y,feet[1].y);
  const hip=V(x,Math.min(g+.85,low+.98)-.1*heavy+.02,trail(x)+.055*sway*face),yaw=Math.PI/2*face;
  let q=qe(mix(.14,.52,up)+.14*heavy-.1*glance+.05*storm,yaw+.13*sway,.085*sway);
  const tg=[0,1].map(i=>{const s=i?1:-1,tip=tips[face>0?i:1-i].clone().sub(hip),f=clamp((tip.x*Math.sign(face||1))*.62,-.24,.4);return V(s*.31,.2+f*.42,.2+f).applyQuaternion(q).add(hip)});
  const ft=feet.map(p=>p.clone().add(V(0,.07,0)));if(face<0)ft.reverse();
  if(w>0){ // assis sur la pierre, face à la vallée
    const Y=camp.position.y,H=V(seatX+.02,Y+.44+Math.sin(t*1.5)*.005,camp.position.z-.04),Q=qe(.16,mix(yaw,-.5,w),0);hip.lerp(H,w);q.slerp(Q,w);
    const L=[V(-.13,.1,.4),V(.13,.1,.4)].map(p=>p.applyQuaternion(q).add(hip));tg.forEach((p,i)=>p.lerp(L[i],w));
    [V(-.13,0,.5),V(.14,0,.56)].forEach((p,i)=>{p.applyQuaternion(qe(0,mix(yaw,-.5,w),0)).add(H);p.y=Y+.08;ft[i].lerp(p,w)})}
  body.position.copy(hip);body.quaternion.copy(q);head.rotation.set(mix(.02-.8*glance+.1*heavy,-.05,w),m>.9?Math.sin(t*.35)*.35:-.1*sway,-.06*sway);
  limbs.forEach((o,i)=>{const T=solve(o,o.arm?tg[i]:ft[i-2],q,hip,o.arm?ELBOW(o.s):KNEE(o.s));
    if(o.arm){const tip=tips[face>0?i:1-i].clone(),d=tip.sub(T);o.pole.visible=w<.5;o.pole.position.copy(T).addScaledVector(d.clone().normalize(),-.12);o.pole.scale.y=d.length()+.12;o.pole.quaternion.setFromUnitVectors(UP,d.normalize())}
    else o.end.quaternion.copy(qe(0,mix(yaw,-.5,w),0))});
  [...cairns].forEach(c=>{if(c.gone){c.t=calm?0:c.t-dt*1.4;if(c.t<=0)return dropCairn(c)}else if(x>c.x-1.5)c.t=calm?1:Math.min(1,c.t+dt*.9);c.stones.forEach((s,k)=>{const v=ss(k*.2,k*.2+.36,c.t)+.001;s.scale.set(1.15*v,.55*v,v)})});
  if(camp.visible&&Math.abs(seatX-x)>16&&seatX<x)camp.visible=false;
  /* écharpe dans le vent, venu du sommet */
  gust=calm?0:.5+.5*Math.sin(t*.7)*Math.sin(t*.31+1);const nk=V(0,.6,-.05).applyQuaternion(q).add(hip),sp=scarfG.attributes.position,blow=mix(mix(.62,1,gust),.25,w)+storm*.2;
  for(let i=0;i<SN;i++){const l=i*.155,a=i/SN*.2,wv=calm?0:Math.sin(t*(6+3*gust)-i*.85)*a,px=nk.x-l*blow*.95,py=nk.y+.05-l*(1.05-blow)*.55+wv,pz=nk.z+.3*ss(0,2,i)+Math.cos(t*4.3-i*.7)*a*.7;
    sp.setXYZ(i*2,px,py+.06,pz);sp.setXYZ(i*2+1,px,py-.06,pz+.03)}sp.needsUpdate=true;
  [2,3].forEach((i,n)=>{const p=n?.6:.1,k=Math.floor(x/STR+p);if(k!==lastStep[n]){lastStep[n]=k;const f=plant(i,k,p,n?-.12:.12);
    dummy.position.copy(f).add(V(0,.015,0));dummy.rotation.z=Math.atan((profile(f.x+.15)-profile(f.x-.15))/.3);dummy.updateMatrix();prints.setMatrixAt(printN++%PN,dummy.matrix);prints.instanceMatrix.needsUpdate=true}});
  /* ambiance */
  const n=night;sky.material.uniforms.q.value=n;sky.material.uniforms.s.value=storm;
  const f=mix(1,.8,storm);scene.fog.color.setRGB(mix(.76,.1,n)*f,mix(.81,.12,n)*f,mix(.86,.16,n)*f);scene.fog.near=mix(34,fit*.6,storm);scene.fog.far=mix(330,fit*2.6,storm);
  hemi.intensity=mix(mix(.62,.66,storm),.25,n);sun.intensity=mix(mix(1.02,.35,storm),.34,n);stars.material.opacity=ss(.4,1,n);stars.visible=n>.4;disc.visible=storm<.4;
  fireLight.position.copy(camp.position).add(V(-.35,.75,1.3));fireLight.intensity=n*(1.15+(calm?0:Math.sin(t*11)*.1+Math.sin(t*17.3)*.08));
  flames.forEach((o,i)=>{const s=calm?1:1+Math.sin(t*(9+i*3)+i)*.14;o.visible=n>.03;o.scale.set(n+.01,s*n+.01,n+.01);o.rotation.y=t*(1+i)});
  /* caméra : pente entière, ou proche du randonneur */
  azGoal=clamp(azGoal,-.55,.6);az=ease(az,azGoal,5);
  const A=VIEW+az+(calm?0:Math.sin(t*.14)*.02),D=fit,u=mix(-SPAN*.5,SPAN*.38,prog),yy=(profile(x-1.2)+profile(x)*2+profile(x+1.2))/4;
  const goal=V(x-u,yy-u*GRADE+1.25-.035*heavy,trail(x)*.4);if(look&&!calm){look.x=goal.x;look.y+=(goal.y-look.y)*Math.min(1,dt*3);look.z=goal.z}else look=goal.clone();
  const e=EL,cx=look.x,cz=look.z;
  cam.position.set(cx+Math.sin(A)*Math.cos(e)*D,look.y+Math.sin(e)*D,cz+Math.cos(A)*Math.cos(e)*D);cam.lookAt(cx,look.y,cz);
  const sq=Math.round(x/2)*2;sun.target.position.set(sq,profile(sq),0);sun.position.set(sq-19,profile(sq)+24,3);
  far.position.set(look.x,look.y-3,look.z);far.rotation.y=-x*.0016;
  sky.position.copy(cam.position);stars.position.copy(cam.position);
  const da=VIEW+.02;disc.scale.setScalar(mix(1,.42,night));disc.position.copy(cam.position).add(V(-Math.sin(da)*330,mix(3,20,night),-Math.cos(da)*330));disc.lookAt(cam.position);
  if(!calm){windX+=dt*(mix(.03,.07,gust)+storm*.12)*(1-.7*m);windY+=dt*mix(.03,.08,storm)}
  const fa=flakes.geometry.attributes.position,vis=Math.round(mix(230,FN,storm)*(1-.5*night)),wr=v=>v-Math.floor(v),R=D*.62;
  for(let i=0;i<vis;i++){const a=fl[i],k=a[3];fa.setXYZ(i,look.x+(wr(a[0]-windX*k-look.x/(R*1.6))-.5)*R*1.6,look.y+(wr(a[1]-windY*k)-.5)*R*1.3,look.z+1+a[2]*R*.7)}
  fa.needsUpdate=true;flakes.geometry.setDrawRange(0,vis);
}
function draw(){renderer.setRenderTarget(rt);renderer.render(scene,cam);renderer.setRenderTarget(null);renderer.render(postScene,flatCam)}

/* ---------- Boucle : 30 images/s au plus, à l'arrêt quand Flutter le demande ---------- */
const MIN_GAP=30; // un peu moins que 33 ms, pour tomber juste à 60, 90 et 120 Hz
let loop=0,started=false,paused=false,measure=null;
function tick(ms){
  loop=requestAnimationFrame(tick);if(ms-last<MIN_GAP)return;
  const t0=performance.now();update(ms);draw();
  if(measure){measure.n++;measure.cpu+=performance.now()-t0;const d=ms-measure.from;
    if(d>=2000){post2flutter('stats',{fps:measure.n*1000/d,cpuMs:measure.cpu/measure.n});measure={from:ms,n:0,cpu:0}}}}
function run(){cancelAnimationFrame(loop);if(!started||paused)return;
  last=performance.now();if(measure)measure={from:last,n:0,cpu:0};loop=requestAnimationFrame(tick)}

function newLand(){for(const n of[...chunks.keys()])drop(n);for(const c of[...cairns])dropCairn(c);camps.length=0;camp.visible=false;for(const o of[gyCache,steps])for(const k in o)delete o[k];
  seed=S.seed;x=0;stream(0,true);look=null}
const fade=f=>{canvas.style.opacity=0;setTimeout(()=>{f();canvas.style.opacity=1},still.matches?0:520)};

/* ---------- Pont ---------- */
function setState(next){
  const old={...S};Object.assign(S,next,{done:next.done.map(Boolean)});
  if(!started){ // premier état : montré tel quel, sans animation
    started=true;newLand();prog=S.mode==='storm'?0:share();storm=S.mode==='storm'?1:0;
    if(full()){pitchCamp(0);x=seatX;m=night=1;stream(x,true)}
    resize();run();return}
  if(!full()&&S.mode==='walk')arrived=false; // recoché aussitôt, le bivouac sera annoncé de nouveau
  if(S.seed!==old.seed)return fade(newLand);
  if(S.day!==old.day){cairns.forEach(c=>c.habit=-1);return} // les cairns de la veille restent en place
  S.done.forEach((on,i)=>{if(on===!!old.done[i])return;
    if(!on)cairns.forEach(c=>{if(c.habit===i)c.gone=true});
    else if(!full())addCairn(i)})}
window.kairno={setState,
  pause(){paused=true;cancelAnimationFrame(loop)},
  resume(){paused=false;run()},
  stats(on){measure=on?{from:performance.now(),n:0,cpu:0}:null}};

let drag=null;canvas.onpointerdown=e=>{drag=e.clientX;canvas.setPointerCapture(e.pointerId)};
canvas.onpointermove=e=>{if(drag!==null){azGoal-=(e.clientX-drag)*.004;drag=e.clientX}};canvas.onpointerup=canvas.onpointercancel=()=>drag=null;
post2flutter('ready');
}

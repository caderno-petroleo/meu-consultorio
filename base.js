'use strict';
/* Guarda local (IndexedDB) e sincronização com o Supabase. Aqui só passam dados já criptografados pelo app.js. */
window.Base=(()=>{
const SITE='https://qrhdzrgdsbbvpjqivcgx.supabase.co',CHAVE='sb_publishable_xrBjqNCHuIzHs1kH364XSw_BFLPIcum'; // chave pública, feita para o navegador
const est={email:'',quando:0,erro:'',pend:0,ocupado:false};let L=[],aviso=()=>{},tS,tF,ses;
const canal='BroadcastChannel'in window?new BroadcastChannel('consultorio'):null;
const abre=new Promise((ok,no)=>{const r=indexedDB.open('meu-consultorio',2);r.onupgradeneeded=x=>{const d=r.result;if(x.oldVersion<1){d.createObjectStore('docs',{keyPath:'id'});d.createObjectStore('meta',{keyPath:'k'});d.createObjectStore('conf',{keyPath:'n',autoIncrement:true})}if(x.oldVersion<2)d.createObjectStore('arq',{keyPath:'id'})};r.onblocked=()=>{const x=document.querySelector('#ent');if(x)x.textContent='Feche as outras abas do app para concluir a atualização.'};r.onsuccess=()=>{r.result.onversionchange=()=>{r.result.close();location.reload()};ok(r.result)};r.onerror=()=>no(r.error)});
const tx=async(s,m,f)=>{const d=await abre;return new Promise((ok,no)=>{const t=d.transaction(s,m);let v;f(t.objectStore([].concat(s)[0]),x=>v=x,t);t.oncomplete=()=>ok(v);t.onerror=t.onabort=()=>no(t.error||Error('Falha ao gravar no aparelho'))})};
const todos=s=>tx(s,'readonly',(o,r)=>{o.getAll().onsuccess=e=>r(e.target.result)});
const um=(s,k)=>tx(s,'readonly',(o,r)=>{o.get(k).onsuccess=e=>r(e.target.result)});
const meta=async k=>(await um('meta',k))?.v,poeMeta=(k,v)=>tx('meta','readwrite',o=>{o.put({k,v})});
const snap=async()=>{const a=await todos('docs');est.pend=a.filter(x=>x.suj).length+(await todos('arq')).filter(x=>x.suj).length;return{docs:a.filter(x=>!x.del).map(x=>({id:x.id,exists:true,data:()=>x.v})),metadata:{fromCache:false}}};
const toca=(fora)=>{clearTimeout(tF);tF=setTimeout(async()=>{const s=await snap();L.forEach(f=>f(s));aviso()},30);if(!fora)canal?.postMessage(1)};
if(canal)canal.onmessage=()=>toca(true);
const muda=(id,v,del)=>tx('docs','readwrite',o=>{o.get(id).onsuccess=e=>{const a=e.target.result;o.put({id,v,del:!!del,mod:Math.max(Date.now(),(a?.mod||0)+1),suj:1,srv:a?.srv})}}).then(()=>{toca();agenda()});
const doc=p=>{const id=p.split('/').pop();return{get:async()=>{const x=await um('docs',id);return{exists:!!x&&!x.del,data:()=>x?.v}},set:v=>muda(id,v),delete:()=>muda(id,{},true)}};
const agenda=()=>{clearTimeout(tS);tS=setTimeout(sincroniza,2500)};

/* conta */
const pede=async(c,o={},livre)=>{const r=await fetch(SITE+c,{...o,headers:{apikey:CHAVE,'Content-Type':'application/json',...(livre?{}:{Authorization:'Bearer '+ses.access_token}),...o.headers}});const t=await r.text();let j=null;try{j=t?JSON.parse(t):null}catch{}if(!r.ok){const x=Error(j?.msg||j?.message||j?.error_description||'Erro '+r.status);x.st=r.status;x.cod=j?.error_code||j?.code;throw x}return j};
const guarda=async s=>{ses=s?{access_token:s.access_token,refresh_token:s.refresh_token,ate:Date.now()+s.expires_in*1e3,email:s.user?.email||ses?.email,uid:s.user?.id||ses?.uid}:null;est.email=ses?.email||'';await poeMeta('ses',ses)};
const fresca=async()=>{ses=await meta('ses');if(!ses)return false;est.email=ses.email;if(ses.ate<Date.now()+6e4)try{await guarda(await pede('/auth/v1/token?grant_type=refresh_token',{method:'POST',body:JSON.stringify({refresh_token:ses.refresh_token})},1))}catch(x){if(x.st>=400&&x.st<500){await guarda(null);throw Error('A conexão expirou. Conecte de novo em Ajustes.')}throw x}return true};
const PT={invalid_credentials:'E-mail ou senha da conta incorretos.',email_not_confirmed:'Confirme o e-mail antes de entrar. Veja sua caixa de entrada.',user_already_exists:'Já existe uma conta com esse e-mail. Use Entrar.',weak_password:'Escolha uma senha mais forte.',signup_disabled:'Novos cadastros estão desligados.',over_email_send_rate_limit:'Muitas tentativas. Espere um pouco e tente de novo.'};
const trad=x=>Error(PT[x.cod]||(x instanceof TypeError?'Sem conexão com a internet.':x.message));
const dono=async()=>{const d=await meta('dono');if(d&&d!==ses.uid){await guarda(null);throw Error('Este aparelho já está ligado a outra conta.')}await poeMeta('dono',ses.uid)};
const entrar=async(email,password)=>{try{await guarda(await pede('/auth/v1/token?grant_type=password',{method:'POST',body:JSON.stringify({email,password})},1))}catch(x){throw trad(x)}await dono();await sincroniza();if(est.erro)throw Error(est.erro)};
const criar=async(email,password)=>{let r;try{r=await pede('/auth/v1/signup',{method:'POST',body:JSON.stringify({email,password})},1)}catch(x){throw trad(x)}if(!r.access_token)return false;await guarda(r);await dono();await sincroniza();if(est.erro)throw Error(est.erro);return true};
const sair=async()=>{try{if(await fresca())await pede('/auth/v1/logout?scope=local',{method:'POST'})}catch{}await guarda(null);aviso()};

/* sincronização: baixa, resolve e envia */
const aplica=r=>tx(['docs','conf'],'readwrite',(_,ret,t)=>{const o=t.objectStore('docs'),c=t.objectStore('conf');o.get(r.id).onsuccess=e=>{const a=e.target.result;if(a&&a.srv===r.srv)return;
 if(r.id==='cofre'&&a&&a.v?.kid!==r.dados.kid){ret('cofre');return}
 const novo={id:r.id,v:r.dados,del:r.apagado,mod:r.mod,srv:r.srv};
 if(a?.suj){if(a.v?.ct&&a.v.ct===r.dados.ct){o.put(novo);return}const ganha=r.mod>a.mod,p=ganha?{v:a.v,del:a.del}:{v:r.dados,del:r.apagado};if(!p.del&&r.id!=='cofre')c.add({id:r.id,v:p.v,em:Date.now()});o.put(ganha?novo:{...a,srv:r.srv})}else o.put(novo);ret('mudou')}});
const ciclo=async()=>{if(!await fresca())return;let cur=await meta('cur'),ult=cur?new Date(Date.parse(cur)-12e4).toISOString():'1970-01-01T00:00:00Z',mud=false;
 for(;;){const p=await pede('/rest/v1/registros?select=id,dados,mod,apagado,srv&order=srv.asc&limit=500&srv=gt.'+encodeURIComponent(ult));for(const r of p){const x=await aplica(r);if(x==='cofre')throw Error('Esta conta já guarda outro consultório, com outra senha. Nada foi misturado.');if(x)mud=true;ult=r.srv}if(p.length<500){if(p.length)await poeMeta('cur',ult);break}}
 if(mud)toca();
 const s=(await todos('docs')).filter(x=>x.suj).sort((a,b)=>(b.id==='cofre')-(a.id==='cofre'));
 for(let i=0;i<s.length;i+=100){const q=s.slice(i,i+100),r=await pede('/rest/v1/registros?on_conflict=dono,id&select=id,srv,mod',{method:'POST',headers:{Prefer:'resolution=merge-duplicates,return=representation'},body:JSON.stringify(q.map(x=>({id:x.id,dados:x.v,mod:x.mod,apagado:x.del})))});
  await tx('docs','readwrite',o=>{for(const y of r)o.get(y.id).onsuccess=e=>{const a=e.target.result;a.srv=y.srv;if(a.mod===y.mod)delete a.suj;o.put(a)}})}
 for(const a of(await todos('arq')).filter(x=>x.suj)){const c=ses.uid+'/'+a.id;if(a.del){await arqPede('object/anexos/'+c,{method:'DELETE'},[400,404]);await tx('arq','readwrite',o=>{o.delete(a.id)})}else{await arqPede('object/anexos/'+c,{method:'POST',headers:{'x-upsert':'true','Content-Type':'application/octet-stream'},body:a.b});await tx('arq','readwrite',o=>{o.get(a.id).onsuccess=e=>{const x=e.target.result;if(x&&!x.del){delete x.suj;o.put(x)}}})}}
 est.quando=Date.now();await poeMeta('quando',est.quando)};
/* anexos: bytes já criptografados; sobem para a pasta privada da conta e descem só quando abertos */
const arqPede=async(c,o={},tolera=[])=>{const r=await fetch(SITE+'/storage/v1/'+c,{...o,headers:{apikey:CHAVE,Authorization:'Bearer '+ses.access_token,...o.headers}});if(!r.ok&&!tolera.includes(r.status))throw Error('Não foi possível sincronizar um anexo (erro '+r.status+').');return r};
const arqPoe=(id,b)=>tx('arq','readwrite',o=>{o.put({id,b,suj:1})}).then(()=>{toca();agenda()});
const arqLe=async(id,solto)=>{const a=await um('arq',id);if(a?.b)return a.b;if(!await fresca())throw Error('Este anexo está no outro aparelho. Conecte sua conta para baixar.');const b=await(await arqPede('object/authenticated/anexos/'+ses.uid+'/'+id)).arrayBuffer();if(!solto)await tx('arq','readwrite',o=>{o.put({id,b})});return b};
const arqTira=(id,soAqui)=>tx('arq','readwrite',o=>{soAqui?o.delete(id):o.put({id,del:1,suj:1})}).then(()=>{if(!soAqui)agenda()});
let em;const sincroniza=()=>em||(em=(async()=>{est.ocupado=true;try{const f=()=>ciclo();await(navigator.locks?navigator.locks.request('consultorio-sync',f):f());est.erro=''}catch(x){est.erro=trad(x).message}est.ocupado=false;em=null;await snap();aviso()})());
addEventListener('online',sincroniza);document.addEventListener('visibilitychange',sincroniza);setInterval(()=>{if(!document.hidden)sincroniza()},6e4);
(async()=>{est.quando=await meta('quando')||0;navigator.storage?.persist?.();sincroniza()})();
const rede=async(c,o)=>{try{if(!await fresca())throw Error('Conecte sua conta em Ajustes para usar o diário.');return await pede(c,o)}catch(x){throw trad(x)}};
return{est,rede,arqPoe,arqLe,arqTira,entrar,criar,sair,sincroniza,aoMudar:f=>aviso=f,conflitos:()=>todos('conf'),tiraConflito:n=>tx('conf','readwrite',o=>{o.delete(n)}),
 use:async n=>({db:{doc,collection:()=>({get:snap,onSnapshot:f=>{L.push(f);toca(true)}})},user:{id:async()=>'local'},
 downloads:{save:async({filename,data})=>{const u=URL.createObjectURL(data instanceof Blob?data:new Blob([data])),a=document.createElement('a');a.href=u;a.download=filename;document.body.append(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(u),6e4)}}})[n]}
})();

import {ready} from './config.js';
const allowedRoles=new Set(['student','tutor','ambassador','partner']);
const allowedCities=new Set(['','Teramo',"L'Aquila",'Pescara','Chieti','Online','Altro']);
const allowedSources=new Set(['direct','friend','instagram','tiktok','university','qr','google','whatsapp']);
const reply=(status,message)=>Response.json({message},{status,headers:{'Cache-Control':'no-store','X-Content-Type-Options':'nosniff'}});
export async function onRequestPost({request,env}){
 if(!ready(env))return reply(503,'Adesioni non disponibili');
 const url=new URL(request.url);
 if(url.origin!==env.PUBLIC_ORIGIN||request.headers.get('Origin')!==env.PUBLIC_ORIGIN)return reply(403,'Richiesta non consentita');
 if(!request.headers.get('content-type')?.toLowerCase().startsWith('application/json'))return reply(415,'Formato non valido');
 const reader=request.body?.getReader();if(!reader)return reply(400,'Richiesta non valida');
 let size=0,bytes=[];try{for(;;){const {done,value}=await reader.read();if(done)break;size+=value.byteLength;if(size>8192){await reader.cancel();return reply(413,'Richiesta troppo grande')}bytes.push(value)}}catch{return reply(400,'Richiesta non valida')}
 let data;try{const buf=new Uint8Array(size);let offset=0;for(const b of bytes){buf.set(b,offset);offset+=b.length}data=JSON.parse(new TextDecoder().decode(buf))}catch{return reply(400,'Richiesta non valida')}
 if(!data||typeof data!=='object'||Array.isArray(data))return reply(400,'Richiesta non valida');
 const email=typeof data.email==='string'?data.email.trim().toLowerCase():'';
 if(email.length>254||!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)||!allowedRoles.has(data.role)||!allowedCities.has(data.city)||data.adult!==true||data.consent!==true||typeof data.token!=='string'||!data.token||data.token.length>2048)return reply(400,'Dati non validi');
 const source=allowedSources.has(data.source)?data.source:'other';
 try{
 const verify=await fetch('https://challenges.cloudflare.com/turnstile/v0/siteverify',{method:'POST',body:new URLSearchParams({secret:env.TURNSTILE_SECRET,response:data.token}),signal:AbortSignal.timeout(8000)});
 if(!verify.ok)return reply(503,'Verifica non disponibile');
 const result=await verify.json();if(!result.success||result.hostname!==url.hostname||result.action!=='ripeti_signup')return reply(403,'Verifica non riuscita');
 await env.RIPETI_DB.prepare('INSERT INTO leads (email,role,city,source,privacy_version,created_at) VALUES (?,?,?,?,?,?) ON CONFLICT(email,role) DO NOTHING').bind(email,data.role,data.city,source,env.PRIVACY_VERSION,new Date().toISOString()).run();
 // Same response for duplicate addresses to avoid disclosing membership.
 return reply(200,'Richiesta ricevuta');
 }catch{return reply(503,'Servizio temporaneamente non disponibile')}
}
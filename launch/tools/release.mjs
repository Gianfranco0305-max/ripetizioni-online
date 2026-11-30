// Usage: node tools/release.mjs https://YOUR-CONFIRMED-DOMAIN.pages.dev
// Run only after editorial, privacy and production configuration review.
import {readFileSync,writeFileSync} from 'node:fs';
const raw=process.argv[2];if(!raw)throw Error('Provide verified HTTPS origin');const origin=new URL(raw);if(origin.protocol!=='https:'||origin.pathname!=='/'||origin.search||origin.hash||origin.username||origin.password)throw Error('Use HTTPS origin only');
const paths=['','journal/','journal/disequazioni.html','journal/dinamica.html','journal/metodo.html'];
for(const p of paths){const f='public/'+(p.endsWith('/')||!p?p+'index.html':p);const html=readFileSync(f,'utf8').replace('content="noindex,follow"','content="index,follow"').replace('</head>','<link rel="canonical" href="'+new URL(p,origin).href+'"></head>');writeFileSync(f,html)}
const urls=paths.map(p=>'<url><loc>'+new URL(p,origin).href.replaceAll('&','&amp;')+'</loc></url>').join('');
writeFileSync('public/sitemap.xml','<?xml version="1.0" encoding="UTF-8"?><urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'+urls+'</urlset>');
writeFileSync('public/robots.txt','User-agent: *\nDisallow: /demo/\nDisallow: /api/\nSitemap: '+new URL('sitemap.xml',origin).href+'\n');

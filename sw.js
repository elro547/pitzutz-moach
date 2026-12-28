/* Always tries the network first, so updates show up at once. The saved copy is used only when there is no connection. */
const C="pm-1",CDN=/^https:\/\/(cdnjs\.cloudflare\.com|cdn\.jsdelivr\.net)\//;
self.addEventListener("install",e=>self.skipWaiting());
self.addEventListener("activate",e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!=C).map(x=>caches.delete(x)))).then(()=>self.clients.claim())));
self.addEventListener("fetch",e=>{const q=e.request,u=new URL(q.url);if(q.method!="GET"||q.headers.has("range"))return;
const own=u.origin==location.origin&&u.pathname.startsWith("/pitzutz-moach/"),key=own?u.origin+u.pathname:q.url;
const put=r=>{if(r&&(r.ok||r.type=="opaque")&&r.status!=206){const c=r.clone();e.waitUntil(caches.open(C).then(s=>s.put(key,c)).catch(()=>{}))}return r};
if(own)e.respondWith(fetch(q.url,{cache:"no-cache",credentials:"same-origin"}).then(put).catch(()=>caches.match(key).then(r=>r||Response.error())));
else if(CDN.test(q.url))e.respondWith(caches.match(key).then(r=>r||fetch(q).then(put)))});

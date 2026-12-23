# AHC Diary
# Copyright (C) 2026 The AHC Diary authors
# SPDX-License-Identifier: GPL-3.0-or-later
# This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

# употреба: shot.sh име "js" [ширина] [височина]
SP=${OUT:-$(mktemp -d)}; export SP; mkdir -p $SP/shot; echo "$SP/shot" >&2
MOCK=$(cd "$(dirname "$0")/.." && pwd)/index.html; export MOCK
python3 - "$1" "$2" <<'E'
import sys
import os;SP=os.environ['SP']+'/'
s=open(os.environ['MOCK']).read()
h='''<style>*{animation:none!important}</style><script>window.print=()=>{};window.out=[];window.addEventListener('error',e=>out.push(e.message));window.A=document.querySelector('#app');
window.chk=n=>{const s=A.querySelector('.scr');if(s&&s.scrollWidth>s.clientWidth+1)out.push('OVER '+n+' '+s.scrollWidth);if(/undefined|NaN/.test(A.innerHTML))out.push('UNDEF '+n);if(window.col)col()};
window.c=(a,v)=>{const b=[...A.querySelectorAll('[data-a="'+a+'"]')].find(b=>v===undefined||b.dataset.v==String(v));if(!b)return out.push('MISS '+a+v);b.dispatchEvent(new MouseEvent('click',{bubbles:true}));chk(a+v)};
window.j=v=>{document.querySelector('[data-j="'+v+'"]').click();chk(v)};window.lang=l=>document.querySelector('[data-l='+l+']').click();window.set=(i,v)=>{const e=A.querySelector('#f-'+i);if(!e)return out.push('NOF '+i);e.value=v;e.dispatchEvent(new Event('input',{bubbles:true}))};
window.snap=l=>{const g=document.createElement('div');g.style.cssText='position:absolute;inset:0;z-index:99;background:#889;display:flex;gap:14px;padding:10px;align-items:flex-start';for(const f of l){f();const k=A.cloneNode(true);k.removeAttribute('id');k.style.cssText='width:374px;height:auto;flex:none;border-radius:20px';const s=k.querySelector('.scr');if(s)s.style.overflow='visible';g.append(k)}document.body.append(g)};
setTimeout(()=>{'''+sys.argv[2]+''';const d=document.createElement('pre');d.id='RES';d.textContent=JSON.stringify([...new Set(out)]);document.body.append(d)},300)</script></body>'''
open(SP+'shot/'+sys.argv[1]+'.html','w').write(s.replace('</body>',h))
E
timeout 60 systemd-run --user --scope -q -p MemoryMax=2G -p MemorySwapMax=0 google-chrome --headless --disable-gpu --hide-scrollbars --user-data-dir=$SP/prof --virtual-time-budget=6000 --window-size=${3:-1960},${4:-1500} ${5:---screenshot=$SP/shot/$1.png} "file://$SP/shot/$1.html" 2>/dev/null

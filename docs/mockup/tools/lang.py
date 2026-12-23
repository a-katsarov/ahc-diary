# AHC Diary
# Copyright (C) 2026 The AHC Diary authors
# SPDX-License-Identifier: GPL-3.0-or-later
# This program comes with ABSOLUTELY NO WARRANTY. See LICENSE and LICENSE-EXCEPTIONS.md.

import re,json
import os,tempfile
T=os.path.dirname(os.path.abspath(__file__))+'/'
SP=tempfile.gettempdir()+'/'
p=T+'../index.html';s=open(p).read()
D={}
for l in open(T+'en.txt'):
    l=l.rstrip('\n')
    if '⇒' in l: k,v=l.split('⇒');D[k.strip() if not k.startswith(', ') else k]=v
for k in ['Къпане, вода','Вълнение, стрес','Горещо или студено','Натоварване','Умора, малко сън','Силна светлина','Болест, температура','Пътуване, промяна','Храна, пропуснато ядене','Шум, много хора']:
    D[k[0].lower()+k[1:]]=D[k][0].lower()+D[k][1:]
s=s.replace('aria-label="Екрани"','aria-label="Screens"')
s=re.sub(r'/\*EN\*/const EN=\{.*?\};\n',lambda m:'/*EN*/const EN='+json.dumps(D,ensure_ascii=False).replace('", "','",\n"')+';\n',s,count=1,flags=re.S)
if 'const RX=' not in s:
    s=s.replace("const CY=/[А-Яа-я]/;","const RX=[[/^(.*), от (.+) на (.+)$/,'$1, from $2 to $3'],[/^(.*), беше (.+), става (.+)$/,'$1, was $2, now $3'],[/^(.*), (\\d+) г\\.(.*)$/,'$1, age $2$3']];\nconst CY=/[А-Яа-я]/;",1)
    s=s.replace(" let o=x;for(const k of KEYS)"," let o=x;for(const[a,b]of RX)o=o.replace(a,b);for(const k of KEYS)",1)
    s=s.replace("KEYS=Object.keys(EN).filter(k=>!k.includes('#')&&k.length>1)","KEYS=Object.keys(EN).filter(k=>!k.includes('#'))",1)
    # лентата на страницата да не минава под заглавието
    s=s.replace("calc(50% + 40px) 0,calc(50% - 330px)","calc(50% + 15px) 0,calc(50% - 355px)").replace("calc(50% - 10px) 0,calc(50% - 380px)","calc(50% - 30px) 0,calc(50% - 400px)").replace("calc(50% - 60px) 0,calc(50% - 430px)","calc(50% - 78px) 0,calc(50% - 448px)")
open(p,'w').write(s)
open(SP+'diary-mockup.js','w').write(re.findall(r'<script>(.*?)</script>',s,re.S)[0]);print(len(D))

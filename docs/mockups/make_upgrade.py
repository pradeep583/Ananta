# UX upgrade mockups (proposal). DEMO DATA ONLY. Flat: no blur, glow, gradient, shadow. Run: python make_upgrade.py
import os, subprocess
HERE=os.path.dirname(os.path.abspath(__file__)); OUT=os.path.join(HERE,'src2'); os.makedirs(OUT,exist_ok=True)
FONTS='file:///C:/Users/USER/Desktop/gg/flutter/assets/fonts/'
PAL={'light':dict(bg='#EDE9DF',card='#FBF9F4',raise_='#E4DFD2',ink='#161513',mu='#5C574F',ct='#7E776C',dv='#DDD7C9',on='#161513'),
     'dark':dict(bg='#100F0D',card='#1E1C19',raise_='#2A2723',ink='#F4F1EA',mu='#B3ADA2',ct='#7D766B',dv='#2E2B26',on='#161513')}
ACC={'orange':dict(light=('#E8541E','#A83A0F','#C94314'),dark=('#E8541E','#FF7A45','#E8541E')),
     'teal':dict(light=('#1FA39A','#0B6B65','#0E8078'),dark=('#2BBDB2','#5ED6CC','#2BBDB2'))}
def ico(d,s=24,c='currentColor',sw=2): return f'<svg width="{s}" height="{s}" viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round">{d}</svg>'
I={'today':'<path d="M3 12h18M6 8v8M18 8v8M3.5 10v4M20.5 10v4"/>','muscles':'<circle cx="12" cy="5" r="2.5"/><path d="M6 20v-8l3-3h6l3 3v8M12 9v5"/>','growth':'<path d="M3 19h18M4 15l5-5 4 3 7-8"/>','you':'<circle cx="12" cy="8" r="3.5"/><path d="M5 20c0-4 3-6 7-6s7 2 7 6"/>',
 'easy':'<path d="M5 21h14M12 17V9"/>','good':'<path d="M5 21h14M9 17V9M15 17V9"/>','hard':'<path d="M5 21h14M7 17V9M12 17V9M17 17V9"/>','failed':'<path d="M5 21h14M8 17V9M13 17V9M16 10l4 5M20 10l-4 5"/>',
 'timer':'<circle cx="12" cy="13" r="7"/><path d="M12 9v4l2 2M9 3h6"/>','swap':'<path d="M5 8h13l-3-3M19 16H6l3 3"/>','skip':'<path d="M6 6l9 6-9 6zM18 6v12"/>','back':'<path d="M15 6l-6 6 6 6"/>','chev':'<path d="M9 6l6 6-6 6"/>','check':'<path d="M5 12.5l4.5 4.5L19 7.5"/>','bowl':'<path d="M4 12h16a8 8 0 0 1-16 0zM9 8c0-2 1.5-2.5 1.5-4M14 8c0-2 1.5-2.5 1.5-4"/>','bulb':'<path d="M9 18h6M10 21h4M12 3a6 6 0 0 0-4 10c1 1 1 2 1 3h6c0-1 0-2 1-3a6 6 0 0 0-4-10z"/>','cal':'<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M4 10h16M8 3v4M16 3v4"/>','bar':'<path d="M3 12h18M6 8v8M18 8v8M3.5 10v4M20.5 10v4"/>','shield':'<path d="M12 3l7 3v5c0 5-3 8-7 10-4-2-7-5-7-10V6z"/><circle cx="9.5" cy="11" r="1" fill="currentColor"/><circle cx="14.5" cy="11" r="1" fill="currentColor"/><circle cx="12" cy="14.5" r="1" fill="currentColor"/>'}
def I_(n,s=24,c='currentColor'): return ico(I[n],s,c)
# --- body silhouette, front. regions keyed by group
REG={'shoulders':['M27 52 Q33 43 47 45 L46 68 Q35 68 25 64 Z','M93 52 Q87 43 73 45 L74 68 Q85 68 95 64 Z'],
 'chest':['M49 47 L59 47 L59 82 Q49 86 40 80 Q38 62 49 47 Z','M71 47 L61 47 L61 82 Q71 86 80 80 Q82 62 71 47 Z'],
 'biceps':['M24 69 Q33 72 43 69 L41 104 Q32 108 22 104 Z','M96 69 Q87 72 77 69 L79 104 Q88 108 98 104 Z'],
 'core':['M43 87 Q60 93 77 87 L75 138 Q60 144 45 138 Z'],
 'legs':['M41 146 L59 146 L57 204 Q49 208 43 204 Z','M79 146 L61 146 L63 204 Q71 208 77 204 Z','M44 210 L57 210 L55 256 L46 256 Z','M76 210 L63 210 L65 256 L74 256 Z']}
BASE=['<circle cx="60" cy="20" r="14"/>','<rect x="53" y="32" width="14" height="12" rx="4"/>','<path d="M22 50 Q34 40 60 40 Q86 40 98 50 Q104 78 98 112 Q92 134 84 150 L36 150 Q28 134 22 112 Q16 78 22 50 Z"/>','<path d="M18 108 L36 108 L31 150 L17 148 Z"/>','<path d="M102 108 L84 108 L89 150 L103 148 Z"/>','<path d="M40 148 L80 148 L82 210 L78 258 L62 258 L60 212 L58 258 L42 258 L38 210 Z"/>']
def body(P,A,steps,w=240,hi=None,tiny=False):
    ac=A[0]; o=''
    for b in BASE: o+=b.replace('/>',f' fill="{P["raise_"]}" stroke="none"/>',1)
    for g,paths in REG.items():
        st=steps.get(g,0); fo=[0,.25,.45,.7,1][st]
        for p in paths:
            p=f'<path d="{p}"/>'
            o+=p.replace('/>',f' fill="{ac if st else "none"}" fill-opacity="{fo}" stroke="{P["ct"]}" stroke-width="{0 if tiny else 1.2}" stroke-linejoin="round"/>',1) if hi is None or g==hi else p.replace('/>',f' fill="none" stroke="none"/>',1)
    return f'<svg width="{w}" height="{int(w*260/120)}" viewBox="0 0 120 260">{o}</svg>'
def mini(P,A,g,s=28):
    ac=A[0]; o=''
    for b in BASE: o+=b.replace('/>',f' fill="{P["raise_"]}"/>',1)
    for p in REG[g]: o+=f'<path d="{p}" fill="{ac}"/>'
    return f'<svg width="{s}" height="{int(s*260/120)}" viewBox="0 0 120 260">{o}</svg>'
def css(P,A):
    ac,at,al=A
    return f'''@font-face{{font-family:B;src:url({FONTS}Barlow-Regular.ttf)}}@font-face{{font-family:B;font-weight:600;src:url({FONTS}Barlow-SemiBold.ttf)}}@font-face{{font-family:BC;font-weight:600;src:url({FONTS}BarlowCondensed-SemiBold.ttf)}}
*{{box-sizing:border-box;margin:0;padding:0}}body{{width:360px;height:800px;overflow:hidden;background:{P['bg']};color:{P['ink']};font:400 16px/24px B;position:relative}}
.num{{font-family:BC;font-weight:600;font-variant-numeric:tabular-nums}}.t{{font-family:BC;font-weight:600;font-size:30px;line-height:34px}}.h{{font-weight:600;font-size:18px;line-height:24px}}.l{{font-weight:600;font-size:14px;line-height:20px}}.c{{font-size:13px;line-height:18px;color:{P['mu']}}}
.top{{position:absolute;top:0;left:0;right:0;height:28px;font-size:12px;padding:6px 16px;color:{P['mu']};display:flex;justify-content:space-between}}.demo{{position:absolute;top:6px;left:50%;transform:translateX(-50%);font-size:10px;color:{P['ct']};letter-spacing:.04em}}
.scr{{position:absolute;top:28px;left:0;right:0;bottom:72px;padding:8px 16px;overflow:hidden}}.tabs{{position:absolute;bottom:0;left:0;right:0;height:72px;background:{P['bg']};display:flex}}
.tab{{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;color:{P['mu']};font-weight:600;font-size:12px;position:relative}}.tab.on{{color:{P['ink']}}}.tab.on:before{{content:"";position:absolute;top:6px;width:56px;height:32px;border-radius:16px;background:{P['raise_']}}}.tab *{{position:relative}}
.card{{background:{P['card']};border-radius:24px;padding:16px;margin-bottom:12px}}.hero{{background:{ac};color:{P['on']};border-radius:28px;padding:20px;margin-bottom:12px}}
.btn{{height:56px;border-radius:28px;background:{P['ink']};color:{P['bg']};font-weight:600;font-size:18px;display:flex;align-items:center;justify-content:center;gap:8px}}.btn.ac{{background:{ac};color:{P['on']}}}
.chip{{display:inline-flex;align-items:center;gap:6px;height:32px;padding:0 12px;border-radius:16px;background:{P['raise_']};font-weight:600;font-size:13px}}.chip.b{{height:48px;padding:0 16px;font-size:14px}}.chip.on{{background:{P['ink']};color:{P['bg']}}}
.bar{{height:10px;background:{P['raise_']};border-radius:5px;overflow:hidden}}.bar i{{display:block;height:100%;background:{al};border-radius:5px}}.acc{{color:{at}}}.row{{display:flex;align-items:center;gap:12px}}
.tile{{flex:1;height:76px;border-radius:20px;background:{P['raise_']};display:flex;flex-direction:column;align-items:center;justify-content:center;font-weight:600;font-size:13px;gap:2px}}.tile.s{{background:{ac};color:{P['on']}}}
.pill{{width:36px;height:36px;border-radius:18px;background:{P['raise_']};display:flex;align-items:center;justify-content:center}}'''
def shell(P,A,tab,body_,bottom=''):
    tabs=''.join(f'<div class="tab {"on" if k==tab else ""}">{I_(k)}<span>{n}</span></div>' for k,n in [('today','Today'),('muscles','Muscles'),('growth','Growth'),('you','You')])
    nav=f'<div class="tabs">{tabs}</div>' if tab else bottom
    return f'<div class="top"><span>9:41</span></div><div class="demo">DEMO DATA</div><div class="scr" style="{"" if tab else "bottom:96px"}">{body_}</div>{nav}'
def today(P,A):
    ac,at,al=A
    return f'''<div class="row" style="justify-content:space-between;margin:4px 0 12px"><div><div class="c">Tuesday</div><div class="h">Good evening</div></div><div class="chip b" style="height:40px">{I_('shield',20)}<span class="num" style="font-size:16px">Gold · Lv 7</span></div></div>
<div class="hero"><div class="l" style="opacity:.8">TODAY</div><div class="t" style="font-size:52px;line-height:54px">Legs</div><div style="font-size:15px;margin:2px 0 14px">5 exercises · about 45 min</div>
<div class="row" style="gap:6px;margin-bottom:16px">{''.join(f'<div class="pill" style="background:rgba(22,21,19,.14)">{I_(i,20,P["on"])}</div>' for i in ['bar','bar','swap','bar','timer'])}</div><div class="btn" style="background:{P['on']};color:#FBF9F4">Start workout</div></div>
<div class="row" style="gap:12px;align-items:stretch"><div class="card" style="flex:1;margin:0"><div class="c">Last time · Pull</div><div class="row" style="gap:3px;margin:10px 0 6px;height:30px;align-items:flex-end">{''.join(f'<div style="flex:{n};height:{h}px;background:{c};border-radius:6px"></div>' for n,h,c in [(6,30,al),(3,20,P['ink']),(1,10,P['ct'])])}</div><div class="c">6 good · 3 hard · 1 easy</div></div>
<div class="card" style="flex:1;margin:0"><div class="c">Strength, 4 weeks</div><div class="num acc" style="font-size:40px;line-height:44px;margin-top:4px">+7.5<span style="font-size:18px"> kg</span></div><div class="c">Back, estimate</div></div></div>
<div class="card" style="margin-top:12px"><div class="row" style="gap:16px">{body(P,A,{'legs':4,'chest':3,'back':3,'shoulders':2,'biceps':2,'core':2},w=70,tiny=True)}<div style="flex:1"><div class="l" style="margin-bottom:8px">Muscles</div>{''.join(f'<div class="row" style="height:30px"><span class="l" style="width:62px">{n}</span><div class="bar" style="flex:1"><i style="width:{w}%"></i></div><span class="num" style="width:40px;text-align:right">Lv {l}</span></div>' for n,w,l in [('Legs',82,6),('Chest',60,4),('Shoulders',40,3)])}</div></div></div>'''
def session(P,A):
    ac,at,al=A
    sets=[('1','40','10','good'),('2','40','9','hard')]
    rows=''.join(f'<div class="row" style="height:52px;padding:0 4px"><span class="num" style="width:22px;font-size:20px;color:{P["mu"]}">{n}</span><span class="num" style="flex:1;font-size:26px">{w} kg × {r}</span>{I_(d,24)}<div class="pill" style="background:{ac};color:{P["on"]}">{I_("check",20,P["on"])}</div></div>' for n,w,r,d in sets)
    fig=f'<svg width="72" height="72" viewBox="0 0 72 72" fill="none" stroke="{P["ink"]}" stroke-width="3" stroke-linecap="round"><circle cx="36" cy="12" r="6"/><path d="M36 20v22M36 26l-14 -6M36 26l14 -6M36 42l-8 20M36 42l8 20M14 12h44"/></svg>'
    bottom=f'<div style="position:absolute;left:0;right:0;bottom:0;height:96px;background:{P["card"]};border-radius:28px 28px 0 0;padding:14px 16px"><div class="row" style="justify-content:space-between"><div class="row"><div style="width:44px;height:44px;border-radius:22px;border:4px solid {ac};border-right-color:{P["raise_"]};display:flex;align-items:center;justify-content:center" class="num">{""}</div><div><div class="c">Rest</div><div class="num" style="font-size:30px;line-height:30px">1:12</div></div></div><div class="row"><span class="chip b">−15</span><span class="chip b">+15</span><span class="chip b on">Skip</span></div></div></div>'
    return f'''<div class="row" style="height:48px;justify-content:space-between"><div class="row"><span>{I_('back')}</span><span class="l">Today</span></div><span class="c">Exercise 2 of 5 · 7 of 20 sets</span></div>
<div class="bar" style="margin:0 0 12px"><i style="width:35%"></i></div>
<div class="card"><div class="row" style="gap:14px"><div style="width:84px;height:84px;border-radius:24px;background:{P['raise_']};display:flex;align-items:center;justify-content:center">{fig}</div><div><div class="t">Lat pulldown</div><div class="c">Back · Cable · 3 sets of 8 to 10</div><div class="l acc" style="margin-top:4px">Aim: 40 kg × 10</div></div></div></div>
<div class="card" style="padding:8px 12px">{rows}</div>
<div class="card"><div class="l" style="margin-bottom:10px">Set 2 saved. How did it feel?</div><div class="row" style="gap:8px"><div class="tile">{I_('easy')}Easy</div><div class="tile">{I_('good')}Good</div><div class="tile s">{I_('hard',24,P['on'])}Hard</div><div class="tile">{I_('failed')}Failed</div></div></div>
<div class="row" style="gap:8px"><span class="chip b">{I_('swap',18)}Swap</span><span class="chip b">{I_('skip',18)}Skip exercise</span></div>''',bottom
def muscles(P,A):
    ac,at,al=A
    rows=''.join(f'<div class="row" style="height:48px"><div style="width:22px">{mini(P,A,g,20)}</div><span class="h" style="flex:1">{n}</span><div class="bar" style="width:70px"><i style="width:{w}%"></i></div><span class="num" style="width:44px;text-align:right">Lv {l}</span></div>' for g,n,w,l in [('chest','Chest',60,4),('legs','Legs',82,6),('shoulders','Shoulders',40,3),('biceps','Biceps',30,2),('core','Core',45,3)])
    return f'''<div class="row" style="justify-content:space-between;margin-top:4px"><div><div class="t">Muscles</div><div class="c">Tap a muscle to open it</div></div><div class="row" style="gap:6px"><span class="chip on">Front</span><span class="chip">Back</span></div></div>
<div class="card" style="margin-top:8px;display:flex;justify-content:center;padding:12px 0 8px;position:relative">{body(P,A,{'legs':4,'chest':3,'shoulders':2,'biceps':2,'core':3},w=150)}<div style="position:absolute;left:14px;bottom:12px" class="c">Fuller = higher level<br><span class="row" style="gap:3px;margin-top:4px">{''.join(f'<i style="width:14px;height:8px;border-radius:2px;background:{ac};opacity:{o}"></i>' for o in (.25,.45,.7,1))}</span></div></div>
<div class="card" style="padding:4px 16px">{rows}</div>'''
def summary(P,A):
    ac,at,al=A
    return f'''<div style="display:flex;flex-direction:column;align-items:center;margin-top:24px"><div style="width:84px;height:84px;border-radius:42px;background:{ac};display:flex;align-items:center;justify-content:center">{I_('check',44,P['on'])}</div><div class="t" style="font-size:40px;line-height:44px;margin-top:14px">Good session.</div><div class="c">Legs · 48 min · 18 sets</div></div>
<div class="card" style="margin-top:20px;text-align:center"><div class="num acc" style="font-size:56px;line-height:58px">+110 XP</div><div class="bar" style="margin:10px 0 4px"><i style="width:55%"></i></div><div class="c">Gold · Level 7 · 55 of 100 to level 8</div></div>
<div class="row" style="gap:12px"><div class="card" style="flex:1;margin:0;text-align:center"><div class="num" style="font-size:30px">3</div><div class="c">Hard sets</div></div><div class="card" style="flex:1;margin:0;text-align:center"><div class="num acc" style="font-size:30px">+2.5</div><div class="c">Leg press, kg</div></div></div>''','<div style="position:absolute;left:16px;right:16px;bottom:16px"><div class="btn ac" style="margin-bottom:8px">See growth</div><div class="btn" style="background:transparent;color:inherit;height:48px">Done</div></div>'
def growth(P,A):
    ac,at,al=A
    pts=[(0,100),(50,92),(100,86),(150,70),(200,52),(250,36),(290,24)]
    line=' '.join(f'{x+30},{y+8}' for x,y in pts)
    rows=''.join(f'<div class="row" style="height:56px"><div style="width:22px">{mini(P,A,g,20)}</div><div style="flex:1"><div class="h">{n}</div><div class="c">{s}</div></div><span class="chip">{d}</span></div>' for g,n,s,d in [('chest','Chest','9 hard sets a week','+5 kg'),('legs','Legs','12 hard sets a week','+7.5 kg'),('biceps','Biceps','6 hard sets a week','same')])
    return f'''<div class="t" style="margin-top:4px">Growth</div><div class="c">Strength and training volume</div>
<div class="row" style="gap:8px;margin:10px 0"><span class="chip b on">4 weeks</span><span class="chip b">12 weeks</span><span class="chip b">All time</span></div>
<div class="hero" style="background:{P['card']};color:{P['ink']}"><div class="row" style="justify-content:space-between"><div><div class="c">Lat pulldown, best set</div><div class="num acc" style="font-size:48px;line-height:50px">+10 kg</div></div><span class="chip">52 → 62 kg</span></div>
<svg width="296" height="124" viewBox="0 0 330 124"><g fill="{P['mu']}" font-size="11" font-family="B"><text x="0" y="22">62</text><text x="0" y="108">52</text><text x="26" y="122">Wk 1</text><text x="150" y="122">Wk 3</text><text x="270" y="122">Wk 4</text></g><line x1="30" y1="22" x2="330" y2="22" stroke="{P['dv']}"/><line x1="30" y1="100" x2="330" y2="100" stroke="{P['dv']}"/><polyline points="{line}" fill="none" stroke="{al}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/><circle cx="320" cy="32" r="6" fill="{ac}"/></svg></div>
<div class="card" style="padding:4px 16px">{rows}</div>'''
S={'today':('today',today),'session':(None,session),'muscles':('muscles',muscles),'summary':(None,summary),'growth':('growth',growth)}
chrome=r'C:\Program Files\Google\Chrome\Application\chrome.exe'
def render(name,th,acc):
    P=PAL[th]; A=ACC[acc][th]; tab,fn=S[name]; r=fn(P,A)
    bodyh,bottom=(r if isinstance(r,tuple) else (r,''))
    html=f'<!doctype html><meta charset=utf-8><style>{css(P,A)}</style>'+shell(P,A,tab,bodyh,bottom)
    base=f'up-{name}-{acc}-{th}'; h=os.path.join(OUT,base+'.html'); open(h,'w',encoding='utf-8').write(html)
    subprocess.run([chrome,'--headless=new','--disable-gpu','--allow-file-access-from-files','--hide-scrollbars','--force-device-scale-factor=2','--window-size=360,800',f'--screenshot={os.path.join(HERE,base+".png")}','file:///'+h.replace('\\','/')],capture_output=True,timeout=60)
for n in S:
    for th in ('light','dark'): render(n,th,'orange')
render('today','dark','teal')
print(sorted(f for f in os.listdir(HERE) if f.startswith('up-')))

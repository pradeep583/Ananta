# Static mockups for R1. DEMO DATA ONLY. Outside app code. Run: python make_mockups.py
import os, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))
FONTS = 'file:///C:/Users/USER/Desktop/gg/flutter/assets/fonts/'
PAL = {
 ('A','light'):dict(bg='#F4F1EA',sf='#FBF9F4',pr='#EAE5DA',ink='#161513',mu='#5C574F',ac='#E8541E',on='#161513',at='#A83A0F',al='#C94314',ct='#7E776C',dv='#D9D3C5'),
 ('A','dark'):dict(bg='#151412',sf='#1E1C19',pr='#2A2723',ink='#F4F1EA',mu='#B3ADA2',ac='#E8541E',on='#161513',at='#FF7A45',al='#E8541E',ct='#7D766B',dv='#34312C'),
 ('B','light'):dict(bg='#F1E9DC',sf='#FAF5EB',pr='#E6DCCB',ink='#1E1712',mu='#5E5245',ac='#E9A21B',on='#1E1712',at='#7A4E00',al='#A66A00',ct='#837564',dv='#DDD0BC'),
 ('B','dark'):dict(bg='#17120E',sf='#211A15',pr='#2D241D',ink='#F3EBDD',mu='#BDB1A0',ac='#F2B134',on='#17120E',at='#F2B134',al='#F2B134',ct='#8C7F6E',dv='#3A2F26'),
}
def svg(d, s=24, c='currentColor', extra=''):
    return f'<svg width="{s}" height="{s}" viewBox="0 0 24 24" fill="none" stroke="{c}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" {extra}>{d}</svg>'
IC = {
 'today':'<path d="M3 12h18M6 8v8M18 8v8M3.5 10v4M20.5 10v4"/>',
 'muscles':'<circle cx="12" cy="5" r="2.5"/><path d="M6 20v-8l3-3h6l3 3v8M12 9v5"/>',
 'growth':'<path d="M3 19h18M4 15l5-5 4 3 7-8"/><circle cx="20" cy="5" r="1" fill="currentColor"/>',
 'you':'<circle cx="12" cy="8" r="3.5"/><path d="M5 20c0-4 3-6 7-6s7 2 7 6"/>',
 'easy':'<path d="M8 17V7"/>','good':'<path d="M8 17V7M13 17V7"/>','hard':'<path d="M6 17V7M11 17V7M16 17V7"/>',
 'failed':'<path d="M6 17V7M11 17V7M14 9l5 6M19 9l-5 6"/>',
 'chev':'<path d="M9 6l6 6-6 6"/>','back':'<path d="M15 6l-6 6 6 6"/>','check':'<path d="M5 12.5l4.5 4.5L19 7.5"/>',
 'bowl':'<path d="M4 12h16a8 8 0 0 1-16 0zM9 8c0-2 1.5-2.5 1.5-4M14 8c0-2 1.5-2.5 1.5-4"/>',
 'legs':'<path d="M9 3h6l1 8-2 10M9 3l-1 8 2 10M12 11v3"/>',
 'chest':'<path d="M4 8c3-2 5-2 8 0 3-2 5-2 8 0v4c-3 3-5 3-8 1-3 2-5 2-8-1z"/>',
 'back_':'<path d="M12 4v16M5 8l7 3 7-3M6 15l6-2 6 2"/>',
 'triceps':'<path d="M8 3c-1 6 0 10 3 13l2 4M15 3c1 4 1 7-1 10"/>',
 'bulb':'<path d="M9 18h6M10 21h4M12 3a6 6 0 0 0-4 10c1 1 1 2 1 3h6c0-1 0-2 1-3a6 6 0 0 0-4-10z"/>',
 'timer':'<circle cx="12" cy="13" r="7"/><path d="M12 9v4l2 2M9 3h6"/>',
 'swap':'<path d="M5 8h13l-3-3M19 16H6l3 3"/>','skip':'<path d="M6 6l9 6-9 6zM18 6v12"/>',
 'rank':'<circle cx="12" cy="12" r="8"/><path d="M12 7v10M8 11l4-4 4 4"/>',
 'cal':'<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M4 10h16M8 3v4M16 3v4"/>',
}
def ic(n,s=24,c='currentColor'): return svg(IC[n],s,c)

def css(d,P):
    A = d=='A'
    return f'''
@font-face{{font-family:B;src:url({FONTS}Barlow-Regular.ttf)}}
@font-face{{font-family:B;font-weight:600;src:url({FONTS}Barlow-SemiBold.ttf)}}
@font-face{{font-family:BC;font-weight:600;src:url({FONTS}BarlowCondensed-SemiBold.ttf)}}
*{{box-sizing:border-box;margin:0;padding:0}}
body{{width:360px;height:800px;overflow:hidden;background:{P['bg']};color:{P['ink']};font:400 16px/24px B;position:relative}}
.num{{font-family:{'BC' if A else 'B'};font-weight:600;font-variant-numeric:tabular-nums}}
.t{{font-family:{'BC' if A else 'B'};font-weight:600;font-size:{28 if A else 26}px;line-height:32px}}
.h{{font-weight:600;font-size:18px;line-height:24px}} .l{{font-weight:600;font-size:14px;line-height:20px}}
.c{{font-size:13px;line-height:18px;color:{P['mu']}}} .mu{{color:{P['mu']}}}
.top{{position:absolute;top:0;left:0;right:0;height:28px;font-size:12px;padding:6px 16px;color:{P['mu']};display:flex;justify-content:space-between}}
.scr{{position:absolute;top:28px;left:0;right:0;bottom:72px;padding:8px 16px;overflow:hidden}}
.tabs{{position:absolute;bottom:0;left:0;right:0;height:72px;background:{P['bg']};border-top:1px solid {P['dv']};display:flex}}
.tab{{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;color:{P['mu']};font-weight:600;font-size:12px;position:relative}}
.tab.on{{color:{P['ink']}}}
{'.tab.on:before{content:"";position:absolute;top:-1px;left:22%;right:22%;height:3px;background:'+P['al']+'}' if A else '.tab.on:before{content:"";position:absolute;top:6px;width:56px;height:32px;border-radius:16px;background:'+P['pr']+';z-index:0}.tab *{position:relative;z-index:1}'}
.btn{{height:56px;background:{P['ac']};color:{P['on']};font-weight:600;font-size:18px;display:flex;align-items:center;justify-content:center;gap:8px;border-radius:{10 if A else 28}px}}
.row{{display:flex;align-items:center;gap:12px;min-height:56px;{'border-bottom:1px solid '+P['dv'] if A else ''}}}
.pan{{{'' if A else 'background:'+P['sf']+';border:1px solid '+P['dv']+';border-radius:20px;padding:12px 16px;margin-bottom:8px'}}}
.blk{{{'border:1px solid '+P['ct']+';border-radius:10px;padding:12px 16px;margin-bottom:8px' if A else 'background:'+P['sf']+';border:1px solid '+P['dv']+';border-radius:20px;padding:12px 16px;margin-bottom:8px'}}}
.bar{{height:{8 if A else 10}px;background:{P['pr']};border-radius:{0 if A else 10}px;overflow:hidden}} .bar i{{display:block;height:100%;background:{P['al']}}}
.chip{{display:inline-flex;align-items:center;gap:6px;height:48px;padding:0 10px;border-radius:{8 if A else 14}px;{'border:1px solid '+P['ct'] if A else 'background:'+P['pr']};font-weight:600;font-size:13px}}
.chip.i{{height:32px}}
.demo{{position:absolute;top:6px;left:50%;transform:translateX(-50%);font-size:10px;color:{P['ct']};letter-spacing:.04em}}
.acc{{color:{P['at']}}} .ico{{display:flex;width:24px;justify-content:center;color:{P['ink']}}}
.fill{{width:36px;height:8px;background:{P['pr']};border-radius:{0 if A else 4}px;overflow:hidden}} .fill i{{display:block;height:100%;background:{P['ac']}}}
.diff{{display:flex;gap:{0 if A else 8}px}} .diff div{{flex:1;height:64px;display:flex;flex-direction:column;align-items:center;justify-content:center;font-weight:600;font-size:13px;{'border:1px solid '+P['ct']+';margin-left:-1px' if A else 'background:'+P['pr']+';border-radius:16px'}}}
.diff .s{{background:{P['ac'] if not A else P['ink']};color:{P['on'] if not A else P['bg']}}}
'''
def shell(d,P,tab,body,title_demo=True):
    tabs=''.join(f'<div class="tab {"on" if k==tab else ""}">{ic(k)}<span>{n}</span></div>' for k,n in [('today','Today'),('muscles','Muscles'),('growth','Growth'),('you','You')])
    return f'<div class="top"><span>9:41</span><span></span></div><div class="demo">DEMO DATA</div><div class="scr">{body}</div><div class="tabs">{tabs}</div>' if tab else f'<div class="top"><span>9:41</span></div><div class="demo">DEMO DATA</div><div class="scr" style="bottom:0">{body}</div>'
def today(d,P):
    def mr(n,lv,w): return f'<div style="display:flex;align-items:center;gap:10px;height:28px"><span class="l" style="width:64px">{n}</span><div class="bar" style="flex:1"><i style="width:{w}%"></i></div><span class="num" style="width:44px;text-align:right">Lv {lv}</span></div>'
    return f'''
<div style="display:flex;justify-content:space-between;align-items:center;margin-top:8px"><div class="t">Legs today</div><div class="chip i">{ic('rank',16)}<span class="num">Level 7</span></div></div>
<div class="c" style="margin:2px 0 12px">5 exercises · about 45 min</div>
<div class="btn">Start</div>
<div style="margin-top:12px" class="blk"><div style="display:flex;justify-content:space-between"><span class="h">Last time: Pull</span><span class="c">3 days ago</span></div>
<div class="c" style="margin:4px 0 6px">How hard it felt, 10 sets</div>
<div style="display:flex;gap:6px"><span class="chip i">{ic('good',16)}Good 6</span><span class="chip i">{ic('hard',16)}Hard 3</span><span class="chip i">{ic('easy',16)}Easy 1</span></div></div>
<div class="blk"><div style="display:flex;justify-content:space-between;align-items:center"><span class="h">Strength, 4 weeks</span><span class="chip i">{ic('growth',16)}+7.5 kg</span></div>
<div style="margin-top:6px">{mr('Legs',6,80)}{mr('Back',5,62)}{mr('Chest',4,45)}</div></div>
<div class="row" style="min-height:52px"><span class="ico">{ic('bowl')}</span><span class="l" style="flex:1">Before: banana, peanut butter</span><span class="l acc">Change</span></div>
<div class="row" style="min-height:44px;border:0"><span class="ico mu">{ic('bulb')}</span><span class="c" style="flex:1;color:{P['ink']}">Rest two days between hard leg days.</span></div>
'''
def muscles(d,P):
    def reg(path,f): return f'<path d="{path}" fill="{P["ac"]}" fill-opacity="{f}" stroke="{P["ct"]}" stroke-width="1.5" stroke-linejoin="round"/>'
    fig=f'''<svg width="328" height="300" viewBox="0 0 328 300">
<circle cx="164" cy="26" r="20" fill="{P['pr']}" stroke="{P['ct']}" stroke-width="1.5"/>
{reg("M128 60 L200 60 L214 74 L214 104 L164 112 L114 104 L114 74 Z",.7)}
{reg("M96 62 L124 62 L112 100 L90 96 Z",.35)}{reg("M232 62 L204 62 L216 100 L238 96 Z",.35)}
{reg("M90 100 L112 104 L104 150 L82 146 Z",.2)}{reg("M238 100 L216 104 L224 150 L246 146 Z",.2)}
{reg("M120 116 L208 116 L202 176 L126 176 Z",.4)}
{reg("M124 182 L162 182 L158 292 L130 292 Z",.85)}{reg("M166 182 L204 182 L198 292 L170 292 Z",.85)}
</svg>'''
    lab=[('Chest',4),('Back',5),('Shoulders',3),('Biceps',2),('Triceps',2),('Legs',6),('Core',3)]
    rows=''.join(f'<div class="row" style="min-height:40px"><span class="l" style="flex:1">{n}</span><div class="fill" style="width:64px"><i style="width:{l*16}%"></i></div><span class="num" style="width:40px;text-align:right">Lv {l}</span></div>' for n,l in lab)
    return f'''<div class="t" style="margin-top:4px">Muscles</div><div class="c">Tap a muscle to see its page</div>
<div style="display:flex;justify-content:center;margin:0">{fig}</div>{rows}'''
def mpage(d,P):
    ex=[('Lat pulldown','Cable'),('Pull-up','Bodyweight'),('Seated row','Machine'),('Pushdown','Cable'),('Overhead extension','Dumbbell')]
    return f'''<div style="display:flex;align-items:center;gap:8px;height:48px"><span class="ico">{ic('back')}</span><span class="l">Muscles</span></div>
<div style="display:flex;justify-content:space-between;align-items:center;margin-top:4px"><div class="t">Back</div><div class="chip i num">Level 5</div></div>
<div class="bar" style="margin:8px 0 2px"><i style="width:62%"></i></div><div class="c">62 of 100 sets to level 6</div>
<div class="blk" style="margin-top:12px"><div class="l">You should feel it in</div><div class="mu">Mid back and the back of your arms.</div></div>
<div class="blk"><div class="l">Common mistake</div><div class="mu">Pulling with your arms, not your back.</div></div>
<div class="l" style="margin:8px 0 0">Exercises</div>
{''.join(f'<div class="row" style="min-height:48px"><span class="ico">{ic("legs" if False else "back_")}</span><span style="flex:1">{n}</span><span class="c">{g}</span><span class="ico mu">{ic("chev",20)}</span></div>' for n,g in ex[:4])}'''
def growth(d,P):
    pts=[(0,90),(52,82),(104,74),(156,60),(208,44),(260,28)]
    sel=lambda t,on: f'<span class="chip" style="{"background:"+P["ink"]+";color:"+P["bg"] if on else ""}">{t}</span>'
    line=' '.join(f'{x+34},{y+10}' for x,y in pts)
    return f'''<div class="t" style="margin-top:4px">Growth</div><div class="c">Strength and training volume</div>
<div style="display:flex;gap:8px;margin:8px 0">{sel('4 weeks',1)}{sel('12 weeks',0)}{sel('All time',0)}</div>
<div class="blk"><div style="display:flex;justify-content:space-between;align-items:center"><span class="h">Lat pulldown</span><span class="chip i">{ic('growth',16)}+10 kg</span></div>
<svg width="296" height="140" viewBox="0 0 330 140"><g fill="{P['mu']}" font-size="11" font-family="B"><text x="0" y="20">62 kg</text><text x="0" y="104">52 kg</text><text x="26" y="132">Wk 1</text><text x="130" y="132">Wk 2</text><text x="236" y="132">Wk 4</text></g>
<line x1="34" y1="22" x2="330" y2="22" stroke="{P['dv']}"/><line x1="34" y1="100" x2="330" y2="100" stroke="{P['dv']}"/>
<polyline points="{line}" fill="none" stroke="{P['al']}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>{''.join(f'<circle cx="{x+34}" cy="{y+10}" r="3.5" fill="{P["al"]}"/>' for x,y in pts)}</svg>
<div class="c">Best set, estimated one-rep max</div></div>
<div class="row" style="min-height:48px"><span class="ico">{ic('hard')}</span><span style="flex:1">How hard it felt</span><span class="c">3 Hard of 12</span><span class="ico mu">{ic('chev',20)}</span></div>
<div class="row" style="min-height:48px"><span class="ico">{ic('cal')}</span><span style="flex:1">Session calendar</span><span class="c">11 this month</span><span class="ico mu">{ic('chev',20)}</span></div>
'''
def session(d,P):
    sets=[('1','40 kg × 10','good'),('2','40 kg × 9','hard'),('3','40 kg × 8','')]
    rows=''.join(f'<div class="row" style="min-height:56px"><span class="num" style="width:20px;font-size:20px">{n}</span><span class="num" style="flex:1;font-size:24px">{w}</span><span class="ico">{ic(df,24) if df else ""}</span><span class="ico">{ic("check")}</span></div>' for n,w,df in sets)
    return f'''<div style="display:flex;justify-content:space-between;align-items:center"><span class="c">Exercise 2 of 5 · 7 of 20 sets</span><span class="chip i">{ic('timer',16)}<span class="c" style="color:inherit">Rest</span> <span class="num">1:12</span></span></div>
<div class="bar" style="margin:6px 0"><i style="width:35%"></i></div>
<div class="t" style="margin-top:8px">Lat pulldown</div><div class="c">Back · Cable · 3 sets of 8 to 10</div>
<div style="margin:6px 0">{rows}</div>
<div class="blk" style="margin-top:4px"><div class="l" style="margin-bottom:6px">Set 3 saved. How did it feel?</div>
<div class="diff"><div>{ic('easy')}Easy</div><div>{ic('good')}Good</div><div>{ic('hard')}Hard</div><div>{ic('failed')}Failed</div></div></div>
<div style="display:flex;gap:12px;margin-top:4px"><span class="chip">{ic('swap',16)}Swap</span><span class="chip">{ic('skip',16)}Skip</span></div>'''
SCREENS={'today':('today',today),'muscles':('muscles',muscles),'muscle-page':('muscles',mpage),'growth':('growth',growth),'session':(None,session)}
def page(d,th,name):
    P=PAL[(d,th)]; tab,fn=SCREENS[name]
    return f'<!doctype html><meta charset=utf-8><style>{css(d,P)}</style>'+shell(d,P,tab,fn(d,P))
chrome=r'C:\Program Files\Google\Chrome\Application\chrome.exe'
for d in 'AB':
  for th in ('light','dark'):
    for n in SCREENS:
        base=f'{n}-{d}-{th}'; h=os.path.join(HERE,'src',base+'.html'); os.makedirs(os.path.dirname(h),exist_ok=True)
        open(h,'w',encoding='utf-8').write(page(d,th,n))
        subprocess.run([chrome,'--headless=new','--disable-gpu','--allow-file-access-from-files','--hide-scrollbars','--force-device-scale-factor=2','--window-size=360,800',f'--screenshot={os.path.join(HERE,base+".png")}','file:///'+h.replace('\\','/')],capture_output=True,timeout=60)
print(sorted(f for f in os.listdir(HERE) if f.endswith('.png')))

#!/usr/bin/env python3
"""Render MATLAB/Octave .m files as syntax-highlighted 'editor screenshot'
PNGs (One Dark theme, title bar, line numbers, soft-wrap, page-chunked)."""
import os, sys
from PIL import Image, ImageDraw, ImageFont
from pygments import lex
from pygments.lexers import MatlabLexer
from pygments.token import Comment, Keyword, String, Number, Name, Operator

MENLO = '/System/Library/Fonts/Menlo.ttc'
FS = 30                 # render font size (resolution only; final size set in LaTeX)
WRAP = 90               # soft-wrap column
ROWS_PER_PAGE = 42      # visual rows per screenshot (keeps each <= one page)
PAD = 18

# One Dark palette
BG=(40,44,52); BAR=(33,37,43); GUT=(33,37,43)
DEF=(171,178,191); COM=(92,99,112); KW=(198,120,221); STR=(152,195,121)
NUM=(209,154,102); FUN=(97,175,239); OPR=(86,182,194); LNO=(99,109,122)
DOTS=[(255,95,86),(255,189,46),(39,201,63)]

def color_for(tok):
    if tok in Comment:        return COM, True
    if tok in Keyword:        return KW, False
    if tok in String:         return STR, False
    if tok in Number:         return NUM, False
    if tok in Name.Function:  return FUN, False
    if tok in Operator:       return OPR, False
    return DEF, False

def tokenize_lines(code):
    lines=[[]]
    for tok, val in lex(code, MatlabLexer()):
        col, ital = color_for(tok)
        val = val.replace('\t','  ')
        parts = val.split('\n')
        for i,p in enumerate(parts):
            if i>0: lines.append([])
            if p: lines[-1].append((p,col,ital))
    if lines and not lines[-1]: lines.pop()
    return lines

def wrap_line(segs, width):
    rows=[[]]; col=0
    for text,c,it in segs:
        while text:
            space=width-col
            if space<=0:
                rows.append([]); col=0; space=width
            take=text[:space]
            rows[-1].append((take,c,it)); col+=len(take); text=text[space:]
    return rows

def build_visual_rows(code):
    out=[]   # (lineno_or_None, [segments])
    for n, segs in enumerate(tokenize_lines(code), start=1):
        vr = wrap_line(segs, WRAP)
        for j,row in enumerate(vr):
            out.append((n if j==0 else None, row))
    return out

def render_page(rows, title, path, fr, fi):
    cw = fr.getlength('M')
    lh = int(FS*1.55)
    gutchars = 4
    gutter = int((gutchars+1)*cw) + PAD
    width  = gutter + int(WRAP*cw) + 2*PAD
    barh   = int(FS*2.0)
    height = barh + len(rows)*lh + 2*PAD
    img = Image.new('RGB',(width,height),BG); d=ImageDraw.Draw(img)
    d.rectangle([0,0,width,barh], fill=BAR)
    r=int(FS*0.28)
    for i,c in enumerate(DOTS):
        cx=PAD+i*int(r*3.2)+r; cy=barh//2
        d.ellipse([cx-r,cy-r,cx+r,cy+r], fill=c)
    d.text((PAD+int(r*3.2)*3+r, barh//2-FS//2), title, font=fr, fill=(190,196,208))
    d.rectangle([0,barh,gutter,height], fill=GUT)
    y=barh+PAD
    for lineno,row in rows:
        if lineno is not None:
            d.text((PAD//2, y), str(lineno).rjust(gutchars), font=fr, fill=LNO)
        x=gutter+PAD//2
        for t,c,it in row:
            d.text((x,y), t, font=(fi if it else fr), fill=c)
            x += fr.getlength(t)
        y+=lh
    img.save(path)

def main(files, outdir):
    os.makedirs(outdir, exist_ok=True)
    fr=ImageFont.truetype(MENLO,FS,index=0)
    fi=ImageFont.truetype(MENLO,FS,index=2)
    manifest=[]
    for src in files:
        base=os.path.splitext(os.path.basename(src))[0]
        code=open(src).read()
        rows=build_visual_rows(code)
        pages=[rows[i:i+ROWS_PER_PAGE] for i in range(0,len(rows),ROWS_PER_PAGE)]
        names=[]
        for k,pg in enumerate(pages):
            multi = len(pages)>1
            title = f"{os.path.basename(src)}" + (f"  ({k+1}/{len(pages)})" if multi else "")
            name = f"{base}_p{k+1}.png" if multi else f"{base}.png"
            render_page(pg, title, os.path.join(outdir,name), fr, fi)
            names.append(name)
        manifest.append((src, names))
        print(f"{src}: {len(rows)} rows -> {len(pages)} image(s)")
    # emit manifest
    with open(os.path.join(outdir,'manifest.txt'),'w') as f:
        for src,names in manifest:
            f.write(src+'\t'+','.join(names)+'\n')

if __name__=='__main__':
    OUT=sys.argv[1]
    FILES=sys.argv[2:]
    main(FILES, OUT)

import math,sys
def lin(c):
    c=c/255; return c/12.92 if c<=0.04045 else ((c+0.055)/1.055)**2.4
def L(h):
    h=h.lstrip('#'); r,g,b=[int(h[i:i+2],16) for i in (0,2,4)]
    return 0.2126*lin(r)+0.7152*lin(g)+0.0722*lin(b)
def cr(a,b):
    x,y=sorted([L(a),L(b)],reverse=True); return (x+0.05)/(y+0.05)
def ok(L_,C,h):
    a=C*math.cos(math.radians(h));b=C*math.sin(math.radians(h))
    l_=L_+0.3963377774*a+0.2158037573*b; m_=L_-0.1055613458*a-0.0638541728*b; s_=L_-0.0894841775*a-1.2914855480*b
    l,m,s=l_**3,m_**3,s_**3
    r=4.0767416621*l-3.3077115913*m+0.2309699292*s; g=-1.2684380046*l+2.6097574011*m-0.3413193965*s; bb=-0.0041960863*l-0.7034186147*m+1.7076147010*s
    f=lambda x: max(0,min(1, 1.055*x**(1/2.4)-0.055 if x>0.0031308 else 12.92*x))
    return '#%02X%02X%02X'%tuple(round(f(x)*255) for x in (r,g,bb))

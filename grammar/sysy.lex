# SysY scanner rules. Codes in numeric rows: z=0, o=1..7, n=8..9,
# x=Xx, h=A..F/a..f except Ee, e=Ee, p=Pp, t=dot, s=sign.
# Each row names its accepting token ("-" denotes an incomplete number).
keywords int float void const if else while break continue return
operators == != <= >= && || + - * / % = ! < > ( ) { } [ ] ; ,
START - z:ZERO on:DEC t:DOT
ZERO INT_CONST zo:OCT n:BAD_OCT x:HEX_START t:FRAC e:DEXP
OCT INT_CONST zo:OCT n:BAD_OCT t:FRAC e:DEXP
BAD_OCT - zon:BAD_OCT t:FRAC e:DEXP
DEC INT_CONST zon:DEC t:FRAC e:DEXP
DOT - zon:FRAC
FRAC FLOAT_CONST zon:FRAC e:DEXP
DEXP - s:DSIGN zon:DIGEXP
DSIGN - zon:DIGEXP
DIGEXP FLOAT_CONST zon:DIGEXP
HEX_START - zonhe:HEX t:HDOT_START
HEX INT_CONST zonhe:HEX t:HFRAC p:HEXP
HDOT_START - zonhe:HFRAC
HFRAC - zonhe:HFRAC p:HEXP
HEXP - s:HSIGN zon:HDIGEXP
HSIGN - zon:HDIGEXP
HDIGEXP FLOAT_CONST zon:HDIGEXP

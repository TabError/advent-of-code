import collections as c
d=c.Counter(map(int,open(0).readlines()))
a,b,c,*_,x,y,z=sorted(d,key=d.__getitem__)
print(x*y*z)
print(a*b*c)

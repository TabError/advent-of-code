import collections as c
d=c.Counter(map(int,open(0).readlines()))
*_,x,y,z=sorted(d,key=d.__getitem__)
print(x*y*z)

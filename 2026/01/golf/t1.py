import collections as c
data = list(map(int,open(0).readlines()))
a, b, c = sorted(c.Counter(data).items(), key=lambda t: t[1])[-3:]
print(a[0] * b[0] * c[0])

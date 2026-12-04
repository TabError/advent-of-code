t = open(0).read().strip()
m = dict(zip("roygbv", range(100)))
l = [m[b] - m[a] for a, b in zip("r" + t, t)]
r = sum(e % 6 if e else 6 for e in l)
print(r)

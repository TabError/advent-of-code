from collections import Counter

data = open(0).read().splitlines()
d = Counter(map(int, data))
a, b, c, *_, x, y, z = sorted(d, key=lambda k: d[k])
print(x * y * z)
print(a * b * c)

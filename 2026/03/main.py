data = open(0).read().splitlines()

w = len(data[0])
h = len(data)

counter_hash = 0
counter_a = 0
counter_b = 0

for i in range(h):
    for j in range(w):
        if data[i][j] == "#":
            counter_hash += 1

            # part a
            for off in range(1, min(h - i, w - j)):
                if (
                    data[i][j + off] == "#"
                    and data[i + off][j] == "#"
                    and data[i + off][j + off] == "#"
                ):
                    counter_a += 1

            # part b
            for i2 in range(i, h):
                for j2 in range(j + 1, w):
                    if data[i2][j2] == "#":
                        dx = i2 - i
                        dy = j2 - j

                        i3 = i2 + dy
                        j3 = j2 - dx

                        i4 = i3 - dx
                        j4 = j3 - dy

                        assert i4 - dy == i
                        assert j4 + dx == j

                        if (
                            0 <= i3 < h
                            and 0 <= j3 < w
                            and 0 <= i4 < h
                            and 0 <= j4 < w
                            and data[i3][j3] == "#"
                            and data[i4][j4] == "#"
                        ):
                            counter_b += 1

print(counter_a)
print(counter_b)

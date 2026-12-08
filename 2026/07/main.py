from collections import defaultdict

data = open(0).read().splitlines()


# preprocessing
zs = dict(line.split(" is ") for line in data)
for k, v in zs.copy().items():
    if "from" in v:
        d, o = v.split(" from ")
        dx, dy = map(int, d.split(","))
        zs[o] = f"{-dx},{-dy} from {k}"

for k, v in zs.items():
    if "between" in v:
        l = v.split()
        if l[1] > l[3]:
            l[1], l[3] = l[3], l[1]
        zs[k] = " ".join(l)

# counts: dict[str, int] = defaultdict(int)
replacer: dict[str, str] = {}
# counter = 0
for k, v in zs.items():
    for kk, vv in zs.items():
        if k > kk:
            continue
        if k != kk and v == vv:
            # counts[k] += 1
            # counts[kk] += 1
            # print(k, kk)
            # counter += 1
            # kkk = f"XX{counter:03d}XX"
            kkk = k + "><" + kk
            replacer[k] = kkk
            replacer[kk] = kkk
# print(counts)


type Coord = tuple[int, int]

# preconditions = defaultdict(list)
opening = defaultdict(list)
ready = []

instructions: dict[str, list[tuple]] = defaultdict(list)
for k, v in zs.items():
    if k in replacer:
        print(k, replacer[k])
        k = replacer[k]

    if "at" in v:
        s = v.split()
        assert len(s) == 2
        cx, cy = map(int, s[1].split(","))
        ins = ("at", (cx, cy))
        # coords[k] = cx, cy
        ready.append(k)
    elif "from" in v:
        d, o = v.split(" from ")
        if o in replacer:
            o = replacer[o]
        dx, dy = map(int, d.split(","))
        ins = ("from", (dx, dy), o)
        # preconditions[k].append((o,))
        opening[o].append(k)
    elif "between" in v:
        l = v.split()
        a, b = l[1], l[3]
        if a in replacer:
            a = replacer[a]
        if b in replacer:
            b = replacer[b]
        ins = ("between", (a, b))
        # preconditions[k].append((l[1], l[3]))
        opening[a].append(k)
        opening[b].append(k)
    else:
        assert False
    instructions[k].append(ins)

    # if "from" in v:
    #     d, o = v.split(" from ")
    #     if o in replacer:
    #         o = replacer[o]
    #     dx, dy = map(int, d.split(","))
    #     ins = ("from", (-dx, -dy), k)
    #     opening[k].append(o)
    #     instructions[o].append(ins)

coords: dict[str, Coord] = {}
i = 0
while i < len(ready):
    k = ready[i]
    if k not in coords:
        for ins in instructions[k]:
            t, *r = ins
            if t == "at":
                coords[k] = r[0]
                ready += opening[k]
            elif t == "from":
                (dx, dy), o = r
                if o not in coords:
                    continue
                ox, oy = coords[o]
                coords[k] = ox + dx, oy + dy
                ready += opening[k]
            elif t == "between":
                a, b = r[0]
                if a not in coords or b not in coords:
                    continue
                ax, ay = coords[a]
                bx, by = coords[b]
                x = ax + bx
                y = ay + by
                assert x % 2 == 0
                assert y % 2 == 0
                coords[k] = (ax + bx) // 2, (ay + by) // 2
                ready += opening[k]
            else:
                assert False
    i += 1
    if i % 10 == 0:
        print(i)


cs = set(coords)
rem = set(instructions) - cs
print(cs)
print(rem)


# r = solve("SHOVEL")
# assert r is not None
# x, y = coords["SHOVEL"]
# print(f"{x},{y}")

# print("X" in replacer)
# print("X" in zs, zs["X"])

# x, y = coords["X"]
# print(f"{x},{y}")


# part 2

# WJB is -262,-301 from X
# instructions["X"] = "+262,+301 from WJB"

# r = solve("X")
# x, y = solve("X")
# print(f"{x},{y}")

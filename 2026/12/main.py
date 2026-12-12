from queue import PriorityQueue

type Pos = tuple[int, int]
type Pos1 = tuple[int, int, str]

M = 9
H = 19

# # for example
# M = 2
# H = 5


def solve(data: str):
    rec = {}
    mun = {}
    for room in data.split("\n\n\n"):
        name, r, m = room.split("\n\n")
        name = name.split('"')[1]
        rec[name] = r.splitlines()
        mun[name] = m.splitlines()

    # ========== Layer 0 ==========
    def find_dist(room: list[str], s: Pos, e: Pos) -> int | None:
        dists = {s: 0}
        queue = [s]

        i = 0
        while i < len(queue):
            x, y = c = queue[i]
            d = dists[c]
            for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if (nx, ny) == e:
                    return d + 1
                if (
                    0 <= nx < H
                    and 0 <= ny < H
                    and room[nx][ny] == "."
                    and (nx, ny) not in dists
                ):
                    queue.append((nx, ny))
                    dists[(nx, ny)] = d + 1

            i += 1
        return None

    DIRS = "LRTB"
    DOORS = {
        "L": (M, 0),
        "R": (M, H - 1),
        "T": (0, M),
        "B": (H - 1, M),
    }

    all_dists: list[dict[str, dict[Pos1, dict[Pos1, int]]]] = []

    all_dists.append({})
    for n, room in mun.items():
        di = {}
        assert room[0][M] == "."
        assert room[M][0] == "."
        assert room[H - 1][M] == "."
        assert room[M][H - 1] == "."

        l = []
        for s, e in ((fr, to) for fr in DIRS for to in DIRS if fr != to):
            d = find_dist(room, DOORS[s], DOORS[e])
            # all_dists[(n, 0, s, e)] = d
            if d is not None:
                k = *DOORS[s], s
                kk = *DOORS[e], e
                if k not in di:
                    di[k] = {}
                di[k][kk] = d
            l.append(d)
        all_dists[0][n] = di
        print(n, l)

    # ========== Layer 1 ==========

    def find_r_dist(
        room: list[str],
        dm: dict[str, dict[Pos1, dict[Pos1, int]]],
        s: Pos1,
        dep: int,
    ):
        queue = PriorityQueue()
        queue.put((0, s))
        dists: dict[Pos1, int] = {}

        while not queue.empty():
            # print("iter")
            d, v = queue.get()
            if v in dists:
                assert dists[v] <= d
                continue
            dists[v] = d
            x, y, s = v

            # get char of v
            cx, px = divmod(x, H**depth)
            cy, py = divmod(y, H**depth)
            v_l = (px, py, s)

            char_l = room[cx][cy]

            if char_l in dm and v_l in dm[char_l]:
                for ov_l in dm[char_l][v_l]:
                    opx, opy, os = ov_l
                    opx = cx * H**dep + opx
                    opy = cy * H**dep + opy
                    ov = (opx, opy, os)
                    if ov not in dists:
                        queue.put((d + dm[char_l][v_l][ov_l], ov))

            if s == "L":
                o = x, y - 1, "R"
            elif s == "R":
                o = x, y + 1, "L"
            elif s == "T":
                o = x - 1, y, "B"
            elif s == "B":
                o = x + 1, y, "T"
            else:
                assert False

            ox, oy, _ = o
            if 0 <= ox < H ** (dep + 1) and 0 <= oy < H ** (dep + 1) and o not in dists:
                queue.put((d + 1, o))
        return dists

    print(sum(len(d) for d in all_dists[0].values()))

    for depth in range(1, 10):
        all_dists.append({})
        print("-" * 80)
        for n, room in rec.items():
            print("Room", n)
            if n == "T":
                print(" * " * 30)

            for i, row in enumerate(room):
                for j, char in enumerate(row):
                    if char not in all_dists[depth - 1]:
                        continue
                    # check for char which opening it has to your outer border and give it as start after translating pos
                    for x, y, r in all_dists[depth - 1][char]:
                        if (
                            (i == 0 and x == 0 and r == "T")
                            or (i == H - 1 and x == H**depth - 1 and r == "B")
                            or (j == 0 and y == 0 and r == "L")
                            or (j == H - 1 and y == H**depth - 1 and r == "R")
                        ):
                            s = i * H**depth + x, j * H**depth + y, r
                            # res = find_r_dist(room, ad[depth - 1][char], s)
                            res = find_r_dist(room, all_dists[depth - 1], s, depth)
                            # print(res)
                            # print("=" * 50)
                            for e in res:
                                if s == e:
                                    continue
                                ox, oy, rr = e
                                if (
                                    (ox == 0 and rr == "T")
                                    or (ox == H ** (depth + 1) - 1 and rr == "B")
                                    or (oy == 0 and rr == "L")
                                    or (oy == H ** (depth + 1) - 1 and rr == "R")
                                ):
                                    print(s, e, res[e])
                                    if n not in all_dists[depth]:
                                        all_dists[depth][n] = {}
                                    if s not in all_dists[depth][n]:
                                        all_dists[depth][n][s] = {}
                                    all_dists[depth][n][s][e] = res[e]

    # print(all_dists)
    print(0)


def main():
    with open(0, "r") as f:
        puzzle = f.read()

    solve(puzzle)


if __name__ == "__main__":
    main()

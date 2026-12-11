def solve(data: str):
    puzzles = data.split("\n\n")

    def s1(maze):
        maze = maze.splitlines()

        type Coord = tuple[int, int]
        bots: list[Coord] = []
        shelters: list[Coord] = []
        paths: set[Coord] = set()
        for i, line in enumerate(maze):
            for j, c in enumerate(line):
                if c == "@":
                    bots.append((i, j))
                    paths.add((i, j))
                if c == "S":
                    shelters.append((i, j))
                    paths.add((i, j))
                if c == ".":
                    paths.add((i, j))
        # print(len(bots))

        def neighbors(x, y):
            return [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]

        def bfs1(b: Coord, s: Coord) -> int:
            seen: set[Coord] = {b}
            queue = [(*b, 0)]
            i = 0
            while len(queue) > i:
                x, y, d = queue[i]
                if (x, y) == s:
                    return d

                for n in neighbors(x, y):
                    if n in paths and n not in seen:
                        queue.append((*n, d + 1))
                        seen.add(n)
                i += 1

            assert False

        p1 = sum(bfs1(b, s) for b, s in zip(bots, shelters))
        # print(p1)

        def bfs2(s: Coord) -> dict[Coord, int]:
            dists: dict[Coord, int] = {s: 0}
            queue = [s]
            i = 0
            while len(queue) > i:
                c = queue[i]
                d = dists[c]
                for n in neighbors(*c):
                    if n in paths and n not in dists:
                        dists[n] = d + 1
                        queue.append(n)
                i += 1
            return dists

        dists = [bfs2(s) for s in shelters]

        seen: set[tuple[Coord, ...]] = {tuple(bots)}
        queue: list[tuple[tuple[Coord, ...], int]] = [(tuple(bots), 0)]
        target = tuple(shelters)
        i = 0
        while i < len(queue):
            poss, d = queue[i]

            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                new_poss = [(bx + dx, by + dy) for bx, by in poss]
                new_poss = [np if np in paths else p for np, p in zip(new_poss, poss)]
                new_poss = tuple(new_poss)
                # if new_poss not in seen:
                if new_poss not in seen and any(
                    dis[np] == 0 or dis[np] < dis[p] or (dis[np] == dis[p] and np != p)
                    for dis, np, p in zip(dists, new_poss, poss)
                ):
                    if new_poss == target:
                        return p1, d + 1
                    queue.append((new_poss, d + 1))
                    seen.add(new_poss)
                    if len(seen) % 1_000_000 == 0:
                        print(f"Seen {len(seen) // 1_000_000:2d}Mio; Steps {d + 1:2d}")
            i += 1
        assert False

    res_a, res_b = 1, 1
    for i, p in enumerate(puzzles, 1):
        ra, rb = s1(p)
        print(f"Puzzle {i}: {ra} - {rb}")
        res_a *= ra
        res_b *= rb
    print(res_a)
    print(res_b)


def main():
    with open(0, "r") as f:
        puzzle = f.read()

    solve(puzzle)


if __name__ == "__main__":
    main()

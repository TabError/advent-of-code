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

        def bfs(b: Coord) -> int:
            seen: set[Coord] = {b}
            queue = [(*b, 0)]
            i = 0
            while len(queue) > i:
                x, y, d = queue[i]
                if (x, y) in shelters:
                    return d

                for n in neighbors(x, y):
                    if n in paths and n not in seen:
                        queue.append((*n, d + 1))
                        seen.add(n)
                i += 1

            assert False

        return sum(bfs(b) for b in bots)

    res = 1
    for p in puzzles:
        res *= s1(p)
    print(res)


def main():
    with open(0, "r") as f:
        puzzle = f.read()

    solve(puzzle)


if __name__ == "__main__":
    main()

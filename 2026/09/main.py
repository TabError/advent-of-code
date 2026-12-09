def solve(data: str):
    grid = [list(row) for row in data.splitlines()]
    h, w = len(grid), len(grid[0])

    queue = [(0, 0), (0, w - 1), (h - 1, 0), (h - 1, w - 1)]
    for i, row in enumerate(grid):
        for j, c in enumerate(row):
            if c in "FJL7-|#":
                queue.append((i + 1, j))
                queue.append((i - 1, j))
                queue.append((i, j + 1))
                queue.append((i, j - 1))

    k = 0
    while k < len(queue):
        i, j = queue[k]
        k += 1

        if i < 0 or i >= h or j < 0 or j >= w or grid[i][j] != ".":
            continue

        possibles = set("FJL7-|")
        # towards, waywards = 0, 0
        if i == 0 or grid[i - 1][j] in "LJ-#":
            possibles -= set("LJ|")
            # towards += 1
        elif grid[i - 1][j] in "F7|":
            possibles -= set("F7-")
            # waywards += 1
        else:
            assert grid[i - 1][j] == "."

        if i == h - 1 or grid[i + 1][j] in "F7-#":
            possibles -= set("F7|")
        elif grid[i + 1][j] in "JL|":
            possibles -= set("JL-")
        else:
            assert grid[i + 1][j] == ".", f"{i - 1},{j}"

        if j == 0 or grid[i][j - 1] in "J7|#":
            possibles -= set("J7-")
        elif grid[i][j - 1] in "FL-":
            possibles -= set("FL|")
        else:
            assert grid[i][j - 1] == "."

        if j == w - 1 or grid[i][j + 1] in "FL|#":
            possibles -= set("FL-")
        elif grid[i][j + 1] in "J7-":
            possibles -= set("J7|")
        else:
            assert grid[i][j + 1] == ".", f"{i},{j + 1} {grid[i][j + 1]}"

        assert len(possibles) > 0, f"{i},{j} {grid[i][j]}"

        if len(possibles) == 1:
            c = possibles.pop()
            grid[i][j] = c
            queue.append((i + 1, j))
            queue.append((i - 1, j))
            queue.append((i, j + 1))
            queue.append((i, j - 1))

    # for r in grid[:4]:
    #     print("".join(r))

    base_times = {
        "|": 2,
        "-": 3,
        "F": 5,
        "7": 7,
        "L": 11,
        "J": 13,
        ".": 0,
        "#": 0,
    }
    res = 0
    for i, row in enumerate(grid):
        for j, c in enumerate(row):
            res += base_times[c] * (1 + i + j * 1000)

    print(res)


def main():
    with open(0, "r") as f:
        puzzle = f.read()

    solve(puzzle)


if __name__ == "__main__":
    main()

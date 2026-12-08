data = open(0).read().splitlines()

# create adjecency list
wires: dict[int, set[int]] = {}
for line in data:
    k, vs = line.split("-")
    k = int(k)
    if k not in wires:
        wires[k] = set()
    for v in vs.split(","):
        v = int(v)
        wires[k].add(v)
        if v not in wires:
            wires[v] = set()
        wires[v].add(k)
# print(wires)
num_rows = int(len(wires) ** (1 / 2))
assert num_rows**2 == len(wires)
assert num_rows > 2
assert num_rows % 2 == 1

# find row by row
grid: list[list[int]] = []
used: set[int] = set()
row: list[int] = []


def rem_neighbors(bulb) -> list[int]:
    return [n for n in wires[bulb] if n not in used]


# first row
corners = {k for k, v in wires.items() if len(v) == 2}
assert len(corners) == 4
a = corners.pop()
row.append(a)
used.add(a)
while a not in corners:
    assert len(rem_neighbors(a)) == 2
    a = min(rem_neighbors(a), key=lambda n: len(rem_neighbors(n)))
    row.append(a)
    used.add(a)
grid.append(row)

# other rows
while len(grid) < num_rows:
    # every element in row has only one remaining neighbor
    row = [rem_neighbors(e)[0] for e in row]
    used.update(row)
    grid.append(row)


# part a
middle_idx = num_rows // 2
print(grid[middle_idx][middle_idx])


# part b
type Coord = tuple[int, int]
type CoordDiff = tuple[int, int]
type CoordDict = dict[int, Coord]
rcoords: CoordDict = {
    1: (47, 30),
    2: (29, 59),
    3: (56, 35),
}

bulbs_of_interest: set[int] = {1, 2, 3, 2026}


def get_coords(bulbs: set[int]) -> CoordDict:
    coords: CoordDict = {}
    for i, row in enumerate(grid):
        for j, bulb in enumerate(row):
            if bulb in bulbs:
                coords[bulb] = (i, j)
    return coords


def coord_diff(c: Coord, cc: Coord) -> CoordDiff:
    return cc[0] - c[0], cc[1] - c[1]


def get_diff_pairs(
    rcrds: CoordDict, crds: CoordDict
) -> list[tuple[CoordDiff, CoordDiff]]:
    rdiffs = [
        coord_diff(rcrds[1], rcrds[2]),
        coord_diff(rcrds[1], rcrds[3]),
        coord_diff(rcrds[2], rcrds[3]),
    ]
    diffs = [
        coord_diff(crds[1], crds[2]),
        coord_diff(crds[1], crds[3]),
        coord_diff(crds[2], crds[3]),
    ]
    return list(zip(rdiffs, diffs))


coords = get_coords(bulbs_of_interest)
# print(get_diff_pairs(rcoords, coords))


# check if transpose needed
def transpose_needed(rcrds: CoordDict, crds: CoordDict) -> bool:
    diff_pairs = get_diff_pairs(rcrds, crds)
    not_needed = [
        abs(dx1) == abs(dx2) and abs(dy1) == abs(dy2)
        for ((dx1, dy1), (dx2, dy2)) in diff_pairs
    ]
    needed = [
        abs(dx1) == abs(dy2) and abs(dy1) == abs(dx2)
        for ((dx1, dy1), (dx2, dy2)) in diff_pairs
    ]
    assert all(needed) ^ all(not_needed)  # either a or b must be true
    return all(needed)


if transpose_needed(rcoords, coords):
    grid = list(map(list, zip(*grid)))
    coords = get_coords(bulbs_of_interest)
# print(get_diff_pairs(rcoords, coords))


# check if reflect on x needed
def reflect_x_needed(rcrds: CoordDict, crds: CoordDict) -> bool:
    diff_pairs = get_diff_pairs(rcrds, crds)
    not_needed = [dx1 == dx2 for ((dx1, _), (dx2, _)) in diff_pairs]
    needed = [dx1 == -dx2 for ((dx1, _), (dx2, _)) in diff_pairs]
    assert all(needed) ^ all(not_needed)  # either a or b must be true
    return all(needed)


if reflect_x_needed(rcoords, coords):
    grid = list(map(list, map(reversed, grid)))
    coords = get_coords(bulbs_of_interest)
# print(get_diff_pairs(rcoords, coords))


# check if reflect on y needed
def reflect_y_needed(rcrds: CoordDict, crds: CoordDict) -> bool:
    diff_pairs = get_diff_pairs(rcrds, crds)
    not_needed = [dy1 == dy2 for ((dx1, dy1), (dx2, dy2)) in diff_pairs]
    needed = [dy1 == -dy2 for ((dx1, dy1), (dx2, dy2)) in diff_pairs]
    assert all(needed) ^ all(not_needed)  # either a or b must be true
    return all(needed)


if reflect_y_needed(rcoords, coords):
    grid = list(map(list, map(reversed, grid)))
    coords = get_coords(bulbs_of_interest)
# print(get_diff_pairs(rcoords, coords))


# translate to so that it fits
c2026x = coords[2026][0] - coords[1][0] + rcoords[1][0]
c2026y = coords[2026][1] - coords[1][1] + rcoords[1][1]

# output
print(f"{c2026x},{c2026y}")

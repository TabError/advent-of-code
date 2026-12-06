package main

// import ba "core:container/bit_array"
import "core:fmt"
import "core:math"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:time"

Coord :: struct {
    x, y: int,
}
CoordDiff :: struct {
    x, y: int,
}

MAX_EXPECTED_ROWS :: 50
MAX_EXPECTED_NUMS :: MAX_EXPECTED_ROWS * MAX_EXPECTED_ROWS
ADJ: [MAX_EXPECTED_NUMS][dynamic; 4]int
GRID: [MAX_EXPECTED_ROWS][dynamic; MAX_EXPECTED_ROWS]int
// NODE_SET :: bit_set[0 ..< MAX_EXPECTED_NUMS;[40]u64] // bit_approach
USED: [MAX_EXPECTED_NUMS]bool

RC1: Coord : {47, 30}
RC2: Coord : {29, 59}
RC3: Coord : {56, 35}

read_input :: proc() -> (s: []string) {
    data, err := os.read_entire_file_from_file(os.stdin, context.allocator)
    if err != nil {
        fmt.eprintln("failed to read stdin")
        os.exit(1)
    }
    return strings.split_lines(strings.trim_space(string(data)))
}

find_coords :: proc(val: int, range: int) -> (c: Coord, ok: bool) {
    for i in 0 ..< range {
        for j in 0 ..< range {
            if GRID[i][j] == val do return {i, j}, true
        }
    }
    return
}

dist_coords :: proc(c1, c2: Coord) -> CoordDiff {
    return {c2.x - c1.x, c2.y - c1.y}
}
current_dists :: proc(range: int) -> (a, b, c: CoordDiff) {
    c1 := find_coords(1, range) or_else panic("")
    c2 := find_coords(2, range) or_else panic("")
    c3 := find_coords(3, range) or_else panic("")
    a = dist_coords(c1, c2)
    b = dist_coords(c1, c3)
    c = dist_coords(c2, c3)
    return a, b, c
}

coord_axis_order_correct :: proc(cd1, cd2: CoordDiff) -> bool {
    return abs(cd1.x) == abs(cd2.x) && abs(cd1.y) == abs(cd2.y)
}
coord_axis_order_swap_ok :: proc(cd1, cd2: CoordDiff) -> bool {
    return abs(cd1.x) == abs(cd2.y) && abs(cd1.y) == abs(cd2.x)
}
coord_axis_x_correct :: proc(cd1, cd2: CoordDiff) -> bool {
    return cd1.x == cd2.x
}
coord_axis_x_reflect_ok :: proc(cd1, cd2: CoordDiff) -> bool {
    return cd1.x == -cd2.x
}
coord_axis_y_correct :: proc(cd1, cd2: CoordDiff) -> bool {
    return cd1.y == cd2.y
}
coord_axis_y_reflect_ok :: proc(cd1, cd2: CoordDiff) -> bool {
    return cd1.y == -cd2.y
}
all :: proc(
    p: proc(rc, c: CoordDiff) -> bool,
    rcd1, cd1, rcd2, cd2, rcd3, cd3: CoordDiff,
) -> bool {
    return p(rcd1, cd1) && p(rcd2, cd2) && p(rcd3, cd3)
}


main :: proc() {
    tick := time.tick_now()

    // input handling
    data := read_input()
    // fmt.eprintln(len(data))
    // fmt.eprintln(data)

    // bit_array :: works
    // bit_set? :: does not work atm https://github.com/odin-lang/Odin/issues/8152
    // bool array :: works

    // used := ba.create(MAX_EXPECTED_NUMS)

    for line in data {
        line := line
        k_str := strings.split_iterator(&line, "-") or_else panic("")
        k := strconv.parse_int(k_str) or_else panic("")
        // ba.unsafe_set(used, k)
        USED[k] = true
        for v_str in strings.split_iterator(&line, ",") {
            v := strconv.parse_int(v_str) or_else panic("")
            // ba.unsafe_set(used, v)
            USED[v] = true
            append(&ADJ[k], v)
            append(&ADJ[v], k)
        }
    }

    // fmt.eprintln(adj)
    fmt.eprintln("Input handling: ", time.tick_lap_time(&tick))

    /// [Calculation]
    num_nodes: int = 0
    // bait := ba.make_iterator(used)
    // for i in ba.iterate_by_set(&bait) do num_nodes += 1
    for v in USED do if v do num_nodes += 1
    num_rows: int = cast(int)math.sqrt(cast(f64)num_nodes)
    assert(num_rows * num_rows == num_nodes)

    corners: [dynamic; 4]int
    // bait = ba.make_iterator(used)
    // for n in ba.iterate_by_set(&bait) do if len(ADJ[n]) == 2 do append(&corners, n)
    for n, i in USED do if n do if len(ADJ[i]) == 2 do append(&corners, i)
    a: int = pop(&corners)

    /// 1) first row
    // ba.clear(used)
    for n, i in USED do USED[i] = false
    append(&GRID[0], a)
    // ba.unsafe_set(used, a)
    USED[a] = true
    for i in 1 ..< num_rows {
        min_v: int
        min_nb := 5
        for v in ADJ[a] {
            // if ba.unsafe_get(used, v) do continue
            if USED[v] do continue
            unused_nb := 0
            // for nb in ADJ[v] do if !ba.unsafe_get(used, nb) do unused_nb += 1
            for nb in ADJ[v] do if !USED[nb] do unused_nb += 1
            if unused_nb < min_nb {
                min_nb = unused_nb
                min_v = v
            }
        }
        append(&GRID[0], min_v)
        // ba.unsafe_set(used, min_v)
        USED[min_v] = true
        a = min_v
    }
    // fmt.eprintln(GRID[0])

    /// 2) all other rows
    for i in 1 ..< num_rows {
        for v in GRID[i - 1] {
            for nb in ADJ[v] {
                // if !ba.unsafe_get(used, nb) {
                if !USED[nb] {
                    append(&GRID[i], nb)
                    // ba.unsafe_set(used, nb)
                    USED[nb] = true
                }
            }
        }
    }
    // fmt.eprintln(GRID)
    fmt.println(GRID[num_rows / 2][num_rows / 2])
    fmt.eprintln("Calculation 1:  ", time.tick_lap_time(&tick))

    /// Part 2
    rcda := dist_coords(RC1, RC2)
    rcdb := dist_coords(RC1, RC3)
    rcdc := dist_coords(RC2, RC3)

    cda, cdb, cdc := current_dists(num_rows)

    // check transpose needed
    if all(coord_axis_order_swap_ok, rcda, cda, rcdb, cdb, rcdc, cdc) {
        fmt.eprintln("Transpose!")
        // do transpose logic
        for i in 1 ..< num_rows {
            for j in 0 ..< i {
                GRID[i][j], GRID[j][i] = GRID[j][i], GRID[i][j]
            }
        }
        // update coordinates and their diffs
        cda, cdb, cdc = current_dists(num_rows)
    } else do fmt.eprintln("No Transpose!")
    assert(all(coord_axis_order_correct, rcda, cda, rcdb, cdb, rcdc, cdc))

    // check x axis reflect needed
    if all(coord_axis_x_reflect_ok, rcda, cda, rcdb, cdb, rcdc, cdc) {
        fmt.eprintln("x-Reflect!")
        // do reflect logic
        slice.reverse(GRID[:])
        // update coordinates and their diffs
        cda, cdb, cdc = current_dists(num_rows)
    } else do fmt.eprintln("No x-Reflect!")
    assert(all(coord_axis_x_correct, rcda, cda, rcdb, cdb, rcdc, cdc))

    // check y axis reflect needed
    if all(coord_axis_y_reflect_ok, rcda, cda, rcdb, cdb, rcdc, cdc) {
        fmt.eprintln("y-Reflect!")
        // do reflect logic
        for &array in GRID do slice.reverse(array[:])
        // update coordinates and their diffs
        cda, cdb, cdc = current_dists(num_rows)
    } else do fmt.eprintln("No y-Reflect!")
    assert(all(coord_axis_y_correct, rcda, cda, rcdb, cdb, rcdc, cdc))

    c2026 := find_coords(2026, num_rows) or_else panic("")
    c1 := find_coords(1, num_rows) or_else panic("")
    cdr := dist_coords(c1, RC1)
    RC2026: Coord = {c2026.x + cdr.x, c2026.y + cdr.y}
    fmt.printfln("{:d},{:d}", RC2026.x, RC2026.y)
    fmt.eprintln("Calculation 2:  ", time.tick_lap_time(&tick))
}

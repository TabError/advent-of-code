package main

import "core:fmt"
import "core:os"
import "core:strings"

coord :: struct {
    i: int,
    j: int,
}

main :: proc() {
    // input handling
    input, err := os.read_entire_file_from_file(os.stdin, context.allocator)
    if err != nil {
        fmt.eprintln("failed to read stdin")
        os.exit(1)
    }
    // fmt.println(len(input))
    // fmt.println(string(input))

    data := strings.split_lines(strings.trim_space(string(input)))
    w := len(data[0])
    h := len(data)

    list: [dynamic]coord

    // alternative 1: map
    SetMap :: map[coord]struct{}
    set_map := make(SetMap)
    defer delete(set_map)
    // alternative 2: bit_set
    set: bit_set[0 ..< 20000;[313]u64]
    // alternative 3: bit_array
    // todo

    for line, i in data {
        for r, j in line {
            if r == '#' {
                append(&list, {i, j})
                set_map[{i, j}] = {}
            }
        }
    }

    // solution

    counter_a := 0
    counter_b := 0

    di, dj: int
    c3, c4: coord
    for c in set_map {
        for off in 1 ..< min(h - c.i, w - c.j) {
            if ({c.i, c.j + off} in set_map) &&
               {c.i + off, c.j} in set_map &&
               {c.i + off, c.j + off} in set_map {
                counter_a += 1
            }
        }
    }

    for c1, k in list {
        for c2 in list[k:] {
            di = c2.i - c1.i
            dj = c2.j - c1.j
            if dj < 1 {continue}

            c3 = {c2.i + dj, c2.j - di}
            c4 = {c3.i - di, c3.j - dj}

            if c3 in set_map && c4 in set_map {counter_b += 1}
        }
    }

    fmt.println(counter_a)
    fmt.println(counter_b)
}

package main

import "core:fmt"
import "core:os"
import "core:strings"

read_input :: proc() -> (s: []string) {
    data, err := os.read_entire_file_from_file(os.stdin, context.allocator)
    if err != nil {
        fmt.eprintln("failed to read stdin")
        os.exit(1)
    }
    return strings.split_lines(strings.trim_space(string(data)))
}

color_to_index :: proc(x: rune) -> (i: int, found: bool) {
    switch x {
    case 'r':
        return 0, true
    case 'o':
        return 1, true
    case 'y':
        return 2, true
    case 'g':
        return 3, true
    case 'b':
        return 4, true
    case 'v':
        return 5, true
    case:
        return 0, false
    }
}

distance :: proc(a: int, b: int) -> (r: int) {
    r = (b - a) %% 6
    if r == 0 {r = 6}
    return r
}

main :: proc() {
    // input handling
    data := read_input()
    // fmt.println(len(data))
    // fmt.println(data)

    assert(len(data) == 1)
    seq: string = data[0]

    // part 1 variables
    res := 0
    lv := 0

    // part 2 variables
    counter := 0
    Color_Set :: bit_set['a' ..= 'z']
    colors: Color_Set

    // calculation
    v: int
    ok: bool
    for b in seq {
        v, ok = color_to_index(b)
        if !ok {continue}
        res += distance(lv, v)
        lv = v
        counter += 1
        colors += {cast(rune)b}
    }
    fmt.println(res)
    fmt.println(6 * counter - card(colors))
}

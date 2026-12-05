package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:time"

read_input :: proc() -> (s: []string) {
    data, err := os.read_entire_file_from_file(os.stdin, context.allocator)
    if err != nil {
        fmt.eprintln("failed to read stdin")
        os.exit(1)
    }
    return strings.split_lines(strings.trim_space(string(data)))
}

fewest_instructions :: proc(barcode: string) -> (instructions: int = 0) {
    for l in 1 ..= len(barcode) {
        check: {
            for start in 0 ..< l {
                cr: rune // compare rune
                for r, i in barcode {
                    if i % l == start {
                        if r != '?' {
                            if cr == 0 do cr = r
                            if cr != r do break check
                        }
                    }
                }
            }
            return l
        }
    }
    return len(barcode)
}

main :: proc() {
    tick := time.tick_now()

    // input handling
    data := read_input()
    fmt.eprintln("Input handling: ", time.tick_lap_time(&tick))
    // fmt.println(len(data))
    // fmt.println(data)

    // calculation
    res_a, res_b: int

    for line in data {
        res_a += fewest_instructions(line)
    }
    fmt.println(res_a)
    fmt.eprintln("Part a:         ", time.tick_lap_time(&tick))

    all := strings.join(data, "")
    res_b = fewest_instructions(all)
    fmt.println(res_b)
    fmt.eprintln("Part b:         ", time.tick_lap_time(&tick))
}

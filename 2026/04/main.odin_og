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
    pat: [dynamic]rune
    resize(&pat, len(barcode))
    for l in 1 ..< len(barcode) {
        clear(&pat)
        resize(&pat, l)

        fits := true
        for c, i in barcode {
            if c != '?' {
                if pat[i % l] == 0 {
                    pat[i % l] = c
                } else if pat[i % l] != c {
                    fits = false
                    break
                }
            }
        }
        if fits {return l}
    }
    return len(barcode)
}

main :: proc() {
    tick := time.tick_now()

    // input handling
    data := read_input()
    fmt.eprintln("Input handling: ",time.tick_lap_time(&tick))
    // fmt.println(len(data))
    // fmt.println(data)

    // calculation
    res_a, res_b : int

    for line in data {
        res_a += fewest_instructions(line)
    }
    fmt.println(res_a)
    fmt.eprintln("Part a:         ",time.tick_lap_time(&tick))

    res_b = fewest_instructions(strings.join(data, ""))
    fmt.println(res_b)
    fmt.eprintln("Part b:         ",time.tick_lap_time(&tick))
}

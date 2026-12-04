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

main :: proc() {
    tick := time.tick_now()

    // input handling
    data := read_input()
    fmt.eprintln("Input handling: ", time.tick_lap_time(&tick))
    fmt.eprintln(len(data))
    fmt.eprintln(data)

    // calculation
    res_a, res_b : int

    fmt.println(res_a)
    fmt.println(res_b)
    fmt.eprintln("Calculation:    ", time.tick_lap_time(&tick))
}

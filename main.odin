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

main :: proc() {
    // input handling
    data := read_input()
    fmt.println(len(data))
    fmt.println(data)

    // calculation
    res_a := 0
    res_b := 0


    fmt.println(res_a)
    fmt.println(res_b)
}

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
    // input handling
    data := read_input()
    // fmt.println(len(data))
    // fmt.println(data)

    // calculation
    res_a := 0
    res_b := 0

    for line in data {
        res_a += fewest_instructions(line)
    }

    res_b = fewest_instructions(strings.join(data, ""))

    fmt.println(res_a)
    fmt.println(res_b)
}

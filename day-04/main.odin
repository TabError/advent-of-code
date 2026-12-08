package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:time"

/// The DEV flag decides the control flow in this program.
DEV :: #config(DEV, ODIN_OPTIMIZATION_MODE < .Size)
/// 'odin run .' will just run the solve proc once.
/// 'odin run . -o:speed' will compile in an optimized mode and run the benchmark.
/// 'odin run . -o:speed -define:DEV=true' will compile optimized but run solve only once.

WARMUP :: 10_000
RUNS :: 50_000

RESULT_TYPE_1 :: int
RESULT_TYPE_2 :: int

@(optimization_mode = "none")
main :: proc() {
    input :=
        os.read_entire_file_from_file(
            os.stdin,
            context.allocator,
        ) or_else panic("")

    p1: RESULT_TYPE_1
    p2: RESULT_TYPE_2

    when DEV {
        p1, p2 = solve(input)
        fmt.printfln("Part 1:  %v", p1)
        fmt.printfln("Part 2:  %v", p2)
    } else {
        for _ in 0 ..< WARMUP {
            #force_no_inline solve(input)
        }

        duration: time.Duration
        for _ in 0 ..< RUNS {
            start := time.tick_now()
            p1, p2 = #force_no_inline solve(input)
            duration += time.tick_since(start)
        }
        duration /= RUNS

        fmt.printfln("Part 1:  %v", p1)
        fmt.printfln("Part 2:  %v", p2)
        fmt.printfln("Average time:  %v", duration)
    }
}

fewest_instructions :: proc(barcode: string) -> (instructions: int = 0) {
    lengths: for l in 1 ..= len(barcode) {
        for start in 0 ..< l {
            // cr: rune // compare rune
            // for r, i in barcode {
            //     if i % l == start {
            //         if r != '?' {
            //             if cr == 0 do cr = r
            //             if cr != r do continue lengths
            //         }
            //     }
            // }
            cb: u8 // compare byte
            for i: int = start; i < len(barcode); i += l {
                if b := barcode[i]; b != '?' {
                    if cb == 0 do cb = b
                    if cb != b do continue lengths
                }
            }
        }
        return l
    }
    return len(barcode)
}

solve :: proc(input: []byte) -> (res_a: RESULT_TYPE_1, res_b: RESULT_TYPE_2) {
    when DEV do tick := time.tick_now()

    /// Input handling
    data := strings.split_lines(strings.trim_space(string(input)))
    when DEV do fmt.eprintln("Input handling: ", time.tick_lap_time(&tick))

    /// Part 1
    for line in data do res_a += fewest_instructions(line)
    when DEV do fmt.eprintln("Calculation 1:  ", time.tick_lap_time(&tick))

    /// Part 2
    res_b = fewest_instructions(strings.join(data, ""))
    when DEV do fmt.eprintln("Calculation 2:  ", time.tick_lap_time(&tick))

    return res_a, res_b
}

package main

import "core:bytes"
import "core:fmt"
import "core:os"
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

solve :: proc(input: []byte) -> (res_a: RESULT_TYPE_1, res_b: RESULT_TYPE_2) {
    when DEV do tick := time.tick_now()

    fewest_instructions :: proc(barcode: []byte) -> int {
        lengths: for l in 1 ..< len(barcode) {
            for start in 0 ..< l {
                cb: u8 = 0 // compare byte
                for i := start; i < len(barcode); i += l {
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

    /// Input handling
    // ... nothing to handle ...
    when DEV do fmt.eprintln("Input handling: ", time.tick_lap_time(&tick))

    /// Part 1
    rem := input[:]
    for {
        idx := bytes.index_byte(rem, '\n')
        if idx == -1 do break
        res_a += fewest_instructions(rem[:idx])
        rem = rem[idx + 1:]
    }
    when DEV do fmt.eprintln("Calculation 1:  ", time.tick_lap_time(&tick))

    /// Part 2
    // remove new lines
    whole: [25_000]byte
    to: int
    for from := 0; from < len(input); from += 1 {
        if input[from] != '\n' {
            whole[to] = input[from]
            to += 1
        }
    }
    res_b = fewest_instructions(whole[:to])
    when DEV do fmt.eprintln("Calculation 2:  ", time.tick_lap_time(&tick))

    return res_a, res_b
}

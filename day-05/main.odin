package main

import ba "core:container/bit_array"
import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:time"

/// The DEV flag decides the control flow in this program.
DEV :: #config(DEV, ODIN_OPTIMIZATION_MODE < .Size)
/// 'odin run .' will just run the solve proc once.
/// 'odin run . -o:speed' will compile in an optimized mode and run the benchmark.
/// 'odin run . -o:speed -define:DEV=true' will compile optimized but run solve only once.

WARMUP :: 5_000
RUNS :: 10_000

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

    /// Input handling
    data := strings.split_lines(strings.trim_space(string(input)))
    buttons: [dynamic]string
    assert(len(data) == 1)
    for btn in strings.split_iterator(&data[0], " ") {
        btn := btn
        btn = strings.trim_left(btn, "[")
        btn = strings.trim_right(btn, "]")
        append(&buttons, btn)
    }
    when DEV do fmt.eprintln("Input handling: ", time.tick_lap_time(&tick))

    /// Part 1
    press :: proc(value: int, btn: string) -> (result: int) {
        // fmt.eprintln("Press", btn, "with", value)
        // buf: [8]byte
        if btn[0] == 'b' do return value / 10
        if btn[0] == 'o' {
            // oct: string = strconv.write_int(buf[:], cast(i64)value, 8)
            // return strconv.parse_int(oct) or_else panic("")
            value := value
            factor := 1
            for value != 0 {
                result += (value % 8) * factor
                value /= 8
                factor *= 10
            }
            return result
        }
        if btn[0] == '*' {
            // factor := strconv.parse_int(btn[1:]) or_else panic("")
            // return value * factor
            return value * int(btn[1] - '0')
        }
        if btn[0] == '/' {
            // divisor := strconv.parse_int(btn[1:]) or_else panic("")
            // return value / divisor
            return value / int(btn[1] - '0')
        }
        if len(btn) == 1 && '0' <= btn[0] && btn[0] <= '9' {
            return value * 10 + int(btn[0] - '0')
        }
        // value_str: string = strconv.write_int(buf[:], cast(i64)value, 10)
        // repl_str, _ := strings.replace_all(value_str, btn[:1], btn[3:])
        // return strconv.parse_int(repl_str) or_else panic("")
        result = value
        value := value
        from := int(btn[0] - '0')
        to := int(btn[3] - '0')
        factor := 10
        for _ in 0 ..< 4 {
            if value % factor == from do result += to - from
            value -= value %% factor
            from *= 10
            to *= 10
            factor *= 10
            if value == 0 do break
        }
        return result
    }

    set := ba.create(10_000)
    defer ba.destroy(set)

    val_a, val_b, val_c: int
    outer: for btn_a in buttons {
        val_a = press(0, btn_a)
        for btn_b in buttons {
            val_b = press(val_a, btn_b)
            for btn_c in buttons {
                val_c = press(val_b, btn_c)
                ba.set(set, val_c)
                // fmt.eprintln("set", val_c)
            }
        }
    }

    set_iter := ba.make_iterator(set)
    for v in ba.iterate_by_set(&set_iter) do res_a += v
    when DEV do fmt.eprintln("Calculation 1:  ", time.tick_lap_time(&tick))

    /// Part 2
    used: [10_000]bool
    used[0] = true
    list: [dynamic; 10_000]int
    append(&list, 0)

    v: int
    for i := 0; i < len(list); i += 1 {
        for b in buttons {
            v = press(list[i], b)
            if v < 10_000 && !used[v] {
                used[v] = true
                append(&list, v)
                // fmt.eprintln(len(list), v)
            }
        }
    }
    for v, i in used do if v do res_b += i
    when DEV do fmt.eprintln("Calculation 2:  ", time.tick_lap_time(&tick))

    return res_a, res_b
}

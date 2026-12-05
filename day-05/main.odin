package main

import ba "core:container/bit_array"
import "core:fmt"
import "core:os"
import "core:strconv"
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


press :: proc(value: int, btn: string) -> (result: int, ok: bool) {
    // fmt.eprintln("Press", btn, "with", value)
    if btn == "bksp" do return value / 10, true
    if btn == "oct" {
        // TODO: see if we can inline this?
        buf: [32]u8
        oct: string = strconv.write_int(buf[:], cast(i64)value, 8)
        // TODO: how does this even work ...
        // buf : strings.Builder
        // oct := strings.write_int(&buf, value, 8)
        return strconv.parse_int(oct)
    }
    if strings.has_prefix(btn, "*") {
        factor := strconv.parse_int(strings.trim_left(btn, "*")) or_return
        return value * factor, true
    }
    if strings.has_prefix(btn, "/") {
        divisor := strconv.parse_int(strings.trim_left(btn, "/")) or_return
        return value / divisor, true
    }
    if strings.contains(btn, "->") {
        nums := strings.split(btn, "->")
        // if len(nums) != 2 do return
        (len(nums) == 2) or_return
        buf: [32]u8
        value_str: string = strconv.write_int(buf[:], cast(i64)value, 10)
        repl_str, _ := strings.replace_all(value_str, nums[0], nums[1])
        return strconv.parse_int(repl_str)
    }
    if len(btn) == 1 && '0' <= btn[0] && btn[0] <= '9' {
        return value * 10 + int(btn[0] - '0'), true
    }
    return value, false
}


main :: proc() {
    tick := time.tick_now()

    // input handling
    data := read_input()
    fmt.eprintln("Input handling: ", time.tick_lap_time(&tick))
    // fmt.eprintln(len(data))
    // fmt.eprintln(data)

    // calculation
    res_a, res_b: int

    buttons: [dynamic]string
    assert(len(data) == 1)
    for btn in strings.split_iterator(&data[0], " ") {
        btn := btn
        btn = strings.trim_left(btn, "[")
        btn = strings.trim_right(btn, "]")
        append(&buttons, btn)
    }

    set := ba.create(10_000)
    defer ba.destroy(set)

    val_a, val_b, val_c: int
    outer: for btn_a in buttons {
        val_a = press(0, btn_a) or_break outer
        for btn_b in buttons {
            val_b = press(val_a, btn_b) or_break outer
            for btn_c in buttons {
                val_c = press(val_b, btn_c) or_break outer
                ba.set(set, val_c)
                // fmt.eprintln("set", val_c)
            }
        }
    }

    set_iter := ba.make_iterator(set)
    for v in ba.iterate_by_set(&set_iter) do res_a += v
    fmt.println(res_a)
    fmt.eprintln("Calculation 1:  ", time.tick_lap_time(&tick))

    ba.clear(set)
    ba.set(set, 0)
    list: [dynamic]int
    append(&list, 0)

    v: int
    for i := 0; i < len(list); i += 1 {
        for b in buttons {
            v = press(list[i], b) or_break
            if !ba.get(set, v) && v < 10_000 {
                ba.set(set, v)
                append(&list, v)
                // fmt.eprintln(len(list), v)
            }
        }
    }
    set_iter = ba.make_iterator(set)
    for v in ba.iterate_by_set(&set_iter) do res_b += v

    fmt.println(res_b)
    fmt.eprintln("Calculation 2:  ", time.tick_lap_time(&tick))
}

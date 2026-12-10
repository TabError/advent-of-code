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

WARMUP :: 2_000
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
    grid := bytes.split(bytes.trim(input, {'\n'}), {'\n'})
    H := len(grid)
    W := len(grid[0])

    when DEV do fmt.eprintln("Input handling: ", time.tick_lap_time(&tick))

    /// Part 1
    Coord :: struct {
        x, y: int,
    }
    Direction :: enum {
        Above,
        Below,
        Left,
        Right,
    }
    Constraint :: enum u8 {
        Must,
        MustNot,
        Can,
    }
    CLUE_ARRAY :: [140][140][Direction]Constraint

    update_clue :: proc(
        coord: Coord,
        grid: [][]byte,
        clue: ^[Direction]Constraint,
    ) {
        H, W := len(grid), len(grid[0])
        // above
        if coord.x == 0 do clue[.Above] = .MustNot
        else {
            switch c := grid[coord.x - 1][coord.y]; c {
            case 'F', '7', '|':
                clue[.Above] = .Must
            case 'J', 'L', '-', '#':
                clue[.Above] = .MustNot
            case:
                assert(c == '.')
                clue[.Above] = .Can
            }
        }

        // below
        if coord.x == H - 1 do clue[.Below] = .MustNot
        else {
            switch c := grid[coord.x + 1][coord.y]; c {
            case 'J', 'L', '|':
                clue[.Below] = .Must
            case 'F', '7', '-', '#':
                clue[.Below] = .MustNot
            case:
                assert(c == '.')
                clue[.Below] = .Can
            }
        }

        // left
        if coord.y == 0 do clue[.Left] = .MustNot
        else {
            switch c := grid[coord.x][coord.y - 1]; c {
            case 'F', 'L', '-':
                clue[.Left] = .Must
            case 'J', '7', '|', '#':
                clue[.Left] = .MustNot
            case:
                assert(c == '.')
                clue[.Left] = .Can
            }
        }

        // right
        if coord.y == W - 1 do clue[.Right] = .MustNot
        else {
            switch c := grid[coord.x][coord.y + 1]; c {
            case 'J', '7', '-':
                clue[.Right] = .Must
            case 'F', 'L', '|', '#':
                clue[.Right] = .MustNot
            case:
                assert(c == '.')
                clue[.Right] = .Can
            }
        }
    }

    resolve_clue :: proc(clue: [Direction]Constraint) -> (byte, bool) {
        if clue[.Above] == .Must && clue[.Below] == .Must do return '|', true
        if clue[.Above] == .Must && clue[.Left] == .Must do return 'J', true
        if clue[.Above] == .Must && clue[.Right] == .Must do return 'L', true
        if clue[.Below] == .Must && clue[.Left] == .Must do return '7', true
        if clue[.Below] == .Must && clue[.Right] == .Must do return 'F', true
        if clue[.Left] == .Must && clue[.Right] == .Must do return '-', true
        if clue[.Above] == .MustNot && clue[.Below] == .MustNot do return '-', true
        if clue[.Above] == .MustNot && clue[.Left] == .MustNot do return 'F', true
        if clue[.Above] == .MustNot && clue[.Right] == .MustNot do return '7', true
        if clue[.Below] == .MustNot && clue[.Left] == .MustNot do return 'L', true
        if clue[.Below] == .MustNot && clue[.Right] == .MustNot do return 'J', true
        if clue[.Left] == .MustNot && clue[.Right] == .MustNot do return '|', true
        return '.', false
    }

    calculation: {
        // 15_000 max stack size is an assumption that is not proven, but very reasonable
        stack: [dynamic; 15_000]Coord
        clues: CLUE_ARRAY

        // put the non-existing padded border stones on stack
        for i in 0 ..< H do append(&stack, {i, -1})
        for i in 0 ..< H do append(&stack, {i, W})
        for j in 0 ..< W do append(&stack, {-1, j})
        for j in 0 ..< W do append(&stack, {H, j})
        // put the already known tiles on stack
        for row, i in grid do for char, j in row do if char != '.' do append(&stack, {i, j})

        for len(stack) > 0 {
            i, j := **pop(&stack)
            // assert(grid[i][j] != '.')
            for n in ([4]Coord{{i - 1, j}, {i + 1, j}, {i, j - 1}, {i, j + 1}}) {
                if n.x < 0 || n.x >= H || n.y < 0 || n.y >= W do continue
                if grid[n.x][n.y] != '.' do continue
                update_clue(n, grid, &clues[n.x][n.y])
                if v, ok := resolve_clue(clues[n.x][n.y]); ok {
                    grid[n.x][n.y] = v
                    append(&stack, n)
                }
            }
        }

        for row, i in grid {
            for c, j in row {
                v := 0
                switch c {
                case '|':
                    v = 2
                case '-':
                    v = 3
                case 'F':
                    v = 5
                case '7':
                    v = 7
                case 'L':
                    v = 11
                case 'J':
                    v = 13
                }
                res_a += (1 + i + j * 1000) * v
            }
        }
    }

    when DEV do for row in grid do fmt.eprintln(string(row))
    when DEV do fmt.eprintln("Calculation 1:  ", time.tick_lap_time(&tick))

    /// Part 2
    // for row in grid do for c in row do if c == '.' do res_b += 1


    when DEV do fmt.eprintln("Calculation 2:  ", time.tick_lap_time(&tick))

    return res_a, res_b
}

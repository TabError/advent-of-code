from collections.abc import Callable
import re


def solve_v1(data: str):
    # only part 1
    lines = data.splitlines()
    lines = [line + " else acc" if "if" in line else line for line in lines]
    lines = ["acc = 2026"] + lines + ["print(acc)"]
    exec("\n".join(lines))


def solve_v2(data: str):
    r = 2026
    for line in data.splitlines():
        # print(line)
        if m := re.fullmatch(r"acc = acc \+ (-?\d+)", line):
            o = int(m.group(1))
            r += o
        elif m := re.fullmatch(r"acc = (-?\d+) - acc", line):
            o = int(m.group(1))
            r = o - r
        elif m := re.fullmatch(r"acc = acc \+ (-?\d+) if acc < (-?\d+)", line):
            o = int(m.group(1))
            c = int(m.group(2))
            if r < c:
                r += o
        elif m := re.fullmatch(r"acc = acc \+ (-?\d+) if acc > (-?\d+)", line):
            o = int(m.group(1))
            c = int(m.group(2))
            if r > c:
                r += o
        elif m := re.fullmatch(r"acc = (-?\d+) - acc if acc < (-?\d+)", line):
            o = int(m.group(1))
            c = int(m.group(2))
            if r < c:
                r = o - r
        elif m := re.fullmatch(r"acc = (-?\d+) - acc if acc > (-?\d+)", line):
            o = int(m.group(1))
            c = int(m.group(2))
            if r > c:
                r = o - r
        else:
            assert False
        # print(r)

    print(r)

    vals = [2026]
    for i, line in enumerate(reversed(data.splitlines())):
        print(i, len(vals), line)
        if m := re.fullmatch(r"acc = acc \+ (-?\d+)", line):
            o = int(m.group(1))
            vals = [v - o for v in vals]
        elif m := re.fullmatch(r"acc = (-?\d+) - acc", line):
            o = int(m.group(1))
            vals = [o - v for v in vals]
        elif m := re.fullmatch(r"acc = acc \+ (-?\d+) if acc < (-?\d+)", line):
            o = int(m.group(1))
            c = int(m.group(2))
            # print("Candidates:", v, v - o)
            vals = [v - o for v in vals if v - o < c] + [v for v in vals if v >= c]
        elif m := re.fullmatch(r"acc = acc \+ (-?\d+) if acc > (-?\d+)", line):
            o = int(m.group(1))
            c = int(m.group(2))
            vals = [v - o for v in vals if v - o > c] + [v for v in vals if v <= c]
        elif m := re.fullmatch(r"acc = (-?\d+) - acc if acc < (-?\d+)", line):
            o = int(m.group(1))
            c = int(m.group(2))
            # print("jo", *[o - v for v in vals])
            vals = [o - v for v in vals if o - v < c] + [v for v in vals if v >= c]
        elif m := re.fullmatch(r"acc = (-?\d+) - acc if acc > (-?\d+)", line):
            o = int(m.group(1))
            c = int(m.group(2))
            vals = [o - v for v in vals if o - v > c] + [v for v in vals if v <= c]
        else:
            assert False
        vals = sorted(set(vals))
        # print(vals)

    print(len(vals))


def main():
    with open(0, "r") as f:
        puzzle = f.read()

    # solve_v1(puzzle)
    solve_v2(puzzle)


if __name__ == "__main__":
    main()

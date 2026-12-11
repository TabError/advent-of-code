def solve(data: str):
    # part 1
    lines = data.splitlines()
    lines = [line + " else acc" if "if" in line else line for line in lines]
    lines = ["acc = 2026"] + lines + ["print(acc)"]
    exec("\n".join(lines))


def main():
    with open(0, "r") as f:
        puzzle = f.read()

    solve(puzzle)


if __name__ == "__main__":
    main()

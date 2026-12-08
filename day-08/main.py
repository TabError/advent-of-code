from bisect import bisect_left

N = 100_000_000_000_000
# N = 100_000


# original part 1
def solve_v1(word: str, start: int, length: int):
    start -= 1
    l = list(word)
    i = 0
    while len(l) < start + length:
        l += reversed(l[i : i + i + 1])
        i += 1

    print("".join(l)[start : start + length])


def solve_v2(word: str, start: int, length: int):
    start -= 1

    def char_at(n: int) -> str:
        if n < len(word):
            return word[n]

        n -= len(word)

        s = 0
        i = 0
        while s + i < n:
            i += 1
            s += i
        return char_at(i + i - (n - s))

    def char_seq(s, l):
        return "".join(char_at(e) for e in range(s, s + l))

    # part 1
    res1 = char_seq(start, length)
    print(res1)

    # part 2
    res2 = char_seq(N + start, length)
    print(res2)

    return res1, res2


def solve_v3(word: str, start: int, length: int):
    start -= 1

    starting_ids = [0]
    i = 0
    while starting_ids[-1] < N + start + length:
        i += 1
        starting_ids.append(starting_ids[-1] + i)
        # if i % 1_000_000 == 0:
        #     print(i)
    print(len(starting_ids))

    def char_at(n: int) -> str:
        if n < len(word):
            return word[n]

        n -= len(word)

        idx = bisect_left(starting_ids, True, key=lambda x: x > n)
        idx -= 1
        assert starting_ids[idx] <= n < starting_ids[idx + 1], "binary search failed"
        rem = n - starting_ids[idx]
        return char_at(idx + idx - rem)

    def char_seq(s, l):
        return "".join(char_at(e) for e in range(s, s + l))

    # part 1
    res1 = char_seq(start, length)
    print(res1)

    # part 2
    res2 = char_seq(N + start, length)
    print(res2)

    return res1, res2


def main():
    pw, start, length = (l.split(": ")[-1] for l in open(0).read().splitlines())
    start = int(start)
    length = int(length)

    # print("========== Solve 1 ==========")

    # solve_v1(pw, start, length)

    # print("========== Solve 2 ==========")

    # # test solve_v2
    # res, _ = solve_v2("abcde", 1, 15)
    # exp = "abcdeacbedccaed"
    # print("->", exp)
    # print("->", res)
    # if res == exp:
    #     print("=== SUCCESS ===")

    # solve_v2(pw, start, length)

    # print("========== Solve 3 ==========")

    # # test solve_v3
    # res, _ = solve_v3("abcde", 1, 15)
    # exp = "abcdeacbedccaed"
    # print("->", exp)
    # print("->", res)
    # if res == exp:
    #     print("=== SUCCESS ===")

    solve_v3(pw, start, length)


if __name__ == "__main__":
    main()

from time import perf_counter

start_time = perf_counter()

with open(0) as f:
    data = f.read().splitlines()

NEUTRAL = "?"

def fewest_instructions(barcode: str) -> int:
    for l in range(1, len(barcode)):
        pattern = [NEUTRAL] * l

        for i in range(len(barcode)):
            if barcode[i] != NEUTRAL:
                if pattern[i % l] == NEUTRAL:
                    pattern[i % l] = barcode[i]
                elif pattern[i % l] != barcode[i]:
                    break
        else:
            return l
    return len(barcode)


# calculation
res_a = 0
res_b = 0

for line in data:
    res_a += fewest_instructions(line)
res_b = fewest_instructions("".join(data))

print(res_a)
print(res_b)

end_time = perf_counter()
print(f"Took: {(end_time - start_time) * 1000:.2f}ms")

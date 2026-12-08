from time import perf_counter

with open(0) as f:
    data = f.read().splitlines()

SUBTRACT = set("?")

def fewest_instructions(barcode: str) -> int:
    for l in range(1, len(barcode)):
        for i in range(l):
            if len(set(barcode[i::l]) - SUBTRACT) > 1:
                break
        else:
            return l
    return len(barcode)


# calculation
res_a = 0
res_b = 0

start_time = perf_counter()
for line in data:
    res_a += fewest_instructions(line)
end_time = perf_counter()
print(f"Took: {(end_time - start_time) * 1000:.2f}ms")

start_time = perf_counter()
res_b = fewest_instructions("".join(data))
end_time = perf_counter()
print(f"Took: {(end_time - start_time) * 1000:.2f}ms")

print(res_a)
print(res_b)

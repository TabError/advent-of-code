def handler(num: int, action: str) -> int:
    if action == "oct":
        return int(oct(num)[2:])
    elif action == "bksp":
        return num // 10
    elif action.startswith("*"):
        return num * int(action[1:])
    elif action.startswith("/"):
        return num // int(action[1:])
    elif "->" in action:
        a, b = action.split("->")
        return int(str(num).replace(a, b))
    elif len(action) == 1 and action.isdigit():
        return 10 * num + int(action)
    else:
        assert False


data = open(0).read().replace("[", "").replace("]", "").split()

print(sum({handler(handler(handler(0,a),b),c) for a in data for b in data for c in data}))

s = {0}
l = [0]
i = 0

while i < len(l):
    for button in data:
        w = handler(l[i], button)
        if w in range(10_000) and w not in s:
            s.add(w)
            l.append(w)
    i += 1
print(sum(l))

set default-list

TODAY := shell("TZ=EST date +%d")
TODAY_UNPADDED := shell("TZ=EST date +%-d")

setup DAY=TODAY:
    mkdir -p day-{{ DAY }}
    aocd > day-{{ DAY }}/aoc.txt
    curl https://aoc.fg.informatik.uni-goettingen.de/day/{{ TODAY_UNPADDED }}/input > day-{{ DAY }}/fg.txt

solve-all DAY=TODAY: (python DAY) (odin DAY)

python DAY=TODAY:
    time python day-{{ DAY }}/main.py < day-{{ DAY }}/aoc.txt

python-versions DAY=TODAY:
    time uv run -p cpython-3.12 day-{{ DAY }}/main.py < day-{{ DAY }}/aoc.txt
    time uv run -p cpython-3.14 day-{{ DAY }}/main.py < day-{{ DAY }}/aoc.txt
    time uv run -p cpython-3.15 day-{{ DAY }}/main.py < day-{{ DAY }}/aoc.txt
    time uv run -p pypy-3.12 day-{{ DAY }}/main.py < day-{{ DAY }}/aoc.txt

# odin-run:
#     time odin run {{ TODAY_DIR }} < {{ TODAY_DIR }}/aoc.txt

odin DAY=TODAY:
    odin build day-{{ DAY }}
    ./day-{{ DAY }}.bin < day-{{ DAY }}/aoc.txt

odin-speed DAY=TODAY:
    odin build -o:speed -define:DEV=false day-{{ DAY }}
    ./day-{{ DAY }}.bin < day-{{ DAY }}/aoc.txt

set default-list

TODAY := shell("TZ=EST date +%d")
TOYEAR := shell("TZ=EST date +%Y")

setup DAY=TODAY:
    mkdir -p {{ TOYEAR }}/{{ DAY }}
    aocd {{ DAY }} > {{ TOYEAR }}/{{ DAY }}/aoc.txt
    curl https://aoc.fg.informatik.uni-goettingen.de/day/$((10#{{ DAY }}))/input > {{ TOYEAR }}/{{ DAY }}/fg.txt
    -test ! -f {{ TOYEAR }}/{{ DAY }}/main.py && cp ./templates/main.py {{ TOYEAR }}/{{ DAY }}
    -test ! -f {{ TOYEAR }}/{{ DAY }}/main.odin && cp ./templates/main.odin {{ TOYEAR }}/{{ DAY }}

solve-all DAY=TODAY: (python DAY) (odin DAY)

python DAY=TODAY YEAR=TOYEAR:
    cd {{ YEAR }}/{{ DAY }} && time python main.py < aoc.txt

python-versions DAY=TODAY YEAR=TOYEAR:
    cd {{ YEAR }}/{{ DAY }} && time uv run -p cpython-3.12 main.py < aoc.txt
    cd {{ YEAR }}/{{ DAY }} && time uv run -p cpython-3.14 main.py < aoc.txt
    cd {{ YEAR }}/{{ DAY }} && time uv run -p cpython-3.15 main.py < aoc.txt
    cd {{ YEAR }}/{{ DAY }} && time uv run -p pypy-3.12 main.py < aoc.txt

odin DAY=TODAY YEAR=TOYEAR:
    cd {{ YEAR }}/{{ DAY }} && odin run . -- < aoc.txt

odin-speed DAY=TODAY YEAR=TOYEAR:
    cd {{ YEAR }}/{{ DAY }} && odin run . -o:speed -- < aoc.txt

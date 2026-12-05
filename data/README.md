# Data dictionary - Study Blocks (`observations.csv`)

One row = one study block: a continuous period of at least 15 minutes on one module.
A break of more than 10 minutes, or a change of module, starts a new block.

The file has a header row and 14 columns, separated by commas.
Codes are written exactly as in my notebook line (e.g. `e3`, `c+`), so the CSV matches what I wrote by hand.

| Column | Type | Format / allowed values | Meaning |
|---|---|---|---|
| date | text | `DD/MM` (year 2026), e.g. `21/10` | day of the block |
| start | text | `HH:MM`, 24-hour, e.g. `09:14` | start time |
| minutes | integer | e.g. `45` | duration of the block in minutes |
| module | code | `math`, `db`, `java`, `sa` | module studied: `math` = Maths, `db` = Databases, `java` = Programming in Java, `sa` = Systems Architecture |
| type | code | `study`, `exercises`, `hw` | kind of task: studying notes/slides, doing exercises, homework |
| place | code | `home`, `library` | where I studied |
| energy | code | `e1` to `e5` | energy before the block, 1 = exhausted, 5 = full |
| focus | code | `f1` to `f5` | focus, judged at the end, 1 = none, 5 = deep |
| sleep | code | `s` + hours, e.g. `s7` | hours slept the night before |
| caffeine | code | `c+` / `c-` | caffeine in the 2 hours before: yes / no |
| moved | code | `m+` / `m-` | walk or exercise in the 2 hours before: yes / no |
| distractions | code | `d` + count, e.g. `d2` | times I drifted off-task |
| main_distraction | code | `N/A`, `phone`, `people` | what distracted me most (`N/A` = no distractions) |
| reward | code | `rew+` / `rew-` | gave myself a reward afterwards: yes / no |

**Values used so far** (100 blocks, 21 Oct to 1 Dec): energy e2 to e5, focus f2 to f4, sleep s6 to s8, distractions d0 to d3.

**Anonymity:** only categories and numbers. No names, no exact places, nothing that identifies me or anyone else.

# Dear Data 100 - Study Blocks

* A project for IN1007.

>**Main question: what makes a study session go well?**

## The story 

I am studying Computer Science, and outside of study my time goes to watching football and keeping up with the scores, a few video games, books, TV shows and movies. Some study sessions go really well and others are a write-off, and I can't really tell why. Is it sleep? Coffee? The time of day? Whether I've moved? The football results on my phone, or the episode I want to get back to?

So, I am recording every study block I do this term and drawing it in Processing, to see what my own data says about how I study best.

## Data 

One observation is one study block: a stretch of at least fifteen minutes on one subject. A break longer than ten minutes or switching to another module starts a new one.

For each block I record 14 things, one per column of `data/observations.csv`:

| Theme               | Columns                     | What I record                                                |
| ------------------- | --------------------------- | ------------------------------------------------------------ |
| When                | date, start, minutes        | day, start time and length of the block                      |
| What                | module, type                | module (math / db / java / sa) and task (study / exercises / hw) |
| Where               | place                       | home / library                                               |
| How it went         | energy, focus               | energy before and focus during, each on a 1 to 5 scale       |
| Health              | sleep, caffeine, moved      | hours slept the night before; caffeine and movement in the 2 hours before |
| What pulled me away | distractions, main_distraction | number of distractions, and the main one (phone / people / N/A) |
| After               | reward                      | whether I gave myself a reward afterwards (yes / no)         |

The full list of allowed values is in `data/README.md`.

**How I collect:** at the end of each study block I write one short coded line in my computer, which takes about 30 seconds. For example, my first block:

```
21/10 09:14 30 math exercises home e2 f3 s7 c- m- d1 phone rew-
```

| Code      | Column           | Meaning                        |
| --------- | ---------------- | ------------------------------ |
| 21/10     | date             | 21 October                     |
| 09:14     | start            | started at 09:14               |
| 30        | minutes          | lasted 30 minutes              |
| math      | module           | Maths                          |
| exercises | type             | doing exercises                |
| home      | place            | at home                        |
| e2        | energy           | energy before: 2/5             |
| f3        | focus            | focus: 3/5                     |
| s7        | sleep            | slept 7 hours last night       |
| c-        | caffeine         | no caffeine beforehand         |
| m-        | moved            | did not move/walk beforehand   |
| d1        | distractions     | distracted once                |
| phone     | main_distraction | the distraction was my phone   |
| rew-      | reward           | no reward afterwards           |

Each evening I copy that day's lines into the CSV, one row per block, and commit.

**Anonymity**: only categories and numbers. No names, no exact places, nothing that points to me or anyone else.

## How to use the sketch

Open `My_Dear_Data.pde` in Processing and press Run. The key on screen explains every mark.

| Key | What it shows |
| --- | ------------- |
| 0   | Calendar: each study block at its day (left to right) and start time (top to bottom) |
| 1   | Morning or afternoon: do I focus better in the morning? |
| 2   | Coffee or none: do I focus better with coffee? |
| 3   | Moved or not: do I focus better after moving? |
| 4   | Distractions 0, 1, 2 or more: do distractions lower my focus? |
| k   | Show or hide the key |
| s   | Save a screenshot to `scamper/screenshot.png` |

In views 1 to 4 the same blocks are regrouped: columns are the groups, rows are focus (f5 at the top), and each column shows how many blocks it has and their average focus.

## What each mark means

| Mark | Column |
| ---- | ------ |
| position (calendar view) | date (left to right) and start time (top to bottom) |
| size | minutes |
| colour, red to green | focus 1 to 5 |
| letter inside | module (m, j, d, s) |
| brown ring | caffeine before |
| dot on top | moved before |
| ticks below | number of distractions |
| square tick | the main distraction was my phone |
| star | reward afterwards |

That is 10 of my 14 columns. I left out type, place, energy and sleep on purpose, so each block stays readable.

## How it developed (SCAMPER)

Each round is logged in `scamper.txt`, with before and after images in `scamper/`:

0. Plain: circles on a time chart
1. Modify: only my study hours, smaller circles, no overlaps
2. Combine: ring, dot and ticks for caffeine, moving and distractions
3. Rearrange: keys 1 to 4 regroup the blocks to answer one question each
4. Substitute + Combine: paper background, module letter, phone ticks, reward star
5. Eliminate + Modify: notes in the empty focus rows, a small hand-placed wobble

## What I found

- I focus better in the morning (3.5 against 2.9) and after coffee (3.5 against 2.9).
- Moving beforehand makes no difference (3.0 against 3.1).
- One distraction lowers focus (2.8 against 3.2 with none). Only 7 blocks had 2 or more, too few to say.

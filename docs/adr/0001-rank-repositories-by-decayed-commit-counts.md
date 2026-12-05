# 1. Rank repositories by decayed commit counts

Date: 2026-12-05

## Status

Accepted

## Context

The README's repository index lists the public repositories to which I've
contributed commits and groups them into categories. Within each category,
repositories are ordered by a weighting that combines my level of contribution
and the recency of that contribution.

Two different weighting algorithms had previously been used:
- order by commit count in the latest year, then break ties by the previous
  year, then the year before that, and so on

  Problem: a single commit in the current year outranking any number of commits
  in earlier years
- order by total commit count across all years

  Problem: very old and outdated projects with lots of commits - like bootcamp
  work - would outrank more recent and higher quality work on a smaller scale

## Decision

Weight each commit by its age, multiplying its weight by 0.5 for every year of
age, so a commit from a year ago counts half as much as one from this month.
Measure age in months, so weights fall gradually rather than in yearly steps.

    contribution in month = commits in month × 0.5 ^ (months ago / 12)

A repository's score is the sum of its monthly contributions.

As before, repositories with equal contribution scores are ordered by owner then
by name.

To measure age in months, the commit data records counts per month rather than
per year. The data is already fetched from GitHub one month at a time, so this
needs no extra API calls.

A useful way to compare weightings is to ask how many commits from some years
ago are worth one commit today. For the chosen weighting and two alternatives:

| years ago | × 0.5 each year (halving) | × 0.4 each year | √commits × 0.5 each year |
| --------: | ------------------------: | --------------: | -----------------------: |
|         1 |                         2 |             2.5 |                        4 |
|         2 |                         4 |             6.2 |                       16 |
|         3 |                         8 |            15.6 |                       64 |
|         4 |                        16 |            39.1 |                      256 |
|         5 |                        32 |            97.7 |                    1,024 |

## Alternatives considered

- Latest year first, the previous ordering. Rejected for letting a single
  recent commit outrank years of earlier work.
- Total commit count. Rejected for favouring old, outdated projects.
- A faster decay, such as multiplying the weight by 0.4 each year. This ranked
  some repositories better, putting a 2024 project with 32 commits above 2021
  bootcamp projects with hundreds. But it also ranked a repository with one
  2025 commit above one with dozens of commits spread over several years.
  Halving seemed the least wrong overall, and its whole number exchange rates at
  whole year ages make it easier to reason about.
- Square-rooting each period's commit count before decaying it, to stop one
  very busy period dominating. This compresses volume so heavily that it acts
  like a much steeper decay, as the table shows, letting a single recent
  commit count for more. It's also harder to reason about.
- Decaying by calendar year rather than by month. Rejected because every
  repository's commits from the previous year would suddenly halve each
  January - it can't tell apart work at the start and end of a year.

## Consequences

- One or two recent commits can no longer lift a long-inactive repository far
  up its category.
- Large past projects still rank reasonably high. Some old projects with many
  commits outrank smaller recent ones. For example, the bootcamp projects rank
  above a 2024 project with 32 commits. This is an accepted trade-off of halving
  rather than decaying faster.
- Recency weighting can't always separate projects of a similar scale done
  within a few months of each other. For example, three game jam projects from
  autumn 2023 are ordered by commit count rather than jam chronology.
- The yearly multiplier sets the balance. A lower multiplier moves towards
  ranking by the latest commits alone, and a higher one towards ranking by
  total commits, with 1 (no decay) being the same as ranking by total commits.

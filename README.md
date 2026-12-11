# SQL for Data Science

**16 practical interview challenges** — Fraud detection, AML, risk analytics and model evaluation.

Prepared for publication by Ben Faraji. All examples use synthetic data and PostgreSQL syntax.

[Download the PDF handbook](docs/Applied_SQL_for_Data_Scientists_Third_Edition.pdf)

Third edition: expanded business context and explicit requirements, vertically formatted SQL, syntax-highlighted PDF and solution walkthroughs for all 16 challenges.

## Getting started

Install PostgreSQL and use a disposable database. From the repository root, run each exercise in a fresh psql session, for example:

```bash
psql -X -v ON_ERROR_STOP=1 -d your_database -f datasets/day_01.sql -f solutions/day_01.sql
```

Temporary tables disappear when the session ends. Do not run these examples against production systems.

## Challenges

| Day | Challenge | Solution | Dataset |
|---|---|---|---|
| 01 | [Above-average transactions](challenges/day_01.md) | [SQL](solutions/day_01.sql) | [Setup](datasets/day_01.sql) |
| 02 | [Top two transactions per account](challenges/day_02.md) | [SQL](solutions/day_02.sql) | [Setup](datasets/day_02.sql) |
| 03 | [Rapid consecutive transactions](challenges/day_03.md) | [SQL](solutions/day_03.sql) | [Setup](datasets/day_03.sql) |
| 04 | [Customer fraud profiling](challenges/day_04.md) | [SQL](solutions/day_04.sql) | [Setup](datasets/day_04.sql) |
| 05 | [Monthly transaction growth](challenges/day_05.md) | [SQL](solutions/day_05.sql) | [Setup](datasets/day_05.sql) |
| 06 | [Rolling historical averages](challenges/day_06.md) | [SQL](solutions/day_06.sql) | [Setup](datasets/day_06.sql) |
| 07 | [Consecutive fraud streaks](challenges/day_07.md) | [SQL](solutions/day_07.sql) | [Setup](datasets/day_07.sql) |
| 08 | [Shared devices](challenges/day_08.md) | [SQL](solutions/day_08.sql) | [Setup](datasets/day_08.sql) |
| 09 | [Capacity-constrained model evaluation](challenges/day_09.md) | [SQL](solutions/day_09.sql) | [Setup](datasets/day_09.sql) |
| 10 | [Rapid deposit-to-withdrawal movement](challenges/day_10.md) | [SQL](solutions/day_10.sql) | [Setup](datasets/day_10.sql) |
| 11 | [Transaction velocity](challenges/day_11.md) | [SQL](solutions/day_11.sql) | [Setup](datasets/day_11.sql) |
| 12 | [Point-in-time risk scores](challenges/day_12.md) | [SQL](solutions/day_12.sql) | [Setup](datasets/day_12.sql) |
| 13 | [Daily statistical anomaly detection](challenges/day_13.md) | [SQL](solutions/day_13.sql) | [Setup](datasets/day_13.sql) |
| 14 | [Fraud concentration and Pareto analysis](challenges/day_14.md) | [SQL](solutions/day_14.sql) | [Setup](datasets/day_14.sql) |
| 15 | [Transaction sessionization](challenges/day_15.md) | [SQL](solutions/day_15.sql) | [Setup](datasets/day_15.sql) |
| 16 | [Model evaluation with delayed labels](challenges/day_16.md) | [SQL](solutions/day_16.sql) | [Setup](datasets/day_16.sql) |

## Notes

Examples are logically reviewed, not executed against PostgreSQL. Some early datasets are condensed reconstructions of the original exercises. All data is synthetic. Thresholds are illustrative, not production policy.

## SQL reference

- `ROWS`: physical row offsets; `RANGE`: ordered value offsets; `GROUPS`: peer-group offsets.
- Use `PARTITION BY` for independent groups and deterministic `ORDER BY` for ties.
- `GROUP BY` collapses rows; windows preserve them.
- Filter window results in an outer query. Use `HAVING` for grouped aggregates.
- Use `NULLIF` for zero denominators and round only at display time.
- Validate performance with `EXPLAIN (ANALYZE, BUFFERS)` on representative data.

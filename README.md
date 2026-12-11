# Transfer portal SQL (SQL Server)

A small, self-contained T-SQL project from my transfer portal analysis: a schema, a synthetic seed and eight analysis queries. It is deliberately elementary; the point is the questions, not the syntax.

**Everything here is invented.** Teams, conferences, players and numbers are synthetic. The real analysis used paywalled data and is available on request.

## Files

| File | What it does |
|---|---|
| `01_schema.sql` | Creates the database, a `team_lookup` table and the matched-transfer table (one row per transfer, with production before and after the move) |
| `02_seed_synthetic.sql` | Loads 12 invented teams in 4 invented conferences and 400 invented transfers |
| `03_analysis_queries.sql` | The eight queries below |

Run them in order in SQL Server Management Studio or `sqlcmd`.

## Questions the queries answer

1. **Age factor.** Do seniors keep their points per game better than sophomores after moving?
2. **Stats inflators.** Which schools see their players lose the most production after transferring?
3. **Conference loyalty.** Which conferences keep talent in house?
4. **Biggest impact transfers.** Top forwards and defencemen by points per game at the new school.
5. **Net transfer balance.** Players gained minus players lost, by conference and position.
6. **Conference pipeline.** The busiest routes between conferences.
7. **Upward mobility.** Producers who moved up from the lower conferences.
8. **Winners and losers.** Feeder programs versus destination programs.

## Notes

- Retention rate divides new points per game by old points per game, with `NULLIF` guarding zero denominators and a minimum of 10 games on both sides so small samples do not dominate.
- Per-game division multiplies by `1.0` first; integer division in T-SQL silently returns 0.
- The query logic was checked against the seed with an equivalent SQLite run (`TOP` becomes `LIMIT`, `ISNULL` becomes `COALESCE`); every query returns rows.

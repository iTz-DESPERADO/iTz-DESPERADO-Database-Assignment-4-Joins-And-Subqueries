# Task 20 — Developer A vs. Developer B

## 1. Same result?

A returned **419,597 rows** B returned **419,597 rows** I compared `(Id, StudentNumber)` with `EXCEPT` in both directions Each difference returned **0 rows** Both queries use the same `ORDER BY StudentNumber, Id`

## 2. Actual execution plans

![Developer A plan](screenshots/01-dev-a-actual-plan.png)
![Developer B plan](screenshots/02-dev-b-actual-plan.png)

## 3. Operators

| Logical operator | Physical operator | What it does in both plans |
|---|---|---|
| Index Scan | Index Scan | Reads 2,038,870 enrollment rows through `IX_Enrollments_StudentStatus`. That index provides `StudentId` order for grouping |
| Aggregate | Stream Aggregate | Groups the ordered enrollments by `StudentId`, leaving 419,597 distinct IDs |
| Clustered Index Scan | Clustered Index Scan | Reads `PK_StudentProfiles` in `Id` order and supplies the student numbers. Almost the entire student table is returned |
| Inner Join | Merge Join | Matches the two ordered inputs on `StudentId = Id` without sorting either input for the join |
| Sort | Sort | Orders the result by student number. A's sort uses `StudentNumber, Id`. B's uses `StudentNumber`, which is unique. Both sorts spilled to `tempdb`

## 4. Duplicate enrollments

- **Developer A** removes duplicates at the `Stream Aggregate` on `Enrollments.StudentId` before the `Merge Join`
- **Developer B** removes duplicates at the `Stream Aggregate` on `Enrollments.StudentId` before the `Merge Join`

**SAME**

## 5. Seek / Scan / Sort / Aggregate

| Operation | Developer A | Developer B |
|---|---|---|
| Index Seek | Absent | Absent |
| Index Scan | `Enrollments` | `Enrollments` |
| Clustered Index Scan | `StudentProfiles` | `StudentProfiles` |
| Sort |  `StudentNumber, Id` | `StudentNumber` |
| Stream Aggregate | `Enrollments` grouped by `StudentId` | `Enrollments` grouped by `StudentId` |

## 6. STATISTICS IO and TIME

![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)
![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)


## 7. Five runs after warm-up

| Run | Order | A elapsed (ms) | B elapsed (ms) |
|---|---|---:|---:|
| 1 | A → B | 359 | 334 |
| 2 | B → A | 333 | 327 |
| 3 | A → B | 328 | 341 |
| 4 | B → A | 330 | 330 |
| 5 | A → B | 328 | 329 |
| Avg | | **335.6** | **332.2** |


## 8. Comparison

| Metric | Developer A | Developer B |
|---|---:|---:|
| Returned rows | 419,597 | 419,597 |
| Logical reads | 24,862 | 24,862 |
| Physical reads | 0 | 0 |
| Average CPU time (ms) | 324.8 | 328.2 |
| Average elapsed time (ms) | 335.6 | 332.2 |
| Main logical operators | Scans, Aggregate, Inner Join, Sort | Scans, Aggregate, Inner Join, Sort |
| Main physical operators | Index Scan, Clustered Index Scan, Stream Aggregate, Merge Join, Sort | Index Scan, Clustered Index Scan, Stream Aggregate, Merge Join, Sort |
| Estimated subtree cost | 32.2584 | 32.2584 |
| Final conclusion | Slightly lower average CPU | Slightly lower average elapsed time |

## 9. Conclusion

1. **Which was faster?** B averaged **3.4 ms less elapsed time**
2. **Why?** Both used the same operators and reads The lead varied across runs and the cause of the small difference is unclear
3. **Could it flip?** Yes Data growth or index changes can favor either query B can benefit if its plan finds the first match with an index seek

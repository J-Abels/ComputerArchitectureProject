# Six-slide presentation outline (5 minutes)

## 1. Project goal — 0:40
- Sum every unsigned value in each matrix column using RISC-V assembly.
- Compare software addition with the hardware \texttt{add} instruction.
- Speaker point: the project studies both arithmetic cost and memory-access order.

## 2. Two traversal algorithms — 0:50
- Part 1: process one column at a time; walk down rows with a stride; keep the total in a register.
- Part 2: process rows sequentially; update each column total for every element.
- Speaker point: Part 1 favors fewer output stores; Part 2 follows row-major input order.

## 3. Test setup and correctness — 0:50
- QtRVSim; four program variants; square matrices from 8x8 through 256x256.
- Baseline caches: 64 sets, 4 words per block; LRU and write-back.
- All 96 runs produced the expected column totals.

## 4. Processor-cycle results — 1:00
- Show the baseline-cache cycle graph (log scale).
- Hardware addition reduced cycles for both traversals at every size.
- At 256x256: 6.75x faster in Part 1 and 2.99x in Part 2.

## 5. Data-cache results — 1:00
- Show misses and reported cache stalls for 256x256.
- More sets cut Part 2 misses from 131,655 to 45,317 and stalls from 7.63M to 2.41M.
- Larger blocks alone reduced misses but increased reported stalls.

## 6. Recommendation — 0:40
- Use hardware addition when the goal is lower processor cycles.
- For the row-first traversal, the tested increase in cache sets gave the lowest stall estimate.
- Closing: the best choice depends on whether the priority is instruction cycles or data-cache behavior.

**Total: 5:00**

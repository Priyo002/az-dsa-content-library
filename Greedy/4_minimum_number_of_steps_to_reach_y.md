<VIDEO_WIDGET>

<VIDEO_ID></VIDEO_ID>

</VIDEO_WIDGET>

<READING_WIDGET>

# Minimum Number of Steps to Reach Position y

> *When two operations can move us toward a target, choosing the largest jump may seem natural. But a large jump can leave an expensive remainder. In this session, we will work backward from the target, use parity and binary representation to understand its predecessors, and prove when a greedy choice is safe.*

## 1. Three Versions of the Problem

The lecture explores three related problems. In every version, **one application of either allowed operation costs one step**, and we must reach the target exactly.

We use `v` for the current position so that `x` and `y` can remain the fixed starting position and target.

| Version | Starting position | Allowed forward operations | Required result |
| --- | --- | --- | --- |
| 1 | `0` | `v = v + 1` or `v = 2 * v` | Minimum steps to reach `y` |
| 2 | `0` | `v = 4 * v` or `v = 2 * v + 1` | Minimum steps to reach `y`, or `-1` if impossible |
| 3 | `x` | `v = v - 1` or `v = 2 * v` | Minimum steps to reach `y`, or `-1` if impossible |

Use nonnegative integer positions and $0\le y\le10^{18}$. For Version 3, we also use $0\le x\le10^{18}$ as an explicit working bound. Decrementing below zero is not allowed.

The source supplies the three operation sets and the upper bound on `y`; the nonnegative domain, bound on `x`, and impossible-case output make the statements precise. Each implementation below is a separate program for one version.

---

## 2. Version 1: Reach y Using Increment and Double

Start at `0`. In one step, choose either:

$$
v\leftarrow v+1
\qquad\text{or}\qquad
v\leftarrow 2v.
$$

Find the minimum number of steps needed to reach `y`.

### The Lecture Example: y = 12

A tempting rule is: double whenever doing so does not exceed the target; otherwise increment.

After the necessary first increment, this gives:

```text
0 -> 1 -> 2 -> 4 -> 8 -> 9 -> 10 -> 11 -> 12
```

This takes **8 steps**.

But we can do better:

```text
0 -> 1 -> 2 -> 3 -> 6 -> 12
```

This takes only **5 steps**. Incrementing at `2` prepares the value `3`, which can then be doubled twice.

The initial move `0 -> 1` must be counted. Doubling zero does not make progress.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/c7366599-5c39-4ce2-ac7e-d7ccddf0cd4a.png" alt="Two forward paths to 12: doubling whenever possible takes 8 steps, while incrementing at 2 before doubling twice takes 5 steps." style="max-width: 100%; height: auto;" identifier="az-img-upload">

### Why Not Search All Positions?

We can view positions as graph vertices and operations as directed edges of unit cost. Breadth-first search finds a shortest path, but exploring up to `y` positions is infeasible when $y$ can be $10^{18}$.

A dynamic program indexed by position has the same scale problem. We need a way to discard choices without exploring every state.

## 3. Reverse the Operations

Every forward path from `0` to `y` becomes a backward path from `y` to `0` with the same number of steps.

| Forward operation | Reverse operation | When the reverse operation is legal |
| --- | --- | --- |
| `v -> v + 1` | `v -> v - 1` | `v > 0` |
| `v -> 2 * v` | `v -> v / 2` | `v` is even |

Now inspect the current backward value.

### If It Is Odd

It cannot have been produced by doubling an integer. The previous position must be `v - 1`.

Therefore, subtracting one is **forced**.

### If It Is Positive and Even

Both subtraction and halving are legal. Our proposed greedy choice is to halve.

The algorithm becomes:

```text
while y > 0:
    if y is odd:
        y = y - 1
    else:
        y = y / 2
    count one step
```

Parity removes one choice at odd values. We still need to justify the choice at even values.

## 4. Why Halving an Even Value Is Optimal

Consider a positive even backward value `v`.

Suppose a solution performs some decrements before its first halving. That number of decrements must be even, say `2a`, because halving requires an even value.

Compare these two ways to reach the same position:

```text
Delay halving:
v -> v - 2a -> (v - 2a) / 2 = v / 2 - a
     2a decrements       1 halving

Halve immediately:
v -> v / 2 -> v / 2 - a
   1 halving    a decrements
```

The first uses `2a + 1` steps; the second uses `a + 1`. Halving immediately never costs more, and the rest of the path can remain unchanged.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/031243a9-544b-4261-b46d-b04a2d7515e5.png" alt="Exchange argument from 12 to 4: four decrements followed by halving take 5 steps; halving first followed by two decrements takes 3 steps to the same endpoint." style="max-width: 100%; height: auto;" identifier="az-img-upload">

What if the solution never halves? It uses `v` decrements to reach zero. Halving once and then decrementing to zero takes:

$$
1+\frac v2\le v\qquad\text{for even }v\ge2.
$$

Thus there is always an optimal solution that halves a positive even value immediately.

Combining this exchange argument with the forced odd move proves the algorithm: each step preserves an optimal completion, and every step strictly decreases the current positive value.

At `v = 2`, subtracting and halving both lead to `1`. The greedy choice need not be uniquely optimal.

> **Interview Insight:** “Division decreases the value faster” is intuition. The proof compares two paths to the **same intermediate state**, showing that halving earlier cannot increase the number of operations.

## 5. Dry Run and the Binary Interpretation

For `y = 12`:

| Current value | Reason | Reverse move | Steps so far |
| --- | --- | --- | --- |
| 12 | Even | `12 -> 6` | 1 |
| 6 | Even | `6 -> 3` | 2 |
| 3 | Odd | `3 -> 2` | 3 |
| 2 | Even | `2 -> 1` | 4 |
| 1 | Odd | `1 -> 0` | 5 |

Reverse this sequence to recover the optimal forward path:

```text
0 -> 1 -> 2 -> 3 -> 6 -> 12
```

### Constructing the Target Bit by Bit

For a positive target, read its binary digits from left to right:

1. Create the leading `1` using `0 -> 1`.
2. For each remaining bit, double the current value to append a `0`.
3. If that bit must be `1`, increment once.

For $12=(1100)_2$:

```text
0 -> 1 -> 10 -> 11 -> 110 -> 1100   (binary)
```

If `L` is the number of binary digits and `popcount(y)` is the number of set bits, this construction uses:

- `L - 1` doublings.
- `popcount(y)` increments, including the first `0 -> 1`.

It is exactly the reverse greedy path, so for `y > 0`:

$$
\boxed{\text{minimum steps}=(L-1)+\operatorname{popcount}(y).}
$$

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/67bf894a-755a-463a-b0d2-8c57242359f8.png" alt="Aligned decimal and binary paths to 12: 0, 1, 2, 3, 6, 12 correspond to 0, 1, 10, 11, 110, 1100 in binary, using three doublings and two increments." style="max-width: 100%; height: auto;" identifier="az-img-upload">

Equivalently, $L-1=\lfloor\log_2 y\rfloor$. Handle `y = 0` separately: its answer is `0`.

Examples:

| Target | Binary | Minimum steps |
| --- | --- | --- |
| 1 | `1` | $0+1=1$ |
| 8 | `1000` | $3+1=4$ |
| 12 | `1100` | $3+2=5$ |
| 15 | `1111` | $3+4=7$ |

## 6. C++ Implementation: Version 1

**Input:** one integer `y`.

**Output:** the minimum number of steps from `0` to `y`.

```cpp
#include <iostream>
using namespace std;

long long minimumSteps(long long y) {
    long long steps = 0;
    while (y > 0) {
        if (y % 2 == 1) {
            --y;
        } else {
            y /= 2;
        }
        ++steps;
    }
    return steps;
}

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    long long y;
    cin >> y;
    cout << minimumSteps(y) << '\n';
}
```

Example input:

```text
12
```

Output:

```text
5
```

**Complexity:** $O(1+\log(y+1))$ time and $O(1)$ auxiliary space. Above `1`, at most two backward operations reduce the value by at least half.

For $y\le10^{18}$, the target has at most 60 bits, so the loop performs at most 119 operations. This is an upper bound, not a claim that every target needs that many.

---

## 7. Version 2: Reach y Using 4v and 2v + 1

Start at `0`. In one step, choose either:

$$
v\leftarrow4v
\qquad\text{or}\qquad
v\leftarrow2v+1.
$$

Find the minimum number of steps to reach `y`. Return `-1` if no valid sequence exists.

Here, **not every nonnegative target is reachable**. For example, the first positive position is `1`, and the next operation produces either `3` or `4`. We cannot reach `2`.

### What Do the Operations Do in Binary?

- Multiplying by `4` shifts left by **two** bits, appending `00`.
- Multiplying by `2` and adding `1` shifts left by one bit and appends `1`.

The board illustrates this with the bit string `10101`:

```text
4v:       10101 -> 1010100
2v + 1:   10101 -> 101011
```

These illustrate how the operations transform a value. They do not establish that `10101` itself is reachable from zero under this version's rules; it is not.

Every positive reachable binary representation can be built using blocks `1` and `00`, starting with `1`. Equivalently, **every run of zeros must have even length**, including a trailing run.

For example:

| Target | Binary | Reachable? | Explanation |
| --- | --- | --- | --- |
| 3 | `11` | Yes | Append `1`, then `1` |
| 4 | `100` | Yes | Append `1`, then `00` |
| 9 | `1001` | Yes | Append `1`, `00`, then `1` |
| 12 | `1100` | Yes | Append `1`, `1`, then `00` |
| 5 | `101` | No | Contains a single zero between ones |
| 8 | `1000` | No | Contains a run of three zeros |

## 8. The Last Operation Is Determined by the Target

Work backward from the current positive value `v`.

### Case 1: v Is Odd

The last operation must have been `2u + 1`, since `4u` is even. Its unique predecessor is:

$$
u=\frac{v-1}{2}.
$$

### Case 2: v Is Divisible by 4

The last operation must have been `4u`, since `2u + 1` is odd. Its unique predecessor is:

$$
u=\frac v4.
$$

### Case 3: v Is Even but Not Divisible by 4

Neither operation can produce it. The target is unreachable.

This condition can appear after several valid backward moves, so checking only the original target is insufficient.

For example:

```text
5 -> 2 -> impossible
```

Although `5` is odd, its required predecessor `2` is unreachable.

### Correctness

Every positive value has at most one legal predecessor. If that predecessor exists, every valid construction must use it. Repeatedly taking these forced predecessors either reaches zero or reveals a value with no predecessor.

- If we reach zero, reversing the chain gives a valid construction.
- If we find no predecessor, no construction exists.
- Every successful construction must contain the same chain, apart from useless `0 -> 0` multiplications at the start. Omitting those loops gives the minimum number of steps.

Unlike Version 1, this version does not require choosing between two legal predecessors. The useful reverse path is forced.

### Dry Run: y = 12

```text
Backward: 12 -> 3 -> 1 -> 0
Forward:   0 -> 1 -> 3 -> 12
```

The answer is **3**. Notice that `1 -> 3` is one `2v + 1` operation here. In Version 1, doubling and incrementing would cost two separate steps.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/0c212bdf-5c9f-46e2-b97e-fb9cdd21468b.png" alt="Version 2 forced predecessors: 12 goes backward through 3 and 1 to 0 in three steps; 5 requires predecessor 2, which is even but not divisible by 4 and therefore unreachable." style="max-width: 100%; height: auto;" identifier="az-img-upload">

For a reachable positive target with `L` bits and `p` set bits, the answer is:

$$
p+\frac{L-p}{2}.
$$

Each `1` costs one operation; each `00` block costs one operation. This formula applies **only after reachability is established**. An even total number of zero bits alone is insufficient: `10101` has two zeros, but they occur in separate odd-length runs.

## 9. C++ Implementation: Version 2

**Input:** one integer `y`.

**Output:** the minimum number of steps, or `-1` if the target is unreachable.

```cpp
#include <iostream>
using namespace std;

long long minimumSteps(long long y) {
    long long steps = 0;
    while (y > 0) {
        if (y % 2 == 1) {
            y = (y - 1) / 2;
        } else if (y % 4 == 0) {
            y /= 4;
        } else {
            return -1;
        }
        ++steps;
    }
    return steps;
}

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    long long y;
    cin >> y;
    cout << minimumSteps(y) << '\n';
}
```

Example input:

```text
12
```

Output:

```text
3
```

For input `5`, the output is `-1`; for input `0`, it is `0`.

**Complexity:** $O(1+\log(y+1))$ time and $O(1)$ auxiliary space. Every successful reverse move removes at least one binary digit.

> **CP Insight:** Operations that multiply by powers of two often become simple suffix operations in binary. Identify which suffix each operation creates, then check whether those suffixes determine a predecessor or expose an impossible state.

---

## 10. Version 3: Reach y from x Using Decrement and Double

Start at `x`. In one step, choose either:

$$
v\leftarrow v-1\quad\text{when }v>0
\qquad\text{or}\qquad
v\leftarrow2v.
$$

Find the minimum number of steps to reach `y`.

This changes both the starting position and the direction of the unit move. We must derive the backward rule again.

| Forward operation | Reverse operation |
| --- | --- |
| `v -> v - 1` | `v -> v + 1` |
| `v -> 2 * v` | `v -> v / 2`, only when even |

We now work from `y` toward **`x`**, not necessarily toward zero.

### Boundary Case: x = 0

From zero, doubling stays at zero and decrementing is not allowed. Therefore:

- If `y = 0`, return `0`.
- If `y > 0`, return `-1`.

For the remaining discussion, assume `x > 0`.

## 11. Separate the Cases Before Applying Greedy

### Case 1: y <= x

In the forward direction, simply decrement `x - y` times.

Doubling cannot improve this. If a path uses `D` doublings and `S` decrements, and the value before doubling `i` is `a_i`, then:

$$
y=x+\sum_{i=1}^{D}a_i-S.
$$

Hence:

$$
S=x-y+\sum_i a_i\ge x-y.
$$

The total number of operations, `S + D`, is at least `x - y`. Direct decrements attain that bound.

Equivalently, in the reverse direction, once the current target is at or below `x`, finish with exactly `x - y` increments. Do not keep halving.

### Case 2: y > x and y Is Odd

An odd value cannot be the result of doubling, so the reverse move is forced:

$$
y\leftarrow y+1.
$$

Unlike Version 1, we **add** one when the reverse value is odd. The inverse of a forward decrement is an increment.

### Case 3: y > x and y Is Even

Choose:

$$
y\leftarrow\frac y2.
$$

Halving may move below `x`. That is allowed: we then finish with reverse increments, which correspond to forward decrements at the start of the recovered path.

### Why Is Halving Safe Here?

Let `v > x` be an even reverse value. A path using only increments cannot reach the smaller value `x`, so any successful path must eventually halve.

Before its first halving, it must perform an even number of increments, say `2a`.

Compare:

```text
Delay halving:
v -> v + 2a -> (v + 2a) / 2 = v / 2 + a
     2a increments       1 halving

Halve immediately:
v -> v / 2 -> v / 2 + a
   1 halving    a increments
```

The second path reaches the same state in `a + 1` steps instead of `2a + 1`. All positions remain nonnegative. If it encounters `x` earlier, stopping there only improves the result.

Thus an optimal path can halve immediately. Together with the forced odd move and the optimal finish when `y <= x`, this proves the entire algorithm.

## 12. Dry Runs: Overshooting and Stopping

### Example A: x = 5, y = 8

Work backward:

```text
8 -> 4 -> 5
```

We halve once, cross below `x`, and finish with one increment. Reversing gives:

```text
5 -> 4 -> 8
```

The answer is **2**.

Doubling immediately in the forward direction would give `5 -> 10 -> 9 -> 8`, taking three steps. Moving away from the target first can be useful.

### Example B: x = 3, y = 10

| Current reverse value | Action | Steps so far |
| --- | --- | --- |
| 10 | Even and above `3`: halve to `5` | 1 |
| 5 | Odd and above `3`: increment to `6` | 2 |
| 6 | Even and above `3`: halve to `3` | 3 |

The forward path is:

```text
3 -> 6 -> 5 -> 10
```

The answer is **3**.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/781fde3f-3a66-4d6e-b04b-4c5a8cc5f8b1.png" alt="Version 3 reverse paths: from 8, halve to 4 and increment to the start 5; from 10, halve to 5, increment the odd value to 6, then halve to the start 3. Stop halving when the current value is at or below x." style="max-width: 100%; height: auto;" identifier="az-img-upload">

### Example C: x = 10, y = 3

The target is already below the start. The answer is:

$$
10-3=7.
$$

The program adds this difference directly instead of simulating seven moves. This matters when the difference is close to $10^{18}$.

## 13. C++ Implementation: Version 3

**Input:** two integers `x y`.

**Output:** the minimum number of steps, or `-1` if the target is unreachable.

```cpp
#include <iostream>
using namespace std;

long long minimumSteps(long long x, long long y) {
    if (x == 0) {
        return y == 0 ? 0 : -1;
    }

    long long steps = 0;
    while (y > x) {
        if (y % 2 == 1) {
            ++y;
        } else {
            y /= 2;
        }
        ++steps;
    }

    // Finish the reverse path with increments to x.
    return steps + (x - y);
}

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    long long x, y;
    cin >> x >> y;
    cout << minimumSteps(x, y) << '\n';
}
```

Example input:

```text
3 10
```

Output:

```text
3
```

**Complexity:** if `y <= x`, the computation takes $O(1)$ time. Otherwise, it takes $O(1+\log(y+1))$ time, measured using the original target, and $O(1)$ auxiliary space.

While `y > x >= 1`, an odd value is at least `3`. An increment followed by halving changes it to $(y+1)/2$, giving a constant-factor reduction. Even values are halved in one step.

The numeric answer can be much larger than the number of loop iterations. For `x = 10^18` and `y = 0`, the answer is `10^18`, computed directly.

Use `long long` for positions and the answer. A reverse increment is safe under the stated bound: even the conservative bound $10^{18}+1$ fits in signed 64-bit arithmetic. If the input were allowed up to the maximum signed 64-bit value, this increment would need a separate overflow strategy.

---

## 14. Compare the Three Reverse Rules

| Version | Odd reverse value | Even reverse value | Stopping condition |
| --- | --- | --- | --- |
| `+1`, `*2` from zero | Subtract `1` | Divide by `2` | Reach `0` |
| `*4`, `2v+1` from zero | Replace with `(v - 1) / 2` | Divide by `4` if divisible; otherwise impossible | Reach `0` |
| `-1`, `*2` from `x > 0` | Add `1` while above `x` | Divide by `2` while above `x` | At or below `x`, add the remaining difference |

The similar-looking operations lead to different rules. Write down the exact inverse operations before deciding what to do with an odd number.

## 15. Common Mistakes and Useful Checks

| Mistake | Correction |
| --- | --- |
| Doubling greedily in the forward direction | A large early jump can leave an expensive remainder; examine predecessors. |
| Forgetting `0 -> 1` in Version 1 | Count it as one operation. |
| Dividing an odd value using integer division | A reverse transition must correspond to a legal forward operation. |
| Treating `4v` as a one-bit shift | Multiplication by `4` appends two zero bits. |
| Assuming every Version 2 target is reachable | Check each forced predecessor; a value congruent to `2` modulo `4` is impossible. |
| Counting `2v + 1` as two operations in Version 2 | It is one allowed operation in that statement. |
| Subtracting one from an odd reverse value in Version 3 | The reverse of forward `-1` is `+1`. |
| Continuing to halve after Version 3 reaches `y <= x` | Finish with `x - y` reverse increments. |
| Running the Version 3 loop for `x = 0, y > 0` | Handle impossibility first; otherwise `1 -> 2 -> 1` repeats forever. |
| Simulating the final `x - y` steps individually | Add the difference directly. |
| Using floating-point `log2` to count bits | Prefer the integer loop or integer bit operations, especially near powers of two. |

Useful boundary checks:

| Version | Input | Expected answer |
| --- | --- | --- |
| 1 | `y = 0` | `0` |
| 1 | `y = 1` | `1` |
| 1 | `y = 12` | `5` |
| 2 | `y = 0` | `0` |
| 2 | `y = 2` | `-1` |
| 2 | `y = 5` | `-1` |
| 2 | `y = 9` | `3` |
| 3 | `x = 0, y = 1` | `-1` |
| 3 | `x = 7, y = 7` | `0` |
| 3 | `x = 5, y = 8` | `2` |
| 3 | `x = 10, y = 0` | `10` |

## 16. Interview and Competitive Programming Insights

**Reverse the graph when predecessors are easier to characterize.** The forward direction offers two choices, but parity can force the last operation. Reversing every legal edge preserves the length of a path; the benefit is simpler reasoning about which edges to take.

**Separate forced moves from greedy moves.** An odd target in Version 1 has only one predecessor. An even target has two, so choosing division needs a proof. In Version 2, every useful reverse move is forced. Making this distinction keeps the correctness argument precise.

**Use an exchange argument with matching endpoints.** In Versions 1 and 3, moving a halving before a pair of unit moves reaches the same state with fewer operations. This is stronger than arguing that division makes the number smaller faster.

**The stopping condition is part of the proof.** In Version 3, the rule changes once the reverse value reaches or crosses below the start. Applying a correct local rule outside its intended case can still produce a wrong answer.

**Large values do not necessarily imply many iterations.** A target of $10^{18}$ has only 60 binary digits. Halving can make a huge state space manageable, while a large block of identical unit moves can be counted arithmetically.

**Changed costs require a new argument.** These proofs assume both operations cost one step. If division or multiplication has a different cost, compare the actual path costs again before reusing the rule.

**Check small cases against a shortest-path search.** During practice, compare the proposed algorithm with BFS on small inputs. Versions 1 and 2 never need to exceed their target. For Version 3 with `x > 0` and `y > x`, an optimal path never needs to exceed `2y`: at the first doubling above `2y`, its predecessor is already above `y`, so stopping there and decrementing directly is better. This provides a finite bound for a small test oracle. Testing helps find mistakes; the exchange arguments establish correctness for the full constraints.

**Recovering a path costs space and output time.** Store the reverse states and reverse the list if an operation sequence is requested. In Version 3, the final block of `x - y` reverse increments can be enormous; keep it as a count unless the output explicitly requires every move.

## 17. Practice Check

1. In Version 1, how many steps are needed to reach `13`? Give an optimal path.
2. In Version 1, what is the answer for $y=2^k$, where $k\ge0$?
3. In Version 2, are `10` and `19` reachable? Give the answer for each.
4. Why is `21 = (10101)_2` unreachable in Version 2 even though it has an even number of zero bits?
5. In Version 3, find the answer for `x = 4, y = 7`.
6. In Version 3, why is the answer immediately `x - y` when `y <= x`?

**Answers:**

1. `6` steps: `0 -> 1 -> 2 -> 3 -> 6 -> 12 -> 13`.
2. `k + 1`: one increment to create `1`, then `k` doublings.
3. `10` is unreachable because it is even but not divisible by `4`. `19` takes `4` steps: `0 -> 1 -> 4 -> 9 -> 19`.
4. Each zero must belong to an appended `00` block. Its two separate zero runs each have odd length.
5. `2` steps: `4 -> 8 -> 7`. Backward: `7 -> 8 -> 4`.
6. Direct decrements attain that cost. Any doubling adds distance that must be removed by additional decrements and costs an operation itself.

## Quick Recap

- Start by identifying the legal predecessors of the target.
- For `+1` and `*2`, work backward: subtract from odd values and halve even values.
- The first version's answer is `bit length - 1 + popcount` for a positive target.
- For `*4` and `2v+1`, binary suffixes determine the predecessor and reveal unreachable targets.
- For `-1` and `*2`, work backward while above the start: increment odd values and halve even values, then add the remaining difference.
- Handle zero, exact operation costs, and the stopping condition explicitly.
- Each implementation uses logarithmic time in the target and constant auxiliary space.

</READING_WIDGET>
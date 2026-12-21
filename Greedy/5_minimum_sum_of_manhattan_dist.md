<VIDEO_WIDGET>

<VIDEO_ID>3828</VIDEO_ID>

</VIDEO_WIDGET>

<READING_WIDGET>

# Minimum Sum of Manhattan Distance

> _Several pieces are scattered across a board. Where should they meet so that the total number of moves is as small as possible? The board appears to make this a two-dimensional problem, but horizontal and vertical movement can be optimized independently. The median gives us one best meeting point, and the full median intervals tell us how many best meeting points exist._

## 1. Problem Statement

You are given an obstacle-free board with `N` rows and `M` columns. There are `K` pieces, and piece `i` starts at the integer cell $(x_i,y_i)$, where:

$$
1\le x_i\le N,\qquad 1\le y_i\le M.
$$

In one move, choose **one piece** and move it by one cell up, down, left, or right, staying inside the board. Diagonal movement is not allowed.

Choose a common meeting cell $(x,y)$ and move every piece there. Pieces may share cells and do not block one another.

Find:

1. **One optimal meeting cell.**
2. **The minimum total number of moves** across all pieces.
3. **The number of distinct meeting cells** that achieve this minimum.

The third question counts destinations, not movement orders or shortest paths. The meeting cell may be any board cell; it does not have to contain a piece initially.

We use `K` for the number of pieces so that `N` and `M` remain the board dimensions. The source gives no numeric bounds or formal input/output format. For the implementation in this lesson, use:

- $1\le N,M\le10^9$.
- $1\le K\le2\cdot10^5$.
- All input coordinates are valid board cells; repeated coordinates are allowed.

These working bounds and the movement conventions above make the informal statement precise.

### A Small Example

Consider pieces at:

$$
(1,1),\quad(2,2),\quad(3,3).
$$

If they meet at $(2,2)$, their move counts are:

$$
2+0+2=4.
$$

We will prove that this is optimal and that $(2,2)$ is the only optimal meeting cell.

## 2. From Moves to Manhattan Distance

To move a piece from $(x_i,y_i)$ to $(x,y)$, we must change:

- Its row coordinate by $|x-x_i|$.
- Its column coordinate by $|y-y_i|$.

Each move changes exactly one coordinate by one. Therefore, at least

$$
|x-x_i|+|y-y_i|
$$

moves are necessary. This bound is achievable: move along the row direction until the row matches, then along the column direction until the column matches. Since both endpoints are inside an obstacle-free rectangular board, this path stays inside the board.

This shortest-path length is the **Manhattan distance**:

![A path from row 1, column 1 to row 4, column 5 uses three downward moves and four rightward moves, for a Manhattan distance of seven.](images/manhattan-axis-independence.png)

$$
d\bigl((x,y),(x_i,y_i)\bigr)=|x-x_i|+|y-y_i|.
$$

Consequently, the total cost of choosing $(x,y)$ is:

$$
\boxed{C(x,y)=\sum_{i=1}^{K}\left(|x-x_i|+|y-y_i|\right).}
$$

We minimize the **sum** of these distances. Minimizing the time until everyone arrives when pieces move simultaneously would be a different objective.

## 3. The Key Observation: Axis Independence

Separate the sum into two parts:

$$
C(x,y)=\underbrace{\sum_{i=1}^{K}|x-x_i|}_{F(x)}
+\underbrace{\sum_{i=1}^{K}|y-y_i|}_{G(y)}.
$$

The first part depends only on `x`. The second depends only on `y`.

Choosing a better `x` cannot change the column-coordinate cost `G(y)`, and choosing a better `y` cannot change `F(x)`. Also, any valid row can be combined with any valid column on this board.

Therefore:

$$
\boxed{\min_{x,y}C(x,y)=\min_x F(x)+\min_y G(y).}
$$

This is the **axis independence** highlighted in the lecture. We have reduced one two-dimensional problem to two copies of the number-line problem:

> Choose a coordinate that minimizes the sum of absolute distances to the given coordinates.

We can now reuse the median idea from [Greedy on a Number Line: Median and Weighted Median](2_Median_and_Weighted_Median.md).

### Why Not Try Every Cell?

There are `N * M` possible meeting cells. Evaluating the distance to all `K` pieces at each cell takes $O(NMK)$ time.

The board can be enormous even when there are relatively few pieces. Our solution should depend on the number of pieces, not the number of board cells.

## 4. Why the Median Minimizes Absolute Distance

Consider sorted coordinates:

$$
a_1\le a_2\le\cdots\le a_K
$$

and define:

$$
H(t)=\sum_{i=1}^{K}|t-a_i|.
$$

Imagine moving `t` slightly to the right without crossing an input coordinate.

- Each coordinate to the left becomes farther away.
- Each coordinate to the right becomes closer.

If `L` coordinates lie to the left and `R` lie to the right, moving by a distance $\delta>0$ changes the cost by:

$$
H(t+\delta)-H(t)=(L-R)\delta.
$$

| Balance | Effect of moving right                              |
| ------- | --------------------------------------------------- |
| `L < R` | The cost decreases.                                 |
| `L = R` | The cost stays unchanged until the next coordinate. |
| `L > R` | The cost increases.                                 |

As we move from left to right, the balance shifts only toward having more coordinates behind us. The graph is **convex and piecewise linear**: its slope never decreases.

At a coordinate shared by several pieces, all those pieces change sides together. Repeated coordinates therefore do not invalidate the argument.

### Odd Number of Coordinates: `[2, 3, 5]`

The lecture first considers:

$$
H(t)=|t-2|+|t-3|+|t-5|.
$$

Expanding the absolute values gives:

$$
H(t)=
\begin{cases}
10-3t, & t\le2,\\
6-t, & 2\le t\le3,\\
t, & 3\le t\le5,\\
3t-10, & t\ge5.
\end{cases}
$$

The slopes are `-3`, `-1`, `+1`, and `+3`. The cost decreases until `3`, then increases. Thus:

$$
t=3,\qquad H(3)=1+0+2=3.
$$

With an odd number of coordinates, the middle coordinate is the unique minimizer.

### Even Number of Coordinates: `[1, 3, 5, 8]`

The second lecture example is:

$$
H(t)=|t-1|+|t-3|+|t-5|+|t-8|.
$$

The slopes across the five regions are:

$$
-4,\quad-2,\quad0,\quad+2,\quad+4.
$$

Between `3` and `5`, two coordinates are on each side, so moving the meeting point has no net effect on the total distance. For every $t\in[3,5]$:

$$
H(t)=(t-1)+(t-3)+(5-t)+(8-t)=9.
$$

The graph has a flat minimum. The optimal **integer** coordinates are `3`, `4`, and `5`.

![The cost for coordinates 2, 3, 5 has a unique minimum of 3 at t = 3. For coordinates 1, 3, 5, 8, the cost is flat at 9 throughout the interval from 3 to 5.](images/manhattan-median-cost-curves.png)

> **Interview Insight:** For an even number of values, averaging the middle two values produces one real-valued minimizer. The optimization result is stronger: **every coordinate between the middle two values is optimal**. That interval is essential when the question asks for the number of solutions.

## 5. A Proof That Identifies Every Optimal Coordinate

The slope argument explains the graph. Pairing coordinates gives another direct proof, including the interval endpoints.

For any $a\le b$:

$$
|t-a|+|t-b|\ge b-a,
$$

with equality **exactly when** $t\in[a,b]$.

Pair the smallest coordinate with the largest, the second smallest with the second largest, and so on.

### Even K = 2q

Each pair attains its minimum when `t` lies between its endpoints. These intervals are nested, and their intersection is:

$$
[a_q,a_{q+1}].
$$

Every point in that interval minimizes every pair simultaneously, so it minimizes the total sum. Outside the interval, the innermost pair costs strictly more than its lower bound, while no other pair can cost less than its own lower bound.

Thus the full set of minimizers is **exactly** $[a_q,a_{q+1}]$.

### Odd K = 2q + 1

Pair all coordinates except the middle coordinate $a_{q+1}$.

At $t=a_{q+1}$, every pair reaches its lower bound and the remaining term $|t-a_{q+1}|$ is zero. Any other `t` makes that remaining term positive, and no pair can improve below its lower bound.

Thus the unique minimizer is $a_{q+1}$.

### One Formula for Both Cases

For a sorted **zero-indexed** array `a`:

```text
lower = a[(K - 1) / 2]
upper = a[K / 2]
```

Integer division is used. Every coordinate in `[lower, upper]` is optimal.

- For odd `K`, the two indices are equal.
- For even `K`, they identify the two middle entries.
- Equal middle entries collapse the interval to a single coordinate, even when `K` is even.

## 6. Return to the Board: The Optimal Rectangle

Sort the row coordinates into `xs` and the column coordinates into `ys`, independently. Define:

$$
x_L=xs[(K-1)/2],\qquad x_R=xs[K/2],
$$

$$
y_L=ys[(K-1)/2],\qquad y_R=ys[K/2].
$$

The best row coordinates form $[x_L,x_R]$. The best column coordinates form $[y_L,y_R]$.

By axis independence, the complete set of optimal meeting cells is:

$$
\boxed{[x_L,x_R]\times[y_L,y_R]\quad\text{restricted to integer cells}.}
$$

This is the shaded rectangle illustrated in the lecture. It may collapse to a line segment or a single cell.

To see why no other cell is optimal, let $F_{\min}$ and $G_{\min}$ be the individual minimum costs. For every cell:

$$
C(x,y)-(F_{\min}+G_{\min})
=\bigl(F(x)-F_{\min}\bigr)+\bigl(G(y)-G_{\min}\bigr).
$$

Both terms are nonnegative. Their sum is zero exactly when both coordinates are individually optimal.

All median endpoints come from valid input coordinates, so the entire optimal rectangle already lies inside the board. No boundary adjustment is needed.

### Answer 1: One Optimal Meeting Cell

Choose:

$$
\boxed{(x_L,y_L).}
$$

This convention also returns the lexicographically smallest optimal cell: first minimize `x`, then `y`.

### Answer 2: Minimum Total Moves

Evaluate the cost at that cell:

$$
\boxed{C_{\min}=\sum_{i=1}^{K}|x_L-x_i|+\sum_{i=1}^{K}|y_L-y_i|.}
$$

There is no need to simulate any movement.

### Answer 3: Number of Optimal Meeting Cells

There are $x_R-x_L+1$ integer row choices and $y_R-y_L+1$ integer column choices. Every row choice can be paired with every column choice:

$$
\boxed{\text{number of optimal cells}=(x_R-x_L+1)(y_R-y_L+1).}
$$

The `+1` terms include both endpoints. We are counting cells, so geometric area $(x_R-x_L)(y_R-y_L)$ would be incorrect.

## 7. Worked Examples

### Example A: A Unique Meeting Cell

Return to:

$$
(1,1),\quad(2,2),\quad(3,3).
$$

Both sorted coordinate arrays are `[1, 2, 3]`. Their median intervals are `[2, 2]`.

Therefore:

- One optimal cell: `(2, 2)`.
- Minimum total moves: `2 + 0 + 2 = 4`.
- Number of optimal cells: $(2-2+1)(2-2+1)=1$.

This recovers the small three-piece example shown on the board.

### Example B: A Rectangle Containing 15 Optimal Cells

To make the lecture's rectangle-counting idea concrete, consider a `9 x 9` board with pieces at:

$$
(1,1),\quad(5,3),\quad(7,7),\quad(9,9).
$$

The sorted coordinate arrays are:

```text
xs = [1, 5, 7, 9]    -> optimal x interval: [5, 7]
ys = [1, 3, 7, 9]    -> optimal y interval: [3, 7]
```

Choose `(5, 3)`:

| Piece     | Row distance | Column distance | Total moves |
| --------- | ------------ | --------------- | ----------- |
| `(1, 1)`  | 4            | 2               | 6           |
| `(5, 3)`  | 0            | 0               | 0           |
| `(7, 7)`  | 2            | 4               | 6           |
| `(9, 9)`  | 4            | 6               | 10          |
| **Total** | **10**       | **12**          | **22**      |

The optimal rows are `5, 6, 7`, and the optimal columns are `3, 4, 5, 6, 7`. Therefore:

$$
\text{number of optimal cells}=3\cdot5=15.
$$

Every one of those 15 cells gives total cost `22`. For instance, `(6, 4)` is optimal even though no piece starts there.

![On the 9 by 9 board, the optimal meeting cells occupy rows 5 through 7 and columns 3 through 7. The teal rectangle contains 15 cells, each with total cost 22; A, B, C, and D mark the four starting pieces.](images/manhattan-optimal-rectangle.png)

### Example C: Even K Can Still Give a Unique Answer

For pieces at `(2, 2), (2, 2), (2, 2), (8, 8)`, both sorted arrays are `[2, 2, 2, 8]`.

The two middle coordinates are equal on each axis. The only optimal cell is `(2, 2)`, and its cost is `12`.

An even number of pieces allows a range of minimizers; it does not guarantee more than one.

## 8. Algorithm

1. Store all row coordinates in `xs` and all column coordinates in `ys`.
2. Sort the two arrays independently.
3. Read the lower and upper median on each axis.
4. Choose the lower medians as the meeting cell.
5. Sum the absolute distances to these medians.
6. Multiply the inclusive lengths of the median intervals to count optimal cells.

Sorting the axes independently loses the original point pairings, but those pairings are unnecessary for this objective:

$$
\sum_i|x-x_i|+\sum_i|y-y_i|
$$

depends only on the two coordinate lists. Do not apply this reasoning automatically to objectives that combine a point's coordinates inside a nonseparable expression.

## 9. C++ Implementation

The following is a complete program using the input/output convention defined for this lesson.

**Input:**

- First line: `N M K`.
- Next `K` lines: `x_i y_i`.

**Output:**

- First line: one optimal meeting cell `x y`.
- Second line: the minimum total number of moves.
- Third line: the number of optimal meeting cells.

```cpp
#include <algorithm>
#include <cstdlib>
#include <iostream>
#include <vector>
using namespace std;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    long long N, M;
    int K;
    cin >> N >> M >> K;

    vector<long long> xs(K), ys(K);
    for (int i = 0; i < K; ++i) {
        cin >> xs[i] >> ys[i];
    }

    sort(xs.begin(), xs.end());
    sort(ys.begin(), ys.end());

    int lowerIndex = (K - 1) / 2;
    int upperIndex = K / 2;

    long long xL = xs[lowerIndex];
    long long xR = xs[upperIndex];
    long long yL = ys[lowerIndex];
    long long yR = ys[upperIndex];

    long long minimumMoves = 0;
    for (int i = 0; i < K; ++i) {
        minimumMoves += abs(xs[i] - xL);
        minimumMoves += abs(ys[i] - yL);
    }

    long long rowChoices = xR - xL + 1;
    long long columnChoices = yR - yL + 1;
    long long optimalCells = rowChoices * columnChoices;

    cout << xL << ' ' << yL << '\n';
    cout << minimumMoves << '\n';
    cout << optimalCells << '\n';
}
```

Example input:

```text
9 9 4
1 1
5 3
7 7
9 9
```

Output:

```text
5 3
22
15
```

`N` and `M` describe the valid coordinate ranges. We do not need them in the median calculations because all input coordinates are valid and their median intervals stay inside the board.

### Complexity and Numeric Types

- **Time:** $O(K\log K)$ for sorting, followed by an $O(K)$ cost scan.
- **Space:** $O(K)$ for the coordinate arrays. No board is allocated.

Under the working bounds:

$$
C_{\min}\le K(N+M-2)<4\cdot10^{14},
$$

and:

$$
\text{optimalCells}\le NM\le10^{18}.
$$

Both fit in signed 64-bit `long long`. The factors in the multiplication are already `long long`, so the product is computed in that type. If a different problem permits larger bounds, recheck both the distance sum and the product before choosing a type.

## 10. Common Mistakes and Edge Cases

| Mistake                                                               | Correction                                                                                                   |
| --------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| Taking the mean of each coordinate list                               | Absolute distance is minimized by medians. The mean is associated with squared distance.                     |
| Taking the midpoint of the extreme coordinates                        | Interior pieces also contribute to the sum. Use the middle ranks of all coordinates.                         |
| Checking only cells that already contain a piece                      | An optimal cell need not be an input point.                                                                  |
| Sorting point pairs and reading both coordinates from the middle pair | That finds a middle row coordinate, but generally not a middle column coordinate. Sort each axis separately. |
| Using only the average of the two middle values                       | It gives at most one candidate and loses the full interval needed for counting.                              |
| Forgetting `+1` in interval lengths                                   | Count integer coordinates inclusively.                                                                       |
| Assuming even `K` always means multiple solutions                     | Equal middle values can collapse one or both intervals.                                                      |
| Removing duplicate coordinates                                        | Each piece contributes separately; duplicates affect the median ranks and cost.                              |
| Using 32-bit integers for the sum or product                          | Both can overflow even when individual coordinates fit.                                                      |
| Counting shortest paths as different solutions                        | This lesson counts distinct optimal meeting cells only.                                                      |

Useful checks:

| Case                             | Expected behavior                                                                                                          |
| -------------------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| One piece                        | Its initial cell is the unique optimum; cost is zero.                                                                      |
| All pieces at one cell           | That cell is the unique optimum; cost is zero.                                                                             |
| Odd number of pieces             | Both median intervals collapse; there is exactly one optimal cell.                                                         |
| Exactly two pieces               | Every cell in the axis-aligned rectangle between them is optimal; the minimum total moves equals their Manhattan distance. |
| All pieces in one row            | The optimal rectangle has only one row; optimize the column coordinate.                                                    |
| Very large board with few pieces | Runtime depends on `K`, not on the board area.                                                                             |

## 11. Interview and Competitive Programming Insights

**Separate the objective before choosing a technique.** The decisive step is rewriting the total cost as `F(x) + G(y)`. The median becomes useful after this reduction.

**Check that the feasible choices also separate.** The board permits any row-column combination, so independent minima can be combined. If the destination must be one of the original points, lie on a diagonal, or belong to an arbitrary set of allowed cells, the coordinate-wise medians may not form a permitted destination. Obstacles can also make shortest-path distance differ from Manhattan distance.

**The optimal cell need not be an input point, even when it is unique.** For `(1, 1), (2, 3), (3, 2)`, the unique optimum is `(2, 2)`. Its row and column medians come from different pieces.

**Retain all minimizers when counting is requested.** Returning one median solves the first two questions. Keeping the lower and upper medians solves the third without searching the rectangle.

**The argument extends to more dimensions.** For a sum of Manhattan distances in `d` independent coordinates, choose a median separately in each dimension. The optimal set is the Cartesian product of the median intervals. For integer coordinates, multiply their inclusive lengths, checking for overflow.

**Weighted pieces lead to weighted medians.** If moving piece `i` one cell costs a positive weight $w_i$, then the objective becomes:

$$
\sum_i w_i|x-x_i|+\sum_i w_i|y-y_i|.
$$

The axes still separate, but each uses weighted medians. When sorting one axis, keep each coordinate attached to its weight. An exact half-weight split can create a flat interval; the ordinary middle-index formula does not apply.

**Convexity explains why the median works; it does not require numerical search.** The lecture's graphs decrease, possibly flatten, then increase. The exact middle-coordinate characterization gives the answer directly, including ties and integer counts.

## 12. Practice Check

1. For one-dimensional coordinates `[1, 3, 5, 8]`, what are the minimum cost and all optimal integer positions?
2. For pieces at `(1, 1), (2, 3), (3, 2)`, find the optimal cell, minimum moves, and number of optimal cells.
3. For two pieces at `(1, 2)` and `(4, 6)`, find the minimum total moves and number of optimal meeting cells.
4. Suppose the optimal row interval is `[5, 7]` and the optimal column interval is `[3, 7]`. Why is the number of optimal cells `15`, not `8`?
5. Can four pieces have exactly one optimal meeting cell?
6. Why can the row and column arrays be sorted independently here?

**Answers:**

1. Minimum cost `9`; optimal integer positions are `3`, `4`, and `5`.
2. `(2, 2)`, with total moves `2 + 1 + 1 = 4`; exactly one optimal cell.
3. Minimum total moves $|4-1|+|6-2|=7$. There are $(4-1+1)(6-2+1)=4\cdot5=20$ optimal cells.
4. There are three inclusive row choices and five inclusive column choices. Their product is `15`. The product of coordinate differences, `2 * 4`, measures geometric area instead.
5. Yes. For example, `(2, 2), (2, 2), (2, 2), (8, 8)` have equal middle coordinates on both axes.
6. The cost is the sum of a row-only expression and a column-only expression. Reordering either list does not change its sum.

## Further Study

The source recommends [Manhattan Queries — Competitive Programming Live Streams](https://www.youtube.com/watch?v=BgmyTNw7f08) for further study of Manhattan-distance problems.

</READING_WIDGET>

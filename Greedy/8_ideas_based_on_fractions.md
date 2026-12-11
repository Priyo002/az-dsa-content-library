<VIDEO_WIDGET>

<VIDEO_ID>652</VIDEO_ID>

</VIDEO_WIDGET>

<READING_WIDGET>

# Ideas Based on Fractions

> *Two quantities can look different while representing the same ratio. Reducing fractions gives us an exact way to recognize that equality. Once equal ratios share a single representation, a mathematical condition becomes a frequency-counting problem—even when the original problem involves array indices or points on a plane.*

## 1. The Main Idea: Turn Ratios into Exact Keys

Consider the fractions:

$$
\frac{2}{3},\qquad \frac{4}{6},\qquad \frac{10}{15}.
$$

Their numerators and denominators differ, but they all represent the same value. Dividing each numerator and denominator by their greatest common divisor gives the same pair:

$$
\boxed{(2,3).}
$$

This pair is a **canonical representation**: every fraction with the same value produces the same key.

The lecture develops this idea through two problems:

1. Count index pairs satisfying $A[i]\cdot j=A[j]\cdot i$.
2. Find the maximum number of points lying on one straight line.

In the first problem, the useful ratio is `A[i] / i`. In the second, it is the slope between two points. Both problems become manageable when we store reduced integer pairs instead of decimal approximations.

The core technique here is **algebraic transformation followed by grouping**. No greedy choice is required.

## 2. Why Not Store a Fraction as a Decimal?

A tempting representation is:

```cpp
double ratio = static_cast<double>(numerator) / denominator;
```

However, many rational values cannot be represented exactly in binary floating point. Distinct fractions can also round to the same stored value.

This matters especially when values can be as large as $10^{18}$. A typical C++ `double` uses IEEE 754 binary64, which cannot distinguish every consecutive integer beyond $2^{53}$. Converting large integers to `double` can lose information even before division.

An epsilon comparison does not give a clean replacement for exact map keys. Approximate equality can be nontransitive: `a` may be close to `b`, and `b` close to `c`, while `a` is not close to `c`.

Integer division is also unsuitable:

```cpp
5 / 2  // 2
7 / 3  // 2
```

These fractions are different, but integer division merges them.

> **CP Insight:** When inputs are integers and the condition requires exact ratio equality, store a reduced numerator-denominator pair. Floating point is useful for approximate numerical answers; it is unnecessary for these exact counting problems.

## 3. Building a Canonical Fraction Representation

For a fraction $a/b$ with $b\ne0$:

1. Compute $g=\gcd(|a|,|b|)$.
2. Divide both components by `g`.
3. If the denominator is negative, negate both components.

The resulting denominator is positive, and the numerator carries the sign.

| Original fraction | Reduced key |
| --- | --- |
| `6 / 8` | `(3, 4)` |
| `-6 / 8` | `(-3, 4)` |
| `6 / -8` | `(-3, 4)` |
| `-6 / -8` | `(3, 4)` |
| `0 / 7` | `(0, 1)` |
| `0 / -7` | `(0, 1)` |

Reduction alone is insufficient if the sign can remain in either component. Without sign normalization, `(-3, 4)` and `(3, -4)` would be different keys for the same value.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/6ac02c9d-dcad-4957-abed-d06e9c7251ca.png" alt="Fractions 2/3, 4/6, and 10/15 reduce by their respective GCDs to the same key (2, 3). For 6/-8, reduction gives (3, -4), then flipping both signs gives the canonical key (-3, 4) with a positive denominator." style="max-width: 100%; height: auto;" identifier="az-img-upload">

### Why Is the Representation Unique?

Suppose $p/q=r/s$, both fractions are reduced, and `q` and `s` are positive. Then:

$$
ps=rq.
$$

Since `p` and `q` are coprime, `q` must divide `s`. Similarly, `s` must divide `q`. Positive denominators therefore satisfy `q = s`, which then gives `p = r`.

Thus two finite fractions are equal **if and only if their normalized pairs are equal**.

### Zero Denominators Need a Meaning from the Problem

There is no ordinary rational value for `a / 0`. Nevertheless, a problem may require a special category:

- In the geometry problem, `(1, 0)` will represent a **vertical line direction**, regardless of whether the vertical displacement is positive or negative.
- `(0, 0)` has no direction at all. It must be handled separately.

The lecture's helper returns `(0, 0)` for `0 / 0`. Such a sentinel can identify a special case, but assigning it a key does not make it a valid fraction or slope. We must decide how that case contributes to the answer.

---

## 4. Problem 1: Count Pairs with Equal Value-to-Index Ratios

Given an array `A` of length `N`, count pairs of **zero-based indices** `(i, j)` satisfying:

$$
0\le i<j<N
$$

and:

$$
\boxed{A[i]\cdot j=A[j]\cdot i.}
$$

The lecture gives the upper bounds $N\le10^5$ and $A[i]\le10^{18}$. We use the positive-value version:

- $1\le N\le10^5$.
- $1\le A[i]\le10^{18}$.

We will also explain how the answer changes if zero values are allowed. The index convention matters: replacing `i` by `i + 1` changes the problem.

### Brute Force

Try every pair `(i, j)` and check the equation. This takes $O(N^2)$ time, which is too expensive for $N=10^5$.

There is also a numeric issue. A product such as `A[i] * j` can approach $10^{23}$, beyond the range of a signed 64-bit integer. Even though each input fits in `long long`, their product may not.

### Rewrite the Condition

When `i > 0` and `j > 0`, divide both sides by `i * j`:

$$
A[i]\cdot j=A[j]\cdot i
\iff
\frac{A[i]}{i}=\frac{A[j]}{j}.
$$

Define:

$$
B[i]=\text{reduced pair representing }\frac{A[i]}{i}.
$$

Now the task is to count pairs of equal keys.

The division is an algebraic step, not an instruction to compute a decimal value. In code, `B[i]` is a pair of integers.

### Handle Index Zero Before Dividing

For a pair `(0, j)` with `j > 0`, the original equation becomes:

$$
A[0]\cdot j=A[j]\cdot0=0.
$$

Because `A[0] > 0`, this is impossible. Index `0` contributes no valid pair and can be skipped.

This is why we must check the domain before transforming an equation into fractions. The expression `A[0] / 0` is not a finite ratio.

## 5. Count Earlier Occurrences of Each Key

Process indices from left to right. Maintain:

```text
frequency[key] = number of earlier positive indices with this reduced ratio
```

For each current index `j`:

```cpp
answer += frequency[key];
++frequency[key];
```

If `key` has occurred `k` times, each earlier occurrence forms one new valid pair ending at `j`.

The order matters: **count first, then insert**. Inserting first would also count the current index paired with itself.

### Dry Run

Consider:

$$
A=[7,2,4,9,8].
$$

Index `0` contributes nothing. For the remaining indices:

| Index `j` | `A[j] / j` | Reduced key | Earlier matches | Running answer |
| --- | --- | --- | --- | --- |
| 1 | `2 / 1` | `(2, 1)` | 0 | 0 |
| 2 | `4 / 2` | `(2, 1)` | 1 | 1 |
| 3 | `9 / 3` | `(3, 1)` | 0 | 1 |
| 4 | `8 / 4` | `(2, 1)` | 2 | 3 |

The valid pairs are `(1, 2)`, `(1, 4)`, and `(2, 4)`.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/46c5e2e9-80c1-4af6-8ccb-c7a2ea7746f2.png" alt="Scanning A = [7, 2, 4, 9, 8] skips index zero. Positive indices produce keys (2, 1), (2, 1), (3, 1), and (2, 1), with 0, 1, 0, and 2 earlier matches. Counting before inserting yields a total of three valid pairs." style="max-width: 100%; height: auto;" identifier="az-img-upload">

For example, pair `(2, 4)` satisfies:

$$
A[2]\cdot4=4\cdot4=16=8\cdot2=A[4]\cdot2.
$$

### Connection to Combinations

If a key occurs `k` times, its total contribution is:

$$
0+1+\cdots+(k-1)=\binom{k}{2}=\frac{k(k-1)}{2}.
$$

This is the `0 + 1 + 2 = 3 = 3C2` observation shown in the lecture. We can either compute final frequencies and sum combinations, or accumulate the same result during the scan.

### Correctness

Before processing index `j`, the map contains exactly the normalized ratios for indices `1` through `j - 1`.

By the fraction equivalence, an earlier index `i` forms a valid pair with `j` exactly when its key equals the current key. Therefore, adding that key's frequency counts every valid pair ending at `j` and no invalid pair.

The increment preserves the map invariant. Every pair has one unique larger index, so it is counted exactly once. Pairs involving index zero are impossible under the positive-value constraint.

## 6. C++ Implementation: Count Pairs

**Input:** `N`, followed by `N` positive integers.

**Output:** the number of valid pairs.

The program uses C++17 for `std::gcd`.

```cpp
#include <iostream>
#include <map>
#include <numeric>
#include <utility>
using namespace std;

using ll = long long;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    int n;
    cin >> n;

    map<pair<ll, ll>, ll> frequency;
    ll answer = 0;

    for (int j = 0; j < n; ++j) {
        ll value;
        cin >> value;

        if (j == 0) continue;  // A[0] > 0: no valid pair contains index 0.

        ll denominator = j;
        ll g = gcd(value, denominator);
        pair<ll, ll> key = {value / g, denominator / g};

        answer += frequency[key];
        ++frequency[key];
    }

    cout << answer << '\n';
}
```

Example input:

```text
5
7 2 4 9 8
```

Output:

```text
3
```

`map::operator[]` initializes an unseen key's count to zero. The array itself need not be stored because each value is processed once.

### Complexity and Numeric Types

Each index performs a GCD computation and $O(\log N)$ map work. If `V` bounds the magnitudes supplied to GCD, a general bound is:

$$
O\bigl(N(\log V+\log N)\bigr)
$$

time and $O(N)$ auxiliary space. Here one GCD argument is the index, which is less than `N`, so the usual Euclidean-algorithm bound also gives $O(N\log N)$ total time under fixed-width integer arithmetic.

The answer must be `long long`. Even with positive values, all `N - 1` positive indices can have the same ratio. At `N = 100000`:

$$
\binom{99999}{2}=4{,}999{,}850{,}001,
$$

which exceeds signed 32-bit range.

The implementation never forms `A[i] * j`, avoiding the large cross products entirely.

### Extension: What If Zero Values Are Allowed?

For positive indices, nothing changes. If `value = 0`, then `gcd(0, j) = j`, giving the key `(0, 1)`.

Index zero is different:

- If `A[0] != 0`, it contributes no pair.
- If `A[0] == 0`, it forms a valid pair with **every** index `j > 0`, regardless of `A[j]`.

For the nonnegative-value version, replace the index-zero branch with:

```cpp
if (j == 0) {
    if (value == 0) answer += n - 1;
    continue;
}
```

Do not insert `(0, 0)` into the frequency map and expect equality grouping to handle it. For `A = [0, 2, 4]`, all three pairs are valid: two involve index zero, and one comes from equal positive-index ratios. Treating `(0, 0)` as an ordinary separate key would miss the first two.

---

## 7. Problem 2: Maximum Points on a Straight Line

Given `N` points with integer coordinates:

$$
P_i=(x_i,y_i),
$$

find the maximum number of input points that lie on a single infinite straight line.

Repeated coordinates are allowed, and **each occurrence counts separately**. The lecture's duplicate-point examples make this distinction important.

The board shows a small version with $N\le100$ and a larger version with $N\le2000$. We solve the larger version. Since coordinate limits are not specified in the screenshots, use these working bounds for the implementation:

- $1\le N\le2000$.
- $-10^9\le x_i,y_i\le10^9$.

The program returns the maximum count. A later extension explains how to recover a line attaining it.

### A Brute-Force Starting Point

Two distinct coordinates determine a line. Choose every such pair, then scan all points to count those lying on that line.

A point `k` is collinear with distinct points `i` and `j` exactly when:

$$
(x_j-x_i)(y_k-y_i)=(y_j-y_i)(x_k-x_i).
$$

This gives an $O(N^3)$ approach. It is a reasonable starting point for the smaller version, but at `N = 2000` the cubic scale is about $8\cdot10^9$ operations.

Pairs of identical coordinates do not define a line and must be skipped. If every coordinate is identical, the answer is `N`.

## 8. Fix One Point and Group the Others by Slope

Choose an **anchor** point:

$$
P_i=(x_i,y_i).
$$

For another point at different coordinates, define:

$$
dy=y_j-y_i,\qquad dx=x_j-x_i.
$$

When `dx != 0`, the line through the two points has slope:

$$
m=\frac{dy}{dx}.
$$

All points with the same slope from this anchor lie on the same line through it. Therefore:

> For a fixed anchor, group the other points by normalized slope and find the largest group.

Repeat for every anchor and take the maximum.

### Why Is the Anchor Necessary?

Equal slopes alone identify parallel directions, not necessarily the same line.

For example, `y = x` and `y = x + 5` have the same slope but are different lines. Once the anchor is fixed, the intercept is fixed too. For a finite slope:

$$
c=y_i-mx_i.
$$

The anchor and slope together identify the line. A vertical direction through the anchor similarly identifies `x = x_i`.

Consequently, the slope-frequency map must be **new for every anchor**. A single global slope map would mix parallel lines at different positions.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/58742f76-1616-4f7b-bc0e-ec1c65e11cb7.png" alt="The parallel lines y = x and y = x + 5 have the same slope but contain different points. Fixing anchor (0, 0) groups (2, 2) and (4, 4) under slope key (1, 1), giving three points including the anchor; points (0, 5) and (2, 7) lie on the other line." style="max-width: 100%; height: auto;" identifier="az-img-upload">

### Points on Opposite Sides Must Share a Key

Take anchor `(2, 2)` and points `(1, 1)` and `(3, 3)`.

Their displacement pairs `(dy, dx)` are `(-1, -1)` and `(1, 1)`. Both normalize to `(1, 1)` because they lie on the same straight line.

We are grouping complete lines through the anchor, so opposite directions belong together.

## 9. Special Slopes and Duplicate Points

### Vertical Lines

When `dx = 0` and `dy != 0`, store:

```text
(1, 0)
```

Both upward and downward vertical displacements get this key. It denotes a vertical direction, not a finite fraction.

### Horizontal Lines

When `dy = 0` and `dx != 0`, store:

```text
(0, 1)
```

Leftward and rightward displacements belong to the same horizontal line.

### Negative Slopes

For nonzero components, reduce using the GCD of their absolute values, then make the denominator positive:

$$
\frac{-2}{4}=\frac{2}{-4}=-\frac12
\quad\longrightarrow\quad(-1,2).
$$

This is the sign correction developed in the later code screenshots.

### Duplicate Coordinates Belong to Every Line Through the Anchor

If `dx = 0` and `dy = 0`, the other point coincides with the anchor. It does not define a slope.

Maintain a separate count:

```text
same = number of input points at the anchor's coordinates, including the anchor
```

Every one of these points lies on every line through the anchor. If the largest slope group has size `bestSlopeCount`, the best count through this anchor is:

$$
\boxed{\text{same}+\text{bestSlopeCount}.}
$$

Initialize `bestSlopeCount = 0`. This also handles the case where no slope group exists.

### The Duplicate Example from the Lecture

Consider:

$$
(2,2),\quad(2,2),\quad(3,3),\quad(3,3).
$$

All four input points lie on `y = x`, so the correct answer is `4`.

With anchor `(2, 2)`:

- `same = 2`.
- Slope `(1, 1)` occurs twice, once for each copy of `(3, 3)`.
- The total is `2 + 2 = 4`.

Putting the coincident point into a separate `(0, 0)` slope group and using `1 + largest frequency` would return `3`. This is the failure illustrated by the intermediate terminal output in the screenshots.

### One More Boundary Case: All Points Are Identical

If all `N` points are `(2, 2)`, then `same = N` and the slope map is empty.

Updating the answer only while iterating over map entries would miss this case. Compute `same + bestSlopeCount` after the scan, even when the map is empty. The same rule correctly returns `1` for a single point.

## 10. Worked Example with Several Slopes

Consider:

$$
(0,0),\quad(1,1),\quad(2,2),\quad(-1,-1),\quad(0,2),\quad(0,0).
$$

Choose `(0, 0)` as the anchor:

| Point | `(dy, dx)` | Treatment |
| --- | --- | --- |
| `(0, 0)` — anchor | `(0, 0)` | Increment `same` |
| `(1, 1)` | `(1, 1)` | Slope key `(1, 1)` |
| `(2, 2)` | `(2, 2)` | Slope key `(1, 1)` |
| `(-1, -1)` | `(-1, -1)` | Slope key `(1, 1)` |
| `(0, 2)` | `(2, 0)` | Vertical key `(1, 0)` |
| `(0, 0)` — duplicate | `(0, 0)` | Increment `same` |

We obtain:

```text
same = 2
frequency[(1, 1)] = 3
frequency[(1, 0)] = 1
```

The best line through this anchor is `y = x`, containing `2 + 3 = 5` input points. The vertical line `x = 0` contains `2 + 1 = 3`.

The duplicate is included in both candidate counts because it lies on both candidate lines. We take a maximum; we do not add counts from different lines.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/9d95e628-e20b-43c0-a9b3-dc813f5a3f06.png" alt="Two occurrences at anchor (0, 0) contribute same = 2. Points (-1, -1), (1, 1), and (2, 2) share slope key (1, 1), while (0, 2) has vertical key (1, 0). The diagonal contains 2 + 3 = 5 input points and the vertical contains 2 + 1 = 3." style="max-width: 100%; height: auto;" identifier="az-img-upload">

## 11. C++ Implementation: Maximum Collinear Points

**Input:** `N`, followed by `N` lines containing `x_i y_i`.

**Output:** the maximum number of input points on one line.

```cpp
#include <algorithm>
#include <cassert>
#include <cstdlib>
#include <iostream>
#include <map>
#include <numeric>
#include <utility>
#include <vector>
using namespace std;

using ll = long long;

// Requires a nonzero displacement. The key is (dy, dx).
pair<ll, ll> normalizedSlope(ll dy, ll dx) {
    assert(dy != 0 || dx != 0);

    if (dx == 0) return {1, 0};  // Vertical line.
    if (dy == 0) return {0, 1};  // Horizontal line.

    ll g = gcd(abs(dy), abs(dx));
    dy /= g;
    dx /= g;

    if (dx < 0) {
        dy = -dy;
        dx = -dx;
    }

    return {dy, dx};
}

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    int n;
    cin >> n;

    vector<pair<ll, ll>> points(n);
    for (auto& [x, y] : points) cin >> x >> y;

    int answer = 0;

    for (int i = 0; i < n; ++i) {
        map<pair<ll, ll>, int> frequency;
        int same = 0;
        int bestSlopeCount = 0;

        for (int j = 0; j < n; ++j) {
            ll dx = points[j].first - points[i].first;
            ll dy = points[j].second - points[i].second;

            if (dx == 0 && dy == 0) {
                ++same;  // Includes j == i and every duplicate coordinate.
                continue;
            }

            auto key = normalizedSlope(dy, dx);
            int count = ++frequency[key];
            bestSlopeCount = max(bestSlopeCount, count);
        }

        answer = max(answer, same + bestSlopeCount);
    }

    cout << answer << '\n';
}
```

Example input:

```text
4
2 2
2 2
3 3
3 3
```

Output:

```text
4
```

Coordinates are stored as `long long`, so subtraction occurs in that type. Under the working bounds, differences have magnitude at most $2\cdot10^9$, making subtraction, absolute values, and sign changes safe.

### Correctness

Fix an anchor `i`.

Every point at different coordinates determines exactly one line through the anchor. Two such points lie on the same line through the anchor exactly when their normalized slope keys agree, including horizontal and vertical lines. Hence each map frequency counts all noncoincident input points on one candidate line.

Every coincident point lies on every candidate line, so adding `same` to the largest frequency gives the maximum count through the anchor. If all points coincide with the anchor, any line through it contains all `same` points, and `bestSlopeCount = 0` gives the correct result.

Finally, a line attaining the global maximum contains at least one input point. When that point is selected as anchor, the algorithm considers that line's group and obtains its full count. Every candidate count also comes from an actual line, so the algorithm returns exactly the global maximum.

### Complexity

Let `C` bound the absolute coordinate differences, with `C >= 2` for logarithmic notation.

- There are `N` choices of anchor and `N` points to examine for each.
- A GCD takes $O(\log C)$ time.
- Each map update takes $O(\log N)$ time.

Therefore:

$$
\boxed{O\bigl(N^2(\log C+\log N)\bigr)\text{ time},\qquad O(N)\text{ auxiliary space}.}
$$

With fixed-size coordinates and GCD cost treated as bounded, this is commonly stated as $O(N^2\log N)$ using `map`.

An `unordered_map` with a suitable pair hash gives expected constant-time map operations, yielding expected $O(N^2(\log C+1))$ time. Hash-table operations do not guarantee that bound in the worst case. The ordered map is a straightforward deterministic choice for this lesson.

---

## 12. Common Mistakes and Edge Cases

| Mistake | Why it fails / correction |
| --- | --- |
| Storing ratios as integers or `double` | Integer division truncates; floating point can merge distinct exact values. Store reduced pairs. |
| Reducing without normalizing signs | Equal negative ratios can produce different keys. Keep the denominator positive. |
| Taking absolute values of both components and discarding the sign | Merges positive and negative slopes. Use absolute values for GCD, then retain the ratio's sign. |
| Dividing by an index without checking zero | The algebra requires nonzero denominators. Evaluate the original equation at index zero. |
| Treating `(0, 0)` as an ordinary ratio | It has no fraction value or direction; its contribution depends on the problem. |
| Incrementing a pair-count frequency before adding it | Counts a self-pair. Query first, then increment. |
| Using a single slope map for every anchor | Mixes parallel lines at different locations. Reset the map per anchor. |
| Counting opposite directions separately | Points on both sides of the anchor can lie on one straight line. Normalize to the same key. |
| Putting duplicate coordinates in a slope bucket | Duplicates belong to every line through the anchor. Count them separately. |
| Adding `1` after `same` already includes the anchor | Counts the anchor twice. Use `same + bestSlopeCount`. |
| Updating the answer only for nonempty slope groups | Fails for one point or all identical points. Always evaluate `same + bestSlopeCount`. |
| Assuming 64-bit inputs imply safe 64-bit products | Products can overflow. Avoid them or choose a sufficiently wide intermediate type. |

Useful checks:

| Case | Expected result |
| --- | --- |
| Pair problem: one positive element | `0` pairs |
| Pair problem: `A = [5, 3, 6, 9]` | `3` pairs among indices `1, 2, 3` |
| Zero-allowed pair variant: `A = [0, 0, 0, 0]` | All $\binom42=6$ pairs |
| Geometry: one point | `1` |
| Geometry: four copies of `(2, 2)` | `4` |
| Geometry: `(3, -2), (3, 0), (3, 7)` | `3` on a vertical line |
| Geometry: `(-2, 5), (0, 5), (4, 5)` | `3` on a horizontal line |
| Geometry: `(-1, 1), (0, 0), (1, -1)` | `3` on a negative-slope line |
| Geometry: `(0, 0), (1, 1), (0, 2), (1, 3)` | `2`; equal slopes from different anchors do not imply one line |

## 13. Interview and Competitive Programming Insights

**Look for equality of transformed values.** The equation `A[i] * j == A[j] * i` appears to require pairwise comparison. Rearranging it reveals an exact key for each index. Once the key is known, frequency counting replaces the quadratic search.

**Separate exceptional inputs before grouping.** `(0, 0)` is a useful warning sign. In Problem 1, a zero value at index zero matches every later index. In Problem 2, a coincident point belongs to every line through the anchor. Neither case behaves like one ordinary equality bucket.

**Fix an object to remove a degree of freedom.** A line needs both direction and position. Fixing an anchor supplies the position, leaving only the direction to group. This reduces a cubic line-enumeration approach to roughly quadratic work.

**A pair used as a map key need not be ordered numerically as a fraction.** `map<pair<ll, ll>, ...>` uses lexicographic ordering. That is sufficient for grouping identical canonical keys. It does not sort fractions by their mathematical values: `(1, 2)` precedes `(1, 3)` lexicographically even though $1/2>1/3$.

**Comparing fractions is a different task from grouping them.** With positive denominators, $a/b<c/d$ exactly when $ad<cb$. Those products require an overflow check. Under Problem 1's bounds, a compiler-supported `__int128` can hold the cross products; cast before multiplication. Reduced pairs avoid multiplication for equality grouping, but lexicographic comparison does not replace rational comparison.

**Check the type of the subtraction too.** If coordinates were stored as `int`, assigning `x[j] - x[i]` to `long long` would not widen the subtraction itself. Store the coordinates in the wider type or cast before subtracting. With unrestricted signed 64-bit inputs, even subtraction or `abs(LLONG_MIN)` needs additional care; the working bounds here avoid those cases.

**Recovering a line requires little extra information.** Save the winning anchor and one noncoincident point from its winning slope group. Their two coordinates define an optimal line. If all input points coincide, any line through that coordinate works. Keeping a witness is often simpler than computing a slope and intercept as decimals.

**Duplicate compression is an optional extension.** If many coordinates repeat, combine identical coordinates into one point with a multiplicity. For each unique anchor, add the other point's multiplicity to its slope group, then add the anchor's multiplicity to the best group. With `U` unique points, the main work depends on $U^2$ instead of $N^2$. Removing duplicates without retaining their counts changes the answer.

## 14. Practice Check

1. What keys represent `12 / 18`, `-12 / 18`, and `12 / -18`?
2. A reduced ratio occurs at five positive indices. How many valid pairs does that group contribute?
3. For `A = [9, 2, 4, 6, 12]`, how many pairs satisfy the equation using zero-based indices?
4. If zeros are allowed, how many pairs are valid for `A = [0, 2, 4]`?
5. Relative to anchor `(2, 2)`, do `(1, 1)` and `(3, 3)` produce the same slope key?
6. Find the maximum collinear count for `(0, 0), (0, 0), (1, 1), (2, 2), (0, 3)`.
7. What should the geometry algorithm return for five copies of `(4, -2)`?
8. Why can we not use one global map keyed only by slope?
9. Does a `map<pair<long long, long long>, int>` list normalized fractions in increasing numerical order?

**Answers:**

1. `(2, 3)`, `(-2, 3)`, and `(-2, 3)`.
2. $\binom52=10$, equivalently `0 + 1 + 2 + 3 + 4`.
3. `3`. Indices `1, 2, 3` have ratio `2`; index `4` has ratio `3`. Index `0` contributes nothing.
4. `3`. Index zero pairs with both later indices, and indices `1` and `2` share ratio `2`.
5. Yes. `(-1, -1)` and `(1, 1)` both normalize to `(1, 1)`.
6. `4`, on `y = x`. Both copies of `(0, 0)` count.
7. `5`. The slope map is empty, but `same = 5`.
8. Equal slopes can belong to different parallel lines. The anchor supplies the missing position information.
9. No. It uses lexicographic pair ordering, which is sufficient for grouping but not for numerical fraction sorting.

</READING_WIDGET>

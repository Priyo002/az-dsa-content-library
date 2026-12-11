<VIDEO_WIDGET>

<VIDEO_ID>458</VIDEO_ID>

</VIDEO_WIDGET>

<READING_WIDGET>

# Pigeonhole Principle

> *Sometimes a problem appears to require checking every possible choice. Before searching, ask whether a valid answer is forced to exist. The pigeonhole principle turns a simple counting observation into a useful algorithm: when more objects are assigned to fewer categories, some category must repeat.*

## 1. The Pigeonhole Principle

Suppose we place **four pigeons into three holes**. At least one hole must contain two or more pigeons.

Why? If every hole contained at most one pigeon, the three holes could accommodate at most three pigeons. The fourth pigeon forces a repetition.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/5457bd88-9e7c-454b-b6f9-a4c3bf87a181.png" alt="Four numbered objects occupy three categories. Category 1 contains objects 1 and 4, illustrating the forced repetition when there are more objects than categories." style="max-width: 100%; height: auto;" identifier="az-img-upload">

More generally:

> If more than `K` objects are placed into `K` categories, at least one category contains two or more objects.

The objects need not be birds, and the categories need not be physical containers. In an algorithm, they might be:

| Objects | Categories |
| --- | --- |
| Integers | Their remainders modulo `K` |
| Prefix sums | Their remainders modulo the array length |
| Students | Their birth months |

For example, among `13` students, at least two share a birth month because there are only `12` possible months.

The generalized form says that placing `M` objects into `K` categories, where `K > 0`, forces at least one category to contain:

$$
\left\lceil\frac{M}{K}\right\rceil
$$

objects. Our main application needs only the case `M = K + 1`.

### How Do We Use It in a Problem?

Identify three things:

1. **Objects:** What are we counting?
2. **Categories:** How many different states can these objects have?
3. **Meaning of a repetition:** What useful answer follows when two objects share a category?

The third step is essential. A collision only helps if we can translate it into a valid solution.

Although this lesson appears in the Greedy section, its central tool is an **existence proof using prefix sums and remainders**. We do not need a locally optimal choice or an exchange argument here.

---

## 2. Problem 1: Find a Subset with Sum Divisible by N

We are given an array of `N` integers:

$$
A=[a_0,a_1,\ldots,a_{N-1}].
$$

Find a **nonempty subset of array positions** whose selected values have a sum divisible by `N`:

$$
\left(\sum_{i\in S}a_i\right)\bmod N=0,\qquad S\ne\varnothing.
$$

Each position may be selected at most once. Equal values at different positions are separate choices. Any valid subset is acceptable; we are not minimizing its size or listing all subsets.

The lecture gives two versions of this same question:

| Version | Array length | Element bound shown |
| --- | --- | --- |
| Version 1 | $1\le N\le20$ | $a_i\le10^9$ |
| Version 2 | $1\le N\le10^5$ | $a_i\le10^9$ |

The screenshots specify upper bounds but do not show a lower bound for the elements. For the implementations, use the working bound $-10^9\le a_i\le10^9$. The proof works for arbitrary integers, including zero and negative values.

For this lesson, use the following output convention:

- Print the number of selected positions.
- Print their **1-based indices** on the next line.
- Print `-1` if no valid nonempty subset exists.

We will soon prove that the last case cannot occur under this exact problem statement.

### The Lecture Example

For:

```text
N = 5
A = [1, 2, 3, 4, 5]
```

some valid selections of values are:

- `{2, 3}`, with sum `5`.
- `{1, 2, 3, 4}`, with sum `10`.
- `{5}`, with sum `5`.

All three sums are divisible by `5`.

The empty subset also has sum zero, but it is excluded. Otherwise, the problem would have a trivial answer for every input without selecting anything.

## 3. Version 1: Enumerate All Nonempty Subsets

When `N <= 20`, the first natural solution is brute force.

For each position, we have two choices:

```text
Take the element.
Do not take the element.
```

This gives `2^N` subsets, including the empty subset. At `N = 20`:

$$
2^{20}=1,048,576.
$$

That is roughly one million candidates, small enough for a straightforward enumeration under typical time limits.

### Representing a Subset with a Bitmask

Use an `N`-bit mask. Bit `i` tells us whether position `i` is selected.

For three positions:

| Mask, written as bits `2 1 0` | Selected zero-based positions |
| --- | --- |
| `000` | None; skip this mask |
| `001` | `{0}` |
| `010` | `{1}` |
| `011` | `{0, 1}` |
| `100` | `{2}` |
| `101` | `{0, 2}` |
| `110` | `{1, 2}` |
| `111` | `{0, 1, 2}` |

Enumerate masks from `1` through `(1 << N) - 1`. For each mask, calculate the selected sum and test divisibility by `N`.

The same search can be written recursively with a take/do-not-take decision at every level. In that version, carry the current sum and whether at least one position has been selected.

### C++ Implementation: Small Constraints

**Input:** `N`, followed by `N` integers. This program is for `1 <= N <= 20`.

**Output:** the subset size and its 1-based indices, or `-1` if none is found.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    int n;
    cin >> n;
    vector<long long> a(n);
    for (long long& value : a) cin >> value;

    for (int mask = 1; mask < (1 << n); ++mask) {
        long long sum = 0;
        for (int i = 0; i < n; ++i) {
            if (mask & (1 << i)) sum += a[i];
        }

        if (sum % n == 0) {
            vector<int> indices;
            for (int i = 0; i < n; ++i) {
                if (mask & (1 << i)) indices.push_back(i + 1);
            }

            cout << indices.size() << '\n';
            for (int index : indices) cout << index << ' ';
            cout << '\n';
            return 0;
        }
    }

    cout << -1 << '\n';
}
```

For the lecture example, this enumeration finds positions `2 3`, whose values sum to `5`.

**Complexity of this enumeration:** $O(N2^N)$ time as a general upper bound, and $O(N)$ storage including the input and returned indices. Carrying the sum through a recursive search reduces the enumeration work to $O(2^N)$, with $O(N)$ recursion depth.

Use `long long` for sums: even `20` values of magnitude `10^9` can exceed the range of a 32-bit signed integer.

> **CP Insight:** A small constraint such as `N <= 20` suggests subset enumeration, but it does not prove that enumeration is necessary. First use it to understand the choices; then look for a stronger property of the problem.

## 4. Version 2: Change What We Search For

At `N <= 10^5`, enumerating all subsets is not a scalable approach. We need a mathematical observation.

Start with the relationship between two kinds of selections:

| Selection | Must positions be consecutive? |
| --- | --- |
| Subset of positions | No |
| Subarray | Yes |

Every nonempty subarray is also a valid nonempty subset of positions.

Therefore, if we can always find a subarray whose sum is divisible by `N`, it will solve the original subset question too.

This is a restriction of the search space, so it needs justification. We cannot assume that a solution to an arbitrary subset problem must be contiguous. Here, we will **prove that a valid contiguous solution always exists**.

We now study the second question from the lecture, then use its answer to finish Version 2 of Problem 1.

---

## 5. Problem 2: Find a Subarray with Sum Divisible by N

Given the same array of length `N`, find a nonempty interval `[L, R]` such that:

$$
\left(a_L+a_{L+1}+\cdots+a_R\right)\bmod N=0.
$$

Use `0 <= L <= R < N` internally. Returned endpoints in the code below are zero-based and inclusive; printed indices will be converted to one-based where needed.

We will solve three tasks:

1. Find one valid subarray.
2. Count all valid subarrays.
3. Enumerate all valid subarray endpoints.

All three use the same observation about prefix remainders, but they store different information.

## 6. Prefix Sums Turn a Range into a Difference

Define:

$$
P_{-1}=0,\qquad P_i=a_0+a_1+\cdots+a_i\quad(0\le i<N).
$$

`P[-1]` is the sum before reading any elements. It is a mathematical convention; we never access an actual vector at index `-1`.

For prefix positions `j < i`:

$$
P_i-P_j=a_{j+1}+a_{j+2}+\cdots+a_i.
$$

Thus the difference represents the nonempty subarray:

$$
[j+1,i].
$$

We want:

$$
(P_i-P_j)\bmod N=0.
$$

This happens exactly when the two prefix sums have the same remainder modulo `N`:

$$
\boxed{P_i\equiv P_j\pmod N.}
$$

To see why, write:

$$
P_i=q_iN+r,\qquad P_j=q_jN+r.
$$

Subtracting cancels the common remainder:

$$
P_i-P_j=(q_i-q_j)N.
$$

So our search becomes:

> Find two different prefix positions with the same remainder modulo `N`.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/043b0a8f-c93a-4815-bfd2-b94a6e724999.png" alt="For A = [2, 3, 1, 2, 1, 3] modulo 6, P[0] = 2 and P[3] = 8 both have remainder 2. Subtracting the first prefix from the second leaves zero-based interval [1, 3], containing 3, 1, and 2 with sum 6." style="max-width: 100%; height: auto;" identifier="az-img-upload">

## 7. Why an Answer Must Exist

There are `N + 1` prefix sums when we include the empty prefix:

$$
P_{-1},P_0,P_1,\ldots,P_{N-1}.
$$

But there are only `N` possible normalized remainders modulo `N`:

$$
0,1,2,\ldots,N-1.
$$

Now apply the pigeonhole principle:

| Part of the proof | What it represents |
| --- | --- |
| Pigeons | The `N + 1` prefix positions |
| Holes | The `N` possible remainders |
| Two pigeons in one hole | Two prefix sums with the same remainder |
| Result of the collision | A nonempty subarray with sum divisible by `N` |

Two distinct prefix positions must share a remainder. Put the earlier position first, so `j < i`. Their difference gives the valid subarray `[j + 1, i]`.

Therefore:

$$
\boxed{\text{Every array of }N\ge1\text{ integers has a nonempty subarray with sum divisible by }N.}
$$

Since that subarray is also a subset, **Problem 1 always has an answer in both constraint versions**.

If the task asks only whether such a subset or subarray exists, the answer is always `YES` under these assumptions. Finding its positions still requires an algorithm. Reading a supplied array also takes $O(N)$ time even when the existence decision is immediate.

### Why Include the Empty Prefix?

There are only `N` nonempty prefixes. Placing `N` objects into `N` categories does not force a collision.

For example, for `A = [1, 1, 1]`, the nonempty prefix remainders modulo `3` are:

```text
1, 2, 0
```

They are all different. The final remainder `0` matches the **empty prefix**, revealing the whole array as a valid subarray.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/a97f0040-ef55-4a9f-828f-7370cd0bb931.png" alt="For A = [1, 1, 1] modulo 3, prefix positions -1, 0, 1, and 2 have sums 0, 1, 2, and 3 and remainders 0, 1, 2, and 0. The empty prefix at -1 matches the final prefix at 2, producing the whole array [0, 2]." style="max-width: 100%; height: auto;" identifier="az-img-upload">

An equivalent proof is: either a nonempty prefix has remainder zero, or all `N` nonempty prefixes occupy only the `N - 1` nonzero remainder categories, forcing a repetition. Including the empty prefix combines both cases into one rule.

> **Interview Insight:** State both counts explicitly: `N + 1` prefix positions and `N` remainders. Then explain why two equal remainders produce a nonempty interval. “By pigeonhole principle” alone leaves the main reasoning unstated.

## 8. Dry Run: The Lecture Array

Consider the array shown later in the lecture:

```text
N = 6
A = [2, 3, 1, 2, 1, 3]
```

Its prefix sums and remainders are:

| Prefix position | Added value | Prefix sum | Remainder modulo 6 |
| --- | --- | --- | --- |
| `-1` | Empty prefix | 0 | 0 |
| `0` | 2 | 2 | 2 |
| `1` | 3 | 5 | 5 |
| `2` | 1 | 6 | 0 |
| `3` | 2 | 8 | 2 |
| `4` | 1 | 9 | 3 |
| `5` | 3 | 12 | 0 |

At index `2`, remainder `0` repeats. Its earlier occurrence was at prefix position `-1`, so the valid interval is:

$$
[-1+1,2]=[0,2].
$$

The values are `[2, 3, 1]`, whose sum is `6`.

If we continue scanning, other collisions appear:

- Prefix positions `0` and `3` both have remainder `2`, giving `[1, 3]` with sum `3 + 1 + 2 = 6`.
- Prefix positions `2` and `5` both have remainder `0`, giving `[3, 5]` with sum `2 + 1 + 3 = 6`.
- Prefix positions `-1` and `5` both have remainder `0`, giving `[0, 5]` with sum `12`.

There are exactly **four** valid subarrays in this example. The different tasks determine whether we stop at the first one, count all four, or output all four intervals.

## 9. Find One Answer in O(N)

Maintain `first[r]`, an earlier prefix position with remainder `r`.

Initialize:

```text
first[r] = -2 for every remainder r   // Not seen yet.
first[0] = -1                        // Empty prefix.
```

The sentinel `-2` is deliberately different from `-1`, because `-1` is a valid stored prefix position.

At each index `i`:

1. Update the running prefix remainder.
2. If it has appeared at position `j`, return `[j + 1, i]`.
3. Otherwise, record `i` as its first occurrence.

Check for an earlier occurrence **before storing the current index**. Matching the current prefix with itself would produce an empty interval.

### C++ Implementation: Large Constraints

The program below solves **Version 2 of the subset problem** by finding one valid subarray and printing all its positions. It also works for Version 1.

**Input:** `N`, followed by `N` integers, with `1 <= N <= 10^5`.

**Output:** the number of selected positions, followed by their 1-based indices.

```cpp
#include <iostream>
#include <utility>
#include <vector>
using namespace std;

// Returns zero-based inclusive endpoints. Requires a nonempty array.
pair<int, int> findDivisibleSubarray(const vector<long long>& a) {
    int n = static_cast<int>(a.size());
    vector<int> first(n, -2);
    first[0] = -1;

    long long remainder = 0;
    for (int i = 0; i < n; ++i) {
        remainder = (remainder + a[i]) % n;
        if (remainder < 0) remainder += n;
        int r = static_cast<int>(remainder);

        if (first[r] != -2) {
            return {first[r] + 1, i};
        }
        first[r] = i;
    }

    return {-1, -1};  // Unreachable for a nonempty array, modulo its length.
}

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    int n;
    cin >> n;
    vector<long long> a(n);
    for (long long& value : a) cin >> value;

    auto [left, right] = findDivisibleSubarray(a);
    if (left == -1) {
        cout << -1 << '\n';
        return 0;
    }

    cout << right - left + 1 << '\n';
    for (int i = left; i <= right; ++i) cout << i + 1 << ' ';
    cout << '\n';
}
```

Example input:

```text
6
2 3 1 2 1 3
```

Output:

```text
3
1 2 3
```

For the subarray question alone, print `left + 1` and `right + 1` instead of listing every selected position.

### Correctness

Before processing index `i`, every stored position belongs to an earlier prefix, and `first[0] = -1` represents the empty prefix. When we find a stored position `j` with the current remainder, the equal-remainder identity proves that `[j + 1, i]` has sum divisible by `N`. Because `j < i`, the interval is nonempty.

If no collision has occurred yet, storing the current position preserves this property for the next iteration. The pigeonhole proof guarantees a collision by the time we process all `N` elements.

Thus the function returns a valid subarray, and its positions also form a valid subset for Problem 1.

**Complexity:** $O(N)$ time and $O(N)$ auxiliary space. Printing at most `N` indices does not change the time bound.

### Connecting the Code to the Board

The lecture uses a map with `mp[0] = -1`. That is the same empty-prefix initialization.

In actual C++, a map lookup must be checked as:

```cpp
auto it = mp.find(remainder);
if (it != mp.end()) {
    // A previous prefix exists at it->second.
}
```

`if (mp.find(remainder))` is not valid C++, and `if (mp[remainder])` is not a membership test: index `0` is a legitimate stored value, and `operator[]` inserts missing keys.

The lookup key must be the **prefix remainder**, not the raw prefix sum. The board's `p[i]` shorthand should be read as an already reduced prefix in these lookup snippets.

Here, remainders lie in `[0, N - 1]`, so a vector provides direct indexing. A `map` implementation would take $O(N\log N)$ time; an `unordered_map` gives expected $O(N)$ time but does not guarantee constant-time operations in the worst case.

---

## 10. Problem 3: Count All Divisible-Sum Subarrays

Now return the **number of nonempty subarrays** whose sum is divisible by `N`.

Storing one previous index is insufficient. If the current remainder has appeared at three earlier prefix positions, all three produce different valid subarrays ending at the current index.

Maintain:

```text
frequency[r] = number of earlier prefixes with remainder r
```

Initially:

```cpp
frequency[0] = 1;
```

This counts the empty prefix once. It differs from `first[0] = -1` because this table stores **counts**, not indices.

For each current remainder `r`:

```cpp
answer += frequency[r];
++frequency[r];
```

Every earlier matching prefix contributes one new valid subarray ending here. Add its frequency before incrementing; otherwise, we would count the current prefix paired with itself.

### Counting the Lecture Example

For `A = [2, 3, 1, 2, 1, 3]`, initialize `frequency[0] = 1`:

| Index | Current remainder | Earlier matching prefixes | Answer after adding |
| --- | --- | --- | --- |
| 0 | 2 | 0 | 0 |
| 1 | 5 | 0 | 0 |
| 2 | 0 | 1 | 1 |
| 3 | 2 | 1 | 2 |
| 4 | 3 | 0 | 2 |
| 5 | 0 | 2 | 4 |

At the last index, the two earlier zero remainders are at positions `-1` and `2`. They generate `[0, 5]` and `[3, 5]` respectively.

### C++ Implementation: Count

**Input:** `N`, followed by `N` integers.

**Output:** the number of valid nonempty subarrays.

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    int n;
    cin >> n;
    vector<long long> frequency(n, 0);
    frequency[0] = 1;

    long long remainder = 0;
    long long answer = 0;

    for (int i = 0; i < n; ++i) {
        long long value;
        cin >> value;
        remainder = (remainder + value) % n;
        if (remainder < 0) remainder += n;
        int r = static_cast<int>(remainder);

        answer += frequency[r];
        ++frequency[r];
    }

    cout << answer << '\n';
}
```

For the lecture example, the output is `4`.

**Correctness:** every valid subarray corresponds to one pair of equal prefix remainders. The algorithm counts that pair exactly once, when it processes the later prefix. Conversely, every pair it counts defines a nonempty divisible-sum subarray.

**Complexity:** $O(N)$ time and $O(N)$ auxiliary space. The input can be processed as it is read; storing the entire array is unnecessary.

### Another View: Choose Two Prefixes from Each Remainder Group

After collecting all `N + 1` prefix remainders, let `c[r]` be the size of group `r`. Any two distinct prefix positions in the same group produce one valid interval after ordering the positions.

Therefore:

$$
\boxed{\text{answer}=\sum_{r=0}^{N-1}\binom{c[r]}{2}
=\sum_{r=0}^{N-1}\frac{c[r](c[r]-1)}{2}.}
$$

For the lecture example, remainder `0` occurs three times and remainder `2` occurs twice. All other groups have at most one prefix:

$$
\text{answer}=\binom32+\binom22=3+1=4.
$$

The online update computes the same quantity incrementally: a group of size `c` contributes `0 + 1 + ... + (c - 1)`.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/df1632c0-b1ee-483c-8a89-05bdb85e0031.png" alt="The seven prefix positions for A = [2, 3, 1, 2, 1, 3] are grouped by remainder modulo 6. Remainder 0 contains positions -1, 2, and 5, giving three pairs; remainder 2 contains positions 0 and 3, giving one pair. Remainders 3 and 5 contain one position each, and the other groups are empty. The four pairs correspond to four valid subarrays." style="max-width: 100%; height: auto;" identifier="az-img-upload">

> **CP Insight: The Answer Needs 64 Bits.** If every value is divisible by `N`, every subarray is valid. The count is $N(N+1)/2$, which equals `5,000,050,000` for `N = 100000` and exceeds a 32-bit signed integer. Use `long long`, and write `1LL * n * (n + 1) / 2` when evaluating that formula.

## 11. Problem 4: Enumerate All Valid Subarrays

To output every valid interval, keep **all earlier prefix positions** for each remainder:

```text
positions[r] = list of previous prefix positions with remainder r
```

Initialize:

```cpp
positions[0].push_back(-1);
```

When the current remainder is `r`, each stored position `j` gives the interval `[j + 1, i]`. After outputting those intervals, append `i` to the list.

The following C++ function prints **zero-based inclusive endpoints**. It requires a nonempty array and uses the same element bounds as the earlier programs.

```cpp
#include <iostream>
#include <vector>
using namespace std;

long long printAllDivisibleSubarrays(const vector<long long>& a) {
    int n = static_cast<int>(a.size());
    vector<vector<int>> positions(n);
    positions[0].push_back(-1);

    long long remainder = 0;
    long long count = 0;

    for (int i = 0; i < n; ++i) {
        remainder = (remainder + a[i]) % n;
        if (remainder < 0) remainder += n;
        int r = static_cast<int>(remainder);

        for (int j : positions[r]) {
            cout << j + 1 << ' ' << i << '\n';
        }
        count += static_cast<long long>(positions[r].size());
        positions[r].push_back(i);
    }

    return count;
}
```

For `A = [2, 3, 1, 2, 1, 3]`, it prints:

```text
0 2
1 3
0 5
3 5
```

The returned count is `4`. For one-based endpoints, print `j + 2` and `i + 1` instead.

### Output Size Determines the Running Time

Let `Z` be the number of valid subarrays.

- Updating the prefix remainder and storing each position takes $O(N)$ total time.
- Printing all endpoint pairs takes $O(Z)$ time.
- The lists store only `N + 1` prefix positions in total, so auxiliary space is $O(N)$ when output is streamed.

Thus the complexity is:

$$
\boxed{O(N+Z)\text{ time and }O(N)\text{ auxiliary space}.}
$$

In the worst case, $Z=N(N+1)/2$, so enumeration takes $O(N^2)$ time. That is unavoidable when all those intervals must actually be printed. Storing the output would additionally require $O(Z)$ space.

Printing every **element** of every valid subarray can be even more expensive: the total output length may be $\Theta(N^3)$. Endpoint enumeration avoids copying the subarrays.

> **Interview Insight:** Finding one answer, counting answers, and listing answers are different tasks. A linear-time counting algorithm does not imply that a quadratic number of answers can be printed in linear time.

---

## 12. What If the Divisor Is K Instead of N?

The equal-remainder identity works for any positive divisor `K`:

$$
P_i\equiv P_j\pmod K
\iff K\mid(P_i-P_j).
$$

The same finding, counting, and enumeration algorithms work after taking remainders modulo `K` and storing information for those remainders.

However, **existence is guaranteed only when the number of prefixes exceeds the number of remainder categories**:

$$
N+1>K\iff N\ge K.
$$

If `N >= K`, a valid nonempty subarray must exist. If `N < K`, it may or may not exist. For example:

```text
A = [1, 1], K = 3
```

The nonempty subarray sums are `1`, `1`, and `2`, so none is divisible by `3`.

The condition `N >= K` guarantees existence for every input; it is not necessary for a particular input. For `A = [3]` and `K = 3`, a valid subarray exists even though `N < K`.

With vectors of size `K`, initialization and scanning take $O(N+K)$ time and $O(K)$ space for finding or counting. If `K` is very large, store only encountered remainders in a map or hash table instead.

### Do Not Confuse Subset and Subarray Counting

The prefix method counts consecutive intervals. It does not count arbitrary subsets.

For example:

```text
A = [1, 1, 2], K = 3
```

There are two subsets of positions with divisible sum: choose the `2` together with either `1`. Only one of those selections is contiguous: the last two positions.

For the original divisor `N`, finding a subarray is enough to return **one subset**, because existence is guaranteed. Counting all subsets or finding a minimum-size subset requires additional reasoning and is not solved by counting prefix collisions.

## 13. Implementation Details and Common Mistakes

### Normalize Negative Remainders

In C++, a negative dividend can produce a negative remainder. For example:

```cpp
-1 % 5  // -1
```

To use remainders as vector indices, normalize them to `[0, K - 1]`:

```cpp
remainder %= k;
if (remainder < 0) remainder += k;
```

The earlier programs do this after every update. Their `long long` addition is safe under the stated element bounds. If a different problem permits values near the 64-bit limits, reduce each new value before adding or use a wider intermediate type.

### Store the Information the Task Needs

| Task | Information stored per remainder | Empty-prefix initialization |
| --- | --- | --- |
| Find one subarray | One earlier prefix index | `first[0] = -1` |
| Count all subarrays | Number of earlier prefixes | `frequency[0] = 1` |
| Enumerate all subarrays | List of earlier prefix indices | `positions[0] = {-1}` |

Other frequent mistakes:

| Mistake | Why it fails / correction |
| --- | --- |
| Including the empty subset as an answer | The problem requires at least one selected position. |
| Forgetting the empty prefix | Misses intervals starting at index `0` and loses the `N + 1` versus `N` proof. |
| Inserting the current prefix before checking | Allows matching a prefix with itself, creating an empty interval. |
| Looking up raw prefix sums | Equal sums detect zero-sum intervals; equal remainders detect all sums divisible by the divisor. |
| Returning `[j, i]` for equal prefixes at `j` and `i` | `P[j]` already includes `a[j]`; the interval starts at `j + 1`. |
| Using `-1` for both unseen and the empty prefix | The two states must remain distinguishable. |
| Treating a stored index of `0` as false | Zero is a valid index; use a sentinel or an explicit membership check. |
| Counting pairs of arbitrary subset sums | Subtracting two subsets can introduce negative coefficients; it need not produce a subset of the original array. Prefixes are nested, so their difference is a valid subarray. |
| Claiming that listing every interval is always linear | The number of required output pairs can be quadratic. |
| Sorting the array before solving the subarray question | Changes which positions are consecutive. Preserve the given order. |

## 14. Interview and Competitive Programming Insights

**A proof can shrink the search space.** Problem 1 allows arbitrary subsets, but a theorem guarantees that searching only consecutive intervals is enough to find one answer. Explain that guarantee before replacing the original search.

**Count categories before considering expensive state spaces.** A prefix sum may have a large magnitude, but modulo `N` it belongs to only `N` categories. Those categories are the useful states for divisibility.

**The first collision gives some answer, not necessarily the shortest one.** For `[1, 1, 2, 4]` with divisor `4`, the first repeated prefix remainder appears at index `2` and returns `[1, 1, 2]`. The final single element `[4]` is a shorter valid answer. If asked for the shortest interval, scan the entire array and keep the latest earlier index for each remainder; if asked for the longest, keep the earliest. Compare candidate lengths at every step.

**Target remainder problems use a related lookup.** To count subarrays with sum congruent to `T` modulo `K`, normalize `T` and search for earlier remainder `(current - T + K) % K`. Equal remainders are the special case `T = 0`. The existence guarantee proved here is specifically for remainder zero, not every target remainder.

**The original guarantee depends on the requested output.** A valid nonempty interval always exists when the divisor equals the array length. A proper interval, a fixed-length interval, or a subset of a prescribed size need not exist. Additional restrictions require a new proof.

## 15. Edge Cases and Practice Check

Useful boundary cases:

| Input or condition | Expected behavior |
| --- | --- |
| `N = 1` | The single element is divisible by `1`; one valid subarray. |
| All elements are zero | Every subarray is valid; count `N(N + 1) / 2`. |
| A prefix sum is divisible by `N` | Its remainder matches the empty prefix and returns an interval starting at `0`. |
| Equal remainder appears at adjacent prefix positions | The intervening single element is a valid subarray. |
| Negative elements | The same proof works; normalize remainders in code. |
| Repeated values | Count intervals by positions, even if their value sequences are identical. |

Try these questions before reading the answers:

1. What are the pigeons and holes in the divisibility proof?
2. For `A = [2, 3, 1, 2, 1, 3]`, which interval is found at the first repeated remainder?
3. How many valid subarrays does that array have modulo `6`?
4. Why do the finding and counting versions initialize remainder zero with `-1` and `1` respectively?
5. For `A = [1, 1, 1, 1]`, how many subarrays have sum divisible by `4`?
6. For `A = [-1, 2, 2]`, what interval is found first modulo `3`?
7. Does an array of length `3` always contain a nonempty subarray with sum divisible by `5`?
8. Can the prefix-frequency algorithm count all arbitrary subsets with divisible sum?

**Answers:**

1. The `N + 1` prefix positions, including the empty prefix, are the pigeons. Their `N` possible remainders are the holes.
2. Zero-based interval `[0, 2]`, containing `[2, 3, 1]` with sum `6`.
3. Four: `[0, 2]`, `[1, 3]`, `[0, 5]`, and `[3, 5]`.
4. The first table stores the empty prefix's position. The second stores the number of empty prefixes, which is one.
5. One: the entire array. Its prefix remainders are `0, 1, 2, 3, 0` including the empty prefix.
6. `[0, 2]`, with sum `3`. The normalized remainders after each element are `2, 1, 0`.
7. No. `[1, 1, 1]` is a counterexample. There are only four prefixes and five remainder categories, so repetition is not forced.
8. No. It counts subarrays. It can provide one valid subset in the original problem because every subarray is a subset of positions.

## Quick Recap

- More objects than categories forces a repeated category.
- An array of length `N` has `N + 1` prefix sums when the empty prefix is included.
- There are only `N` possible remainders modulo `N`.
- Equal prefix remainders at positions `j < i` give the valid nonempty interval `[j + 1, i]`.
- This proves that the original subset problem always has an answer, for both `N <= 20` and `N <= 10^5`.
- Store one index to find an answer, frequencies to count answers, and lists of indices to enumerate answers.
- Finding and counting take $O(N)$ time; enumerating `Z` endpoint pairs takes $O(N + Z)$ time.

</READING_WIDGET>

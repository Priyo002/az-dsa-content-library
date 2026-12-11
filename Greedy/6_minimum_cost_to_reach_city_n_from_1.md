<VIDEO_WIDGET>

<VIDEO_ID></VIDEO_ID>

</VIDEO_WIDGET>

<READING_WIDGET>

# Minimum Cost to Reach City N from City 1

> *Every road consumes a fixed amount of fuel, but the price of that fuel depends on where we buy it. A cheap petrol pump can help us pay less for several roads ahead. The greedy decision is how much fuel to carry before moving on—and the tank capacity determines how far a cheap price can help us.*

## 1. Problem Statement

There are `N` cities arranged along a fixed route:

```text
City 1 --D₁-- City 2 --D₂-- City 3 -- ... --Dₙ₋₁-- City N
```

- The distance from city `i` to city `i + 1` is $D_i$ kilometres.
- City `i` has a petrol pump selling fuel at $P_i$ units of money per litre.
- The car consumes **one litre per kilometre**.

Start at city `1` with an **empty tank** and travel forward along this route to city `N`. At each city, you may buy any nonnegative amount of fuel that fits in the tank. Each pump has unlimited supply. Fuel has no carrying cost, and unused fuel has no resale value. All distances and prices are known before the journey begins.

Find the **minimum total fuel cost** needed to reach city `N` in each of these two versions:

1. **Unlimited capacity:** the tank can hold any amount of fuel.
2. **Limited capacity:** the tank can hold at most `C` litres at any time. Return `-1` if the journey is impossible.

The source specifies $N\le10^5$ and both capacity versions, but leaves the initial fuel, remaining numeric bounds, and input/output format unspecified. For this lesson, we make the empty initial tank and forward travel explicit and use these working bounds:

- $1\le N\le10^5$.
- $1\le C\le10^9$ in the limited-capacity version.
- $1\le D_i,P_i\le10^6$; distances, prices, and capacity are integers.

There are `N` prices and `N - 1` distances. The price at city `N` never affects the answer because no fuel is needed after arrival. With integer distances and capacity, the algorithm below buys integer amounts; allowing fractional litres would not improve its result.

### Two Closely Related Versions

The supplied lecture image labels roads with distances and cities with per-litre prices. The highlighted third road focuses on which earlier pump can supply its fuel. Its calculation charges each road at the **minimum price among the cities visited so far**.

That formula is correct when tank capacity does not restrict our purchases—for example, when:

$$
C\ge\sum_{i=1}^{N-1}D_i.
$$

An arbitrary finite capacity can prevent us from carrying enough cheap fuel. We will first derive the image's prefix-minimum idea for Version 1, then extend the reasoning to solve Version 2.

## 2. Fix the Fuel Requirement Before Choosing Where to Buy

The route is fixed. We must traverse every road exactly once, so total fuel consumption is:

$$
\sum_{i=1}^{N-1}D_i.
$$

We cannot reduce this consumption by changing our purchases. We can only reduce the price paid for the litres we consume.

The first natural strategy is to buy exactly enough at every city for the next road. Its cost is:

$$
\sum_{i=1}^{N-1}D_iP_i.
$$

This is feasible when every road fits within the tank's range, but it may be expensive. If city `1` sells fuel for `2` per litre and city `2` sells it for `9`, carrying extra fuel from city `1` can avoid a purchase at city `2`.

The useful question is therefore:

> Which future fuel purchases should we move to the current city because its price is better?

## 3. Version 1: Cheapest Price Seen So Far

For now, assume the tank can hold enough fuel for the entire journey.

Consider road `i`, from city `i` to city `i + 1`. Its fuel must have been bought at one of:

$$
1,2,\ldots,i.
$$

We cannot use a cheaper pump ahead before reaching it. Among the available cities, the cheapest price is:

$$
M_i=\min(P_1,P_2,\ldots,P_i).
$$

Road `i` consumes $D_i$ litres, so its fuel must cost at least $D_iM_i$. Adding these lower bounds gives:

$$
\boxed{\text{minimum cost}=\sum_{i=1}^{N-1}D_i\min_{1\le j\le i}P_j}
$$

when capacity does not restrict purchases.

For the third road highlighted in the image, the contribution is:

$$
D_3\min(P_1,P_2,P_3).
$$

The minimum includes **the current city's price**. The fuel for road `3` may be bought at city `3` before departing.

For example, if $P_1<P_2$ and $P_1<P_3$, we can carry fuel from city `1` for this road. If $P_3$ is smaller than both earlier prices, buy its fuel at city `3` instead. The road's distance fixes how many litres we need; the prefix minimum fixes the best price for those litres.

### Why Can We Achieve This Lower Bound?

Assign the fuel for each road to a cheapest city in its prefix. Buy those assigned litres when we visit that city and carry them forward until needed.

Every assigned purchase occurs before its fuel is consumed. If the tank can hold the entire journey's fuel, all these purchases fit. Therefore, every road can attain its individual lower bound simultaneously.

An equivalent purchasing rule is:

- At the current cheapest city, buy enough to reach the next city with a strictly lower price.
- At that cheaper city, start buying there instead.
- If no cheaper city remains, buy enough to finish the journey.

### Exchange Argument

Suppose some fuel is bought at city `i`, although an earlier city `j` has $P_j<P_i$. Move that purchase to city `j` and carry the fuel until it is needed.

Without a binding capacity limit, this remains feasible and reduces the cost by:

$$
\text{litres moved}\cdot(P_i-P_j).
$$

Repeatedly removing such expensive purchases gives the prefix-minimum solution. The feasibility of carrying the moved fuel is an essential part of the proof.

## 4. Dry Run: Prefix Minimum

Consider:

```text
Prices:     [5, 8, 3, 6, 2]
Distances:  [4, 3, 5, 2]
```

Assume sufficient tank capacity.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/493ea827-abef-4fe5-9ac7-55c854b6b236.png" alt="Five cities with prices 5, 8, 3, 6, and 2 and road lengths 4, 3, 5, and 2 kilometres. Buying 7 litres at city 1 and 7 at city 3 pays prefix-minimum prices of 5, 5, 3, and 3 for the roads, for a total cost of 56." style="max-width: 100%; height: auto;" identifier="az-img-upload">

| Road | Distance | Cheapest price available before departure | Contribution |
| --- | --- | --- | --- |
| `1 -> 2` | 4 | 5 | 20 |
| `2 -> 3` | 3 | 5 | 15 |
| `3 -> 4` | 5 | 3 | 15 |
| `4 -> 5` | 2 | 3 | 6 |
| **Total** | **14** | | **56** |

A purchasing plan that realizes this cost is:

1. Buy `7` litres at city `1`, paying `35`, to reach city `3`.
2. Buy `7` litres at city `3`, paying `21`, to reach city `5`.

City `5` has the lowest price, but that price cannot help us reach city `5`.

This particular plan needs capacity only `7`, even though the route length is `14`. Having capacity at least the whole route length is a **sufficient** condition for the formula, not a necessary condition on every instance.

### C++ Implementation: Unlimited Capacity

Here, `price[i]` is the price at zero-indexed city `i`, and `distance[i]` is the road leaving it.

**Input:** `N`, followed by `N` prices and then `N - 1` distances. For `N = 1`, no distances follow.

**Output:** the minimum total fuel cost.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

long long minimumCostWithoutCapacityLimit(
    const vector<long long>& price,
    const vector<long long>& distance
) {
    long long cheapest = price[0];
    long long cost = 0;

    for (int i = 0; i < static_cast<int>(distance.size()); ++i) {
        cheapest = min(cheapest, price[i]);
        cost += distance[i] * cheapest;
    }

    return cost;
}

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    int N;
    cin >> N;

    vector<long long> price(N), distance(N - 1);
    for (long long& p : price) cin >> p;
    for (long long& d : distance) cin >> d;

    cout << minimumCostWithoutCapacityLimit(price, distance) << '\n';
}
```

Update `cheapest` **before** charging the outgoing road. For `N = 1`, the distance array is empty and the answer is zero.

After processing road `i`, `cheapest` is the minimum price from city `0` through city `i`, and `cost` is the sum of the optimal contributions for all processed roads. This loop invariant directly matches the formula.

Example input:

```text
5
5 8 3 6 2
4 3 5 2
```

Output:

```text
56
```

**Complexity:** $O(N)$ time and $O(1)$ auxiliary space for the function, excluding the input arrays. The complete program stores those arrays in $O(N)$ space. This is a cost calculation; it does not mean we can physically buy fuel from an earlier city after leaving it.

## 5. Version 2: Why a Finite Tank Changes the Answer

Consider:

```text
N = 3, C = 5
Prices:     [1, 10, 7]
Distances:  [4, 4]
```

The prefix-minimum formula would give:

$$
4\cdot1+4\cdot1=8.
$$

But city `1` can supply at most `5` litres before we leave. After driving `4` kilometres, only `1` litre remains at city `2`. We must buy another `3` litres there.

The true minimum is:

$$
5\cdot1+3\cdot10=\boxed{35}.
$$

All roads are individually reachable, yet the unrestricted answer is unattainable.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/8bdca37e-ac93-4328-b46d-6cf38d253023.png" alt="With capacity 5 litres, buy 5 at city 1 for price 1 per litre. After the first 4-kilometre road, arrive at city 2 with 1 litre and buy 3 more at price 10. Travel the final 4 kilometres and arrive empty. Total cost is 35." style="max-width: 100%; height: auto;" identifier="az-img-upload">

> **Interview Insight:** Before using a prefix minimum, check whether an earlier purchase can actually be carried to where it is needed. Capacity couples the decisions for different roads; they can no longer be optimized independently.

### Feasibility Comes First

If any road has $D_i>C$, the journey is impossible. There is no pump between its endpoints, and a full tank cannot cover that road.

Conversely, if every $D_i\le C$, the journey is feasible: at every city, we can buy enough to cross the next road. Optimizing cost is a separate question.

For `N = 1`, we are already at the destination, so the answer is `0`.

## 6. The Capacity-Limited Greedy Rule

Suppose we are at city `i` with `fuel` litres remaining. Look ahead for the **first city with a strictly lower fuel price**.

There are two cases.

### Case A: A Cheaper City Is Reachable on One Full Tank

Let `j` be the first cheaper city, and let `distanceToJ` be the route distance from `i` to `j`. If:

$$
\text{distanceToJ}\le C,
$$

we want enough fuel to reach `j`:

$$
\text{targetFuel}=\text{distanceToJ}.
$$

Buy only:

$$
\boxed{\text{buy}=\max(0,\text{targetFuel}-\text{fuel}).}
$$

Every intermediate city has price at least $P_i$, so buying the needed fuel here is no more expensive. Once we reach `j`, further fuel is cheaper there.

If we already have more than `targetFuel`, buy nothing and keep the existing fuel. The rule never discards fuel or sells it back.

### Case B: No Cheaper City Is Reachable on One Full Tank

Every pump within the current tank's range is at least as expensive as the current pump. Buy as much useful fuel here as possible:

$$
\boxed{\text{targetFuel}=\min(C,\text{distance to destination}).}
$$

Again, buy only the difference between this target and the fuel already present.

Usually this fills the tank. Near the destination, it buys only enough to finish, since leftover fuel has no value.

For example, suppose we arrive at an intermediate city with `2` litres and the first cheaper pump is `7` kilometres away. With capacity `8`, target `7` litres and buy `5`. With capacity `6`, that cheaper pump is beyond one tank's range, so target `6` litres and buy `4`, assuming the route is feasible. The road distances, rather than the city indices, determine reachability.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/c1ffd7b1-a832-400e-9e19-d2d64f8b1338.png" alt="Two local decisions at intermediate city i with 2 litres remaining. City k costs 8 per litre, so city j, at price 3, is the first cheaper pump after city i, at price 5. It is 7 kilometres away. With capacity 8, target 7 litres and buy 5; with capacity 6, target 6 litres and buy 4." style="max-width: 100%; height: auto;" identifier="az-img-upload">

### After Buying

Pay `buy * P[i]`, add the purchased fuel, and traverse the **next road**:

```text
fuel += buy
cost += buy * price[i]
fuel -= distance[i]
```

The next cheaper city determines the desired fuel level. We still process each intermediate city in route order.

After the feasibility check, this target always covers the next road: both `C` and the distance to any later target city are at least the next road's length. Therefore, fuel never becomes negative after travelling that road.

## 7. Why This Greedy Rule Is Correct

We prove that an optimal plan can follow the greedy purchase at each city, assuming it has already followed the greedy purchases at earlier cities.

### When the First Cheaper City Is Reachable

Let `j` be that city, at distance `d <= C`.

**Buying too little:** If we depart with less than `d` litres, we must buy the missing fuel somewhere before `j`. Every such pump has price at least $P_i$. Move those purchases back to city `i` until departure fuel reaches `d`.

This cannot increase cost. It also respects capacity: departure fuel is at most `d <= C`, and until reaching `j`, the shifted fuel only replaces purchases that would have occurred along the way.

**Buying unnecessary extra fuel:** If we buy fuel at city `i` that remains unused upon reaching `j`, postpone that part of the purchase to `j`. This reduces the cost because $P_j<P_i$, and carrying less fuel before `j` cannot violate capacity. At `j`, the postponed purchase restores the same fuel level as the original plan.

Thus, if the arrival fuel is below `d`, buying exactly the deficit is optimal. If arrival fuel already reaches or exceeds `d`, no purchase is needed; any additional purchase could be postponed to `j`.

### When No Cheaper City Is Reachable

Let:

$$
t=\min(C,\text{remaining route distance}).
$$

Suppose we depart with less than `t` litres. To travel the next `t` kilometres, we must buy the missing fuel at intermediate pumps within that distance. None is cheaper than city `i`.

Move enough of those purchases to city `i` to raise departure fuel to `t`. The cost does not increase. Capacity is preserved by replacing the earliest future purchases first: while extra fuel is being carried, the modified tank level decreases from `t <= C`; after the shifted purchases have all been skipped, the plan has the same fuel level as before.

If `t` is the remaining route length, buying beyond it would leave unnecessary fuel at the destination. Therefore, buying up to the greedy target is optimal.

### Combining the Decisions

In both cases, we can modify an optimal continuation to match the greedy purchase without increasing cost. Applying this argument city by city proves that the entire greedy plan is optimal.

This is an **exchange argument**: move purchases between cities while preserving the route and checking tank feasibility.

## 8. Finding the First Cheaper City Efficiently

Scanning forward from every city can take $O(N^2)$ time. For example, with increasing prices, each scan may search the entire remaining route without finding a cheaper pump.

We need the **next strictly smaller element to the right** in the price array. A monotonic stack finds all these cities in $O(N)$ time.

Process departure cities from right to left. The destination is excluded because we never buy fuel there.

For each city `i`:

1. Pop stack indices whose price is greater than or equal to `price[i]`.
2. If the stack is nonempty, its top is the first city to the right with a strictly lower price.
3. Push `i`.

Why can we discard an index `k` with `price[k] >= price[i]`? For any earlier city, `i` is closer than `k` and no more expensive. If `k` could serve as a strictly cheaper future pump, `i` would also qualify and would be encountered first.

After the pops, the top is the nearest remaining cheaper candidate. Each index is pushed once and popped at most once, so the total stack work is linear.

Equal prices are popped because the rule uses **strictly** cheaper cities. Buying at either of two equally priced pumps has the same per-litre cost; skipping an equal price as a target is safe.

### Distances from Prefix Positions

Use zero-indexed arrays and define:

$$
\text{position}[0]=0,
$$

$$
\text{position}[i+1]=\text{position}[i]+\text{distance}[i].
$$

Then:

$$
\text{distance from }i\text{ to }j
=\text{position}[j]-\text{position}[i].
$$

The difference in city indices is not the travel distance: roads may have different lengths.

If `nextCheaper[i]` does not exist, target the destination. Otherwise, target that cheaper city. In either case, cap the desired fuel by `C`:

```text
targetCity = nextCheaper[i], if it exists; otherwise the destination
targetFuel = min(C, position[targetCity] - position[i])
```

If the cheaper city is farther away than `C`, this automatically fills the tank. Since road distances are positive, no later cheaper city can be closer.

## 9. Dry Run with Limited Capacity

Return to the earlier example, now with `C = 6`:

```text
Prices:     [5, 8, 3, 6, 2]
Distances:  [4, 3, 5, 2]
Positions:  [0, 4, 7, 12, 14]
```

The first cheaper purchasing city after cities `1` and `2` is city `3`. There is no cheaper purchasing city after cities `3` and `4`; city `5` is the destination.

<img src="https://d3pdqc0wehtytt.cloudfront.net/media/9651/2e508e60-dbde-4668-a22a-7db5793026ad.png" alt="Capacity-6 walkthrough across five cities. Arrival fuel is 0, 2, 0, 1, and 0 litres. Purchases are 6, 1, 6, 1, and 0 litres, costing 30, 8, 18, 6, and 0. Departure fuel is 6, 3, 6, and 2 litres, and the total cost is 62." style="max-width: 100%; height: auto;" identifier="az-img-upload">

| City | Arrival fuel | Reason for target | Target fuel | Buy | Purchase cost | Fuel after next road |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 0 | Cheaper city `3` is 7 km away, beyond capacity | 6 | 6 | 30 | 2 |
| 2 | 2 | Cheaper city `3` is 3 km away | 3 | 1 | 8 | 0 |
| 3 | 0 | Destination is 7 km away; no cheaper pump before it | 6 | 6 | 18 | 1 |
| 4 | 1 | Destination is 2 km away | 2 | 1 | 6 | 0 |

The minimum cost is:

$$
30+8+18+6=\boxed{62}.
$$

The unrestricted answer was `56`. Capacity forces us to buy one litre at city `2` instead of city `1`, and one litre at city `4` instead of city `3`. The added cost is:

$$
(8-5)+(6-3)=6.
$$

Notice that at city `4`, we need `2` litres before departure but already have `1`. We buy only `1`, not `2`.

## 10. C++ Implementation: Capacity-Limited Version

The following complete program solves the statement with a finite tank.

**Input:**

- First line: `N C`.
- Next `N` integers: `P_1 P_2 ... P_N`.
- Next `N - 1` integers: `D_1 D_2 ... D_(N-1)`.

For `N = 1`, there are no distance values.

**Output:** the minimum cost, or `-1` if the journey is impossible.

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

long long minimumFuelCost(
    const vector<long long>& price,
    const vector<long long>& distance,
    long long capacity
) {
    const int n = static_cast<int>(price.size());
    if (n == 1) return 0;

    vector<long long> position(n, 0);
    for (int i = 0; i < n - 1; ++i) {
        if (distance[i] > capacity) return -1;
        position[i + 1] = position[i] + distance[i];
    }

    vector<int> nextCheaper(n, -1);
    vector<int> st;
    st.reserve(n);

    // City n - 1 is the destination, not a purchasing candidate.
    for (int i = n - 2; i >= 0; --i) {
        while (!st.empty() && price[st.back()] >= price[i]) {
            st.pop_back();
        }
        if (!st.empty()) {
            nextCheaper[i] = st.back();
        }
        st.push_back(i);
    }

    long long fuel = 0;
    long long cost = 0;

    for (int i = 0; i < n - 1; ++i) {
        int targetCity = nextCheaper[i];
        if (targetCity == -1) targetCity = n - 1;

        long long targetFuel = min(
            capacity,
            position[targetCity] - position[i]
        );
        long long buy = max(0LL, targetFuel - fuel);

        cost += buy * price[i];
        fuel += buy;
        fuel -= distance[i];
    }

    return cost;
}

int main() {
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    int N;
    long long C;
    cin >> N >> C;

    vector<long long> price(N), distance(N - 1);
    for (long long& p : price) cin >> p;
    for (long long& d : distance) cin >> d;

    cout << minimumFuelCost(price, distance, C) << '\n';
}
```

Example input:

```text
5 6
5 8 3 6 2
4 3 5 2
```

Output:

```text
62
```

### Complexity and Numeric Bounds

- Prefix positions: $O(N)$ time.
- Next-cheaper-city preprocessing: $O(N)$ total time.
- Purchase simulation: $O(N)$ time.
- Auxiliary space: $O(N)$ for positions, next-cheaper indices, and the stack.

Thus the full algorithm takes **$O(N)$ time and $O(N)$ auxiliary space**.

Use `long long` for distances, positions, fuel, prices, and cost. Under the lesson's working bounds, total route length is below $10^{11}$. On a feasible route, buying only the next road's fuel at each city costs at most:

$$
\left(\sum_i D_i\right)\max_i P_i<10^{17}.
$$

The optimal cost is no larger. Both this bound and the intermediate products fit in signed 64-bit arithmetic. If a different statement permits larger values, check the bounds again.

## 11. Common Mistakes and Useful Checks

| Mistake | Correction |
| --- | --- |
| Applying the prefix-minimum formula with arbitrary capacity | Earlier cheap fuel may not fit in the tank; use the capacity-aware rule. |
| Using the cheapest price anywhere on the route | Future fuel cannot power the trip needed to reach its pump. |
| Always filling the tank | A reachable cheaper pump makes some of that purchase unnecessary. |
| Always buying only enough for the next road | Carrying cheap fuel can avoid expensive purchases later. |
| Looking for the globally cheapest future city | First determine whether a cheaper city can be reached within capacity. The first cheaper city is enough for the greedy decision. |
| Buying `targetFuel` litres at every city | Subtract fuel already in the tank. |
| Assigning `fuel = targetFuel` when fuel is already larger | Keep existing fuel and buy zero; do not discard it. |
| Measuring reachability by `j - i` | Use the sum of road distances, obtained from prefix positions. |
| Filling the tank near the destination | Cap the target by the remaining route distance. |
| Checking capacity only against total distance | Each individual road must fit; refuelling lets us cover a much longer route. |
| Sorting cities by price | Route order determines when a pump becomes available and must be preserved. |

Useful boundary checks:

| Case | Expected result or behavior |
| --- | --- |
| `N = 1` | Cost `0`; no purchase is needed. |
| `N = 2`, `D_1 <= C` | Cost `D_1 * P_1`; destination price is irrelevant. |
| Some `D_i > C` | Return `-1`. |
| A road has length exactly `C` | It is feasible; depart with a full tank. |
| All prices equal to `p` | Cost `p * total distance`, if feasible. |
| Prices strictly decrease | Buy only enough for the next road, starting from the empty tank. |
| Prices strictly increase | Carry as much useful fuel as possible from each current city. |
| First cheaper city is exactly `C` kilometres away | Buy enough to reach it; equality counts as reachable. |
| Capacity is at least the entire route length | The finite-capacity implementation matches the prefix-minimum formula. |

## 12. Interview and Competitive Programming Insights

**Name the assumption that makes a greedy exchange feasible.** Moving a purchase to an earlier cheaper pump saves money only if the fuel can be carried. The unrestricted proof and the finite-capacity proof differ precisely at this point.

**Separate the greedy decision from its data structure.** The decision is “reach the first cheaper pump, or fill as much useful capacity as possible.” The monotonic stack merely finds those cheaper pumps efficiently. Explain the decision before presenting the stack.

**Prices determine the next candidate; distances determine reachability.** The stack operates on prices. Prefix positions answer whether the selected city is within range. Keeping these jobs separate makes the implementation easier to verify.

**Minimum cost is different from minimum refuelling stops.** We may choose several cheap purchases to reduce cost. A strategy designed to minimize the number of stops solves a different objective. Fixed service fees per stop would also change the proof.

**This solution assumes the future route and prices are known.** The next-cheaper-city strategy uses future information. If prices are revealed only after arrival, the same optimality guarantee does not follow.

**Fuel-state DP is useful as a small-case checker.** With small integer capacity, a state can record the city and current fuel. Enumerate all legal departure fuel levels and keep the cheapest way to reach each next state. This is too expensive for large `C`, but it provides an independent way to test the greedy implementation on small inputs.

**Capacity gives useful consistency checks.** Increasing `C` cannot increase the optimal cost because every old purchasing plan remains feasible. On any feasible route, the unrestricted prefix-minimum cost is a lower bound, while buying each road's fuel at its starting city gives an upper bound.

## 13. Compare the Two Versions

| Detail | Unlimited capacity | Capacity `C` |
| --- | --- | --- |
| Main decision | Charge each road at the cheapest price seen so far | Buy enough for the first reachable cheaper pump; otherwise fill useful capacity |
| Information maintained | Running minimum price and total cost | Remaining fuel, prefix positions, and next-cheaper indices |
| Can a past cheap price supply every later road? | Yes, by buying enough before leaving that pump | Only as far as the amount carried allows |
| Impossible journey | Never under the stated route assumptions | Exactly when some road is longer than `C` |
| Time | $O(N)$ | $O(N)$ |
| Auxiliary space, excluding inputs | $O(1)$ | $O(N)$ |

The attached board's sum of distance times prefix-minimum price solves the first version. The second version keeps the same idea of preferring cheaper purchases, but must also preserve tank feasibility at every city.

## 14. Practice Check

1. With unrestricted capacity, prices `[6, 4, 7, 2]`, and distances `[2, 3, 1]`, what is the minimum cost?
2. For `C = 5`, prices `[1, 10, 7]`, and distances `[4, 4]`, why is the answer `35` rather than `8`?
3. At a city, the first cheaper pump is `4` kilometres away, capacity is `7`, and arrival fuel is `2`. How much should we buy?
4. If no cheaper pump is reachable, capacity is `8`, the destination is `3` kilometres away, and arrival fuel is `1`, how much should we buy?
5. What happens if one road has length `9` and capacity is `8`, even if fuel is free at the current city?
6. Why does the monotonic stack remove equal prices as well as larger prices?
7. For prices `[5, 8, 3, 6, 2]` and distances `[4, 3, 5, 2]`, what happens when capacity increases from `6` to `7`?

**Answers:**

1. $2\cdot6+3\cdot4+1\cdot4=28$.
2. We can carry at most `5` litres from city `1`. After the first road, `1` litre remains, so we buy `3` more at price `10`: `5 + 30 = 35`.
3. Buy `2` litres, bringing departure fuel to `4`.
4. Buy `2` litres. Only `3` litres are needed before departure; filling to capacity wastes money.
5. The journey is impossible. Price does not change the tank's maximum range.
6. We seek a strictly cheaper city. The closer city at an equal price can replace a farther equal-price candidate without increasing cost.
7. The answer decreases from `62` to `56`. Capacity `7` lets us buy all needed fuel at cities `1` and `3`, attaining the unrestricted lower bound.

</READING_WIDGET>

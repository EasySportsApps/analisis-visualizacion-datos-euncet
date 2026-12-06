# Reproducible random sampling: the same sample in R and Python for the same seed
# Needs only pandas. Needs no id column: rows are used in the order they appear in the data.
# Usage: random_sample(df, n = 50, strata = "league", type = "fixed", seed = 123)

import pandas as pd # dataframes

def park_miller_uniform(n, seed = 123):
    # Park-Miller generator: one number in [0, 1) for each row
    if seed % 2147483647 == 0: # with seed 0 every number would be 0
        raise ValueError("seed cannot be 0 or a multiple of 2147483647")
    x = seed
    u = []
    for _ in range(n):
        x = (16807 * x) % 2147483647 # next number of the generator
        u.append(x / 2147483647) # convert to [0, 1)
    return u

def random_sample(data, n, strata = None, type = "fixed", seed = 123):
    # data: dataframe | n: sample size
    # strata: None (simple random sampling), a column name, or a list of column names
    # type "fixed": n rows from each stratum | type "proportional": n rows in total, split by stratum size
    N = len(data) # population size
    d = data.reset_index(drop = True)

    # Stratum key of each row (a single key when there are no strata)
    if strata is None:
        key = pd.Series(["population"] * N)
    else:
        if isinstance(strata, str): strata = [strata]
        key = d[strata].astype(str).agg("||".join, axis = 1)
    groups = list(dict.fromkeys(key)) # strata in order of appearance
    size = [int((key == g).sum()) for g in groups] # size of each stratum

    # Sample size of each stratum
    if strata is None or type == "fixed":
        n_h = [n] * len(groups)
    elif type == "proportional":
        num = [n * s for s in size]
        n_h = [v // N for v in num] # integer part
        rest = [v % N for v in num]
        order = sorted(range(len(groups)), key = lambda i: -rest[i]) # largest remainder first (ties: order of appearance)
        for i in order[:n - sum(n_h)]: # give the missing units until the total reaches n
            n_h[i] += 1
    else:
        raise ValueError("type must be 'fixed' or 'proportional'")
    if any(a > b for a, b in zip(n_h, size)):
        raise ValueError("sample size is larger than the size of at least one stratum")

    # Select: within each stratum, the rows with the lowest u
    u = pd.Series(park_miller_uniform(N, seed))
    rank = u.groupby(key).rank(method = "first") # position of each row within its stratum according to u
    limit = key.map(dict(zip(groups, n_h)))
    return d[rank <= limit] # rows in their original order

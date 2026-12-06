# Reproducible random sampling: the same sample in R and Python for the same seed
# Needs no packages. Needs no id column: rows are used in the order they appear in the data.
# Usage: random_sample(df, n = 50, strata = "league", type = "fixed", seed = 123)

park_miller_uniform <- function(n, seed = 123) {
  # Park-Miller generator: one number in [0, 1) for each row
  if (seed %% 2147483647 == 0) stop("seed cannot be 0 or a multiple of 2147483647") # with seed 0 every number would be 0
  x <- seed
  u <- numeric(n)
  for (i in seq_len(n)) {
    x <- (16807 * x) %% 2147483647 # next number of the generator
    u[i] <- x / 2147483647 # convert to [0, 1)
  }
  u
}

random_sample <- function(data, n, strata = NULL, type = "fixed", seed = 123) {
  # data: dataframe | n: sample size
  # strata: NULL (simple random sampling), a column name, or a vector of column names
  # type "fixed": n rows from each stratum | type "proportional": n rows in total, split by stratum size
  N <- nrow(data) # population size

  # Stratum key of each row (a single key when there are no strata)
  if (is.null(strata)) {
    key <- rep("population", N)
  } else {
    key <- do.call(paste, c(lapply(strata, function(v) as.character(data[[v]])), sep = "||"))
  }
  groups <- unique(key) # strata in order of appearance
  size <- tabulate(match(key, groups), nbins = length(groups)) # size of each stratum

  # Sample size of each stratum
  if (is.null(strata) || type == "fixed") {
    n_h <- rep(n, length(groups))
  } else if (type == "proportional") {
    num <- n * size
    n_h <- num %/% N # integer part
    rest <- num %% N
    ord <- order(-rest) # largest remainder first (ties: order of appearance)
    missing <- n - sum(n_h) # units still to give until the total reaches n
    n_h[ord[seq_len(missing)]] <- n_h[ord[seq_len(missing)]] + 1
  } else {
    stop("type must be 'fixed' or 'proportional'")
  }
  if (any(n_h > size)) stop("sample size is larger than the size of at least one stratum")

  # Select: within each stratum, the rows with the lowest u
  u <- park_miller_uniform(N, seed)
  rank_u <- ave(u, key, FUN = function(v) rank(v, ties.method = "first")) # position of each row within its stratum according to u
  data[rank_u <= n_h[match(key, groups)], ] # rows in their original order
}

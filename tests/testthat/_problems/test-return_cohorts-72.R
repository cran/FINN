# Extracted from test-return_cohorts.R:72

# prequel ----------------------------------------------------------------------
library(testthat)
library(FINN)
skip_if_not(torch::torch_is_installed())
library(torch)
make_model <- function(Nsp = 3) {
  finn(N_species = Nsp,
    competition_process  = createProcess(~0, func = FINN::competition),
    growth_process       = createProcess(~1+env1,
      initEnv = matrix(c(runif(Nsp,0.1,0.5), runif(Nsp,-2,-0.5)), Nsp, 2),
      initSpecies = matrix(c(runif(Nsp,0,1), runif(Nsp,0.03,0.1)), Nsp, 2),
      func = FINN::growth),
    regeneration_process = createProcess(~1+env1,
      initEnv = matrix(c(runif(Nsp,1,5), runif(Nsp,-2,2)), Nsp, 2),
      initSpecies = runif(Nsp,0,1), func = FINN::regeneration),
    mortality_process    = createProcess(~1+env1,
      initEnv = matrix(c(runif(Nsp,-3,-2), runif(Nsp,-3,-2)), Nsp, 2),
      initSpecies = matrix(c(scale(runif(Nsp)), scale(runif(Nsp)), rep(0,Nsp)), Nsp, 3),
      func = FINN::mortality)
  )
}
env_dt <- data.table::data.table(
  siteID = rep(1:2, each = 15),
  year   = rep(1:15, times = 2),
  env1   = rnorm(30)
)

# test -------------------------------------------------------------------------
set.seed(2)
torch_manual_seed(2)
m <- make_model()
set.seed(3)
torch_manual_seed(3)
a <- simulateForest(m, env = env_dt, patches = 3, device = "cpu", return_cohorts = FALSE)
set.seed(3)
torch_manual_seed(3)
b <- simulateForest(m, env = env_dt, patches = 3, device = "cpu", return_cohorts = c(4, 9))
ord <- function(dt) dt[order(siteID, year, species, variable)]
expect_equal(ord(a$long$site), ord(b$long$site))

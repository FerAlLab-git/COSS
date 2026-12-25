################################################################################
# _master.R: runs every component of the analysis in order.
#
# Each component script in analysis/ also runs on its own, from a fresh R
# session with the working directory at the project root (open COSS.Rproj).
#
# This analysis needs only two of the five DARTH components: the decision model
# was run for Jutkowitz et al. (2014), and its PSA dataset is an input here.
################################################################################

devtools::load_all(".")

time_start <- Sys.time()

#### 01 Model inputs ####
source("analysis/01_model_inputs.R")

#### 05c Value of information ####
source("analysis/05c_value_of_information.R")

message("Analysis finished in ",
        round(difftime(Sys.time(), time_start, units = "secs")), " seconds.")

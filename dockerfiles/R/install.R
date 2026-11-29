## Install and verify R packages for the TADA image.
##
## Expected versions arrive as environment variables (Docker build args from
## versions.env). The build fails if R, Bioconductor, the CRAN snapshot or any
## result-affecting package differs from what was asked for.
## Originally modified from https://github.com/davismcc/r-tidybioc-img/blob/master/install.R

expect <- function(var) {
  v <- Sys.getenv(var)
  if (!nzchar(v)) stop("Required build arg ", var, " is not set")
  v
}

r_version     <- expect("R_VERSION")
cran_snapshot <- expect("CRAN_SNAPSHOT")
bioc_version  <- expect("BIOC_VERSION")
base_digest   <- expect("BASE_DIGEST")

pinned <- c(
  dada2    = expect("DADA2_VERSION"),
  DECIPHER = expect("DECIPHER_VERSION"),
  phangorn = expect("PHANGORN_VERSION")
)

## --- environment checks -----------------------------------------------------
if (as.character(getRversion()) != r_version)
  stop("R is ", getRversion(), ", expected ", r_version)

cran <- getOption("repos")[["CRAN"]]
if (!endsWith(sub("/+$", "", cran), paste0("/", cran_snapshot)))
  stop("CRAN repo is ", cran, ", expected a P3M snapshot dated ", cran_snapshot)

## --- install ----------------------------------------------------------------
if (!requireNamespace("BiocManager", quietly = TRUE))
  install.packages("BiocManager")

BiocManager::install(version = bioc_version, ask = FALSE, update = FALSE)

pkgs <- c(
  # result-affecting (versions checked below)
  names(pinned),
  # I/O, reporting and helpers
  "biomformat",
  "tidyverse",
  "dplyr",
  "scales",
  "optparse",
  "yaml",
  "jsonlite",
  "digest",
  "RCurl",
  "pander"
)

# Skip packages already in the base image; don't upgrade them, which would
# pull versions newer than the base image's CRAN snapshot.
to_install <- setdiff(pkgs, rownames(installed.packages()))
BiocManager::install(to_install, ask = FALSE, update = FALSE)

## --- verify -----------------------------------------------------------------
missing <- setdiff(pkgs, rownames(installed.packages()))
if (length(missing))
  stop("Packages failed to install: ", paste(missing, collapse = ", "))

if (as.character(BiocManager::version()) != bioc_version)
  stop("Bioconductor is ", BiocManager::version(), ", expected ", bioc_version)

got <- vapply(names(pinned), function(p) as.character(packageVersion(p)), "")
bad <- got != pinned
if (any(bad)) {
  stop("Pinned package version mismatch:\n",
       paste0("  ", names(pinned)[bad], ": got ", got[bad],
              ", expected ", pinned[bad], collapse = "\n"),
       "\nUpdate versions.env if this change is intended.")
}

# P3M binary packages need runtime system libraries that BiocManager doesn't
# install. Check every compiled library at once so all gaps show in one build.
# - Only site libraries: base R's tcltk links Tcl/Tk, which rocker omits on
#   purpose and TADA doesn't use.
# - A library found next to the .so is fine (RcppParallel's tbbmalloc_proxy
#   loads tbbmalloc from its own lib/ directory at runtime).
site_libs <- setdiff(normalizePath(.libPaths()), normalizePath(.Library))
so_files <- list.files(site_libs, pattern = "\\.so(\\.[0-9.]+)?$",
                       recursive = TRUE, full.names = TRUE)
unresolved <- unlist(lapply(so_files, function(f) {
  out <- suppressWarnings(system2("ldd", f, stdout = TRUE, stderr = TRUE))
  miss <- trimws(sub("=>.*", "", grep("not found", out, value = TRUE)))
  miss <- miss[!file.exists(file.path(dirname(f), miss))]
  if (length(miss)) paste0(f, ": ", miss, " not found")
}))
if (length(unresolved))
  stop("Shared objects with missing system libraries (add the apt package):\n",
       paste0("  ", unresolved, collapse = "\n"))

# Load the result-affecting packages to catch broken builds early
invisible(lapply(names(pinned), library, character.only = TRUE))

## --- provenance -------------------------------------------------------------
dir.create("/opt/tada", showWarnings = FALSE, recursive = TRUE)

writeLines(c(
  paste0("built: ", format(Sys.time(), tz = "UTC", usetz = TRUE)),
  paste0("base_image: rocker/tidyverse:", r_version, "@", base_digest),
  paste0("r_version: ", r_version),
  paste0("bioconductor: ", BiocManager::version()),
  paste0("cran_repo: ", cran),
  paste0("dada2: ", got[["dada2"]]),
  paste0("DECIPHER: ", got[["DECIPHER"]]),
  paste0("phangorn: ", got[["phangorn"]])
), "/opt/tada/versions.txt")

# sessionInfo() with the analysis packages attached
writeLines(capture.output(print(sessionInfo())), "/opt/tada/session_info.txt")

# Every installed package with version and source repository
ip <- installed.packages(fields = "Repository")[, c("Package", "Version", "LibPath", "Repository")]
write.table(ip[order(ip[, "Package"]), ], "/opt/tada/packages.tsv",
            sep = "\t", quote = FALSE, row.names = FALSE)

cat(readLines("/opt/tada/versions.txt"), sep = "\n")

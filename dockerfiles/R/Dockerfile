# check=skip=InvalidDefaultArgInFrom
# TADA R image: DADA2, DECIPHER, phangorn and tidyverse on a pinned R/Bioconductor.
#
# All versions come from versions.env (passed as build args by docker-ci.yml).
# Local build:
#   docker build $(grep -E '^[A-Z0-9_]+=' versions.env | sed 's/^/--build-arg /') -t tada-r .
#
# Base is rocker/tidyverse (not rocker/verse): QC PDFs come from R's own PDF
# devices and need no LaTeX. Switch back to verse (or add TinyTeX) if a
# LaTeX-based PDF report is ever built.

ARG R_VERSION
ARG BASE_DIGEST
FROM rocker/tidyverse:${R_VERSION}@${BASE_DIGEST}

ARG R_VERSION
ARG BASE_DIGEST
ARG CRAN_SNAPSHOT
ARG BIOC_VERSION
ARG DADA2_VERSION
ARG DECIPHER_VERSION
ARG PHANGORN_VERSION

LABEL description="TADA R environment: DADA2, DECIPHER, phangorn, tidyverse on pinned R and Bioconductor" \
      org.hpcbio.tada.r-version="${R_VERSION}" \
      org.hpcbio.tada.base-digest="${BASE_DIGEST}" \
      org.hpcbio.tada.cran-snapshot="${CRAN_SNAPSHOT}" \
      org.hpcbio.tada.bioc-version="${BIOC_VERSION}" \
      org.hpcbio.tada.dada2-version="${DADA2_VERSION}" \
      org.hpcbio.tada.decipher-version="${DECIPHER_VERSION}" \
      org.hpcbio.tada.phangorn-version="${PHANGORN_VERSION}"

# System libraries for R package builds, and runtime libraries for P3M binary
# packages (e.g. igraph, pulled in by phangorn, links libglpk). install.R fails
# the build if any installed shared object has an unresolved library.
# No `apt-get upgrade`: the base image is pinned by digest, and upgrading
# would make the result depend on build date.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        git \
        libcurl4-openssl-dev \
        libglpk-dev \
        libgsl-dev \
        libncurses-dev \
        librdf0-dev \
        libreadline-dev \
        libssh2-1-dev \
        libssl-dev \
        libxml2-dev \
        libzmq3-dev \
        wget \
    && rm -rf /var/lib/apt/lists/*

# Point CRAN at a dated P3M snapshot instead of rocker's `latest`, for this
# build and for anything installed in the container later.
RUN sed -i -E "s#(p3m\.dev/cran/__linux__/[a-z]+)/latest#\1/${CRAN_SNAPSHOT}#g" \
        "${R_HOME}/etc/Rprofile.site"

# Build args are visible to install.R as environment variables; it checks
# them against what gets installed and writes /opt/tada/ provenance files.
COPY install.R /tmp/install.R
RUN mkdir -p /opt/tada && \
    Rscript /tmp/install.R && \
    rm -rf /tmp/install.R /tmp/Rtmp* /tmp/downloaded_packages

CMD ["R"]

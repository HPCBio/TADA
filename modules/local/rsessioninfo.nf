process SESSION_INFO {

    label 'process_low'

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    output:
    path "sessionInfo.Rmd", emit: session_info
    
    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    
    """
    #!/usr/bin/env Rscript
    pkgs <- c(
    "RCurl",
    "tidyverse",
    "pander",
    "phangorn",
    "dplyr",
    "dada2",
    "DECIPHER",
    "digest",
    "biomformat",
    "optparse"
    )
    lapply(pkgs, require, character.only = TRUE)

    sink('sessionInfo.Rmd')
    rmd <- pander(sessionInfo(), compact = FALSE)
    sink()
    """

    stub:
    def args = task.ext.args ?: ''
    
    """
    """
}

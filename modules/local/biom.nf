process BIOM {
    label 'process_low'

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    path(seqtab) 
    path(taxtab)

    output:
    path("final.biom"), emit: biom

    when:
    task.ext.when == null || task.ext.when || params.toBIOM == true

    script:
    def args = task.ext.args ?: ''
    
    """
    #!/usr/bin/env Rscript
    suppressPackageStartupMessages(library(biomformat))
    packageVersion("biomformat")
    seqtab <- readRDS("${seqtab}")
    taxtab <- readRDS("${taxtab}")
    st.biom <- make_biom(t(seqtab), observation_metadata = taxtab)
    write_biom(st.biom, "final.biom")
    """

    stub:
    def args = task.ext.args ?: ''
    """
    """
}

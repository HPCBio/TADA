process DADA2_REMOVE_CHIMERAS {
    label 'process_medium'

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    path(st)

    output:
    path("seqtab.nonchim.RDS"), emit: nonchim_seqtable
    path("seqtab.nonchimera.csv"), emit: readtracking

    when:
    task.ext.when == null || task.ext.when

    script:
    chimOpts = params.removeBimeraDenovo_options ? ", ${params.removeBimeraDenovo_options}" : ""
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix
    """
    #!/usr/bin/env Rscript
    suppressPackageStartupMessages(library(dada2))
    suppressPackageStartupMessages(library(tidyverse))
    st.all <- readRDS("${st}")

    # Remove chimeras
    seqtab <- removeBimeraDenovo(
        st.all, 
        method="consensus", 
        multithread=${task.cpus}, 
        verbose=TRUE ${chimOpts} 
        )

    saveRDS(seqtab, "seqtab.nonchim.RDS")

    # read tracking
    seqtab.nonchim <- rowSums(seqtab)
    nms <- gsub('(.R1)?.trim.fastq.gz', '',names(seqtab.nonchim))
    nms <- gsub(".dd\$", "", nms)
    seqtab.nonchim <- as_tibble_col(seqtab.nonchim, column_name = "dada2.nonchim") %>%
      mutate(SampleID = nms, .before = 1)
    write_csv(seqtab.nonchim, "seqtab.nonchimera.csv")
    """

    stub:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix
    """

    """
}

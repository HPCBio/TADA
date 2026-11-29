process DECIPHER {
    label 'process_medium'

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    path(seqs)

    output:
    path("asvs.aligned.fna"), optional: true, emit: alignment

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    
    """
    #!/usr/bin/env Rscript
    suppressPackageStartupMessages(library(dada2))
    suppressPackageStartupMessages(library(DECIPHER))

    seqs <- readDNAStringSet("${seqs}")
    alignment <- AlignSeqs(seqs,
               anchor=NA,
               processors = ${task.cpus})
    writeXStringSet(alignment, "asvs.aligned.fna")
    """

    stub:
    def args = task.ext.args ?: ''
    
    """
    """
}

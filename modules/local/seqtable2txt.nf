process DADA2_SEQTABLE2TEXT {

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    path(seqtab)

    output:
    path("seqtab.qiime2.txt"), emit: seqtab2qiime
    path("*.txt")
    path("seqtab.RDS"), emit: seqtab_rds

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    """
    seqtable2txt.R ${seqtab}
    """

    stub:
    def args = task.ext.args ?: ''
    
    """
    """
}

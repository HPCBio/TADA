process PLOT_ASV_DIST {
    label 'process_single'

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    path(seqtab)
    path(seqs)

    output:
    path("asv-length-distribution.pdf"), emit: length_plot
    path("asv-length-distribution.RDS"), emit: length_RDS

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    """
    plot_asv_length.R ${seqtab} ${seqs}
    """

    // stub:
    // def args = task.ext.args ?: ''
    
    // """
    // """
}

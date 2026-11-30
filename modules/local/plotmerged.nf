process PLOT_MERGED_HEATMAP {
    label 'process_low'

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    path(mergers)

    output:
    path("read-overlap-heatmap.pdf"), emit: mergers_plot
    path("read-overlap-heatmap.RDS"), emit: mergers_rds

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    """
    plot_merged_heatmap.R \\
        --mergers ${mergers} \\
        --min_asv_len ${params.min_asv_len} \\
        --max_asv_len ${params.max_asv_len}
    """

    stub:
    def args = task.ext.args ?: ''
    
    """
    """
}

process OVERLAP_HEATMAP {
    tag "Overlap Heatmap"
    label 'process_single'

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    path(merged_tables)

    output:
    path("MergedCheck_heatmap*.pdf"),     emit: overlap_check_pdf
    path("stats.RDS"), emit: overlap_check_rds
    // path "versions.yml"           , emit: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    """
    MergeCheck_Plot.R --forward ${params.for_primer} --reverse ${params.rev_primer}
    """

    stub:
    def args = task.ext.args ?: ''
    
    """
    touch 
    """
}

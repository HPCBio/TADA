process DADA2_TAXTABLE2TEXT {

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    path(taxtab_rds)
    path(metrics_rds)

    output:
    path("taxtab.txt"), emit: taxtab
    path("metrics.txt"), emit: metrics
    path("taxtab.RDS"), emit: taxtab_final_rds
    path("taxmetrics.RDS"), emit: taxmetrics_final_rds

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    """
    taxtable2txt.R ${taxtab_rds} ${metrics_rds}
    """

    stub:
    def args = task.ext.args ?: ''
    
    """
    """
}

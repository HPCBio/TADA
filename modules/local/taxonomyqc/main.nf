process TAXONOMY_QC {
    label 'process_low'

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    path(taxtab_rds)
    
    output:
    path("assigned_taxonomy.pdf"), emit: taxtab_rds
    
    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    """
    taxonomy_qc.R ${taxtab_rds}
    """

    stub:
    def args = task.ext.args ?: ''
    
    """
    """
}
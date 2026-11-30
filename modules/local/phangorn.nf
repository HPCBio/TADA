process PHANGORN {
    label 'process_medium'

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    path(aln)

    output:
    path("unrooted.phangorn.RDS"), emit: treeRDS
    path("unrooted.phangorn.newick"), emit: tree
    path("unrooted.phangorn.GTR.newick"), emit: treeGTR

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    """
    phangorn_tree.R ${aln}
    """

    stub:
    def args = task.ext.args ?: ''
    
    """
    """
}

process MERGE_OVERLAP_CHECK {
    tag 'Overlap Stats'
    label 'process_single'

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    path(logs)

    output:
    path("all_mergedstats.tsv"), emit: overlap_check_stats
    // path "versions.yml"           , emit: versions

    when:
    !params.skip_merging_check || task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    
    """
    MergeCheck_Table.R
    """

    stub:
    def args = task.ext.args ?: ''
    
    """
    """
}
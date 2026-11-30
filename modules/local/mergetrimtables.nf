process MERGE_TRIM_TABLES {
    label 'process_low'

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    path(trimData)
    val(trimmer)

    output:
    path("all.trimmed.csv"), emit: trimmed_report

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix
    """
    merge_trim_tables.R --trimmer ${trimmer}
    """

    stub:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix
    """
    touch "all.trimmed.csv"
    """
}

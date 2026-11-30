process DADA2_REMOVE_CHIMERAS {
    label 'process_medium'

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    path(st)

    output:
    path("seqtab.nonchim.RDS"), emit: nonchim_seqtable
    path("seqtab.nonchimera.csv"), emit: readtracking

    when:
    task.ext.when == null || task.ext.when

    script:
    def chimOpts = params.removeBimeraDenovo_options ? "--extra_opts '${params.removeBimeraDenovo_options}'" : ""
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix
    """
    remove_chimeras.R \\
        --seqtab ${st} \\
        --ncpus ${task.cpus} \\
        ${chimOpts}
    """

    stub:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix
    """

    """
}

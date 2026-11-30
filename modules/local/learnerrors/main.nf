process DADA2_LEARN_ERRORS {
    tag "${params.platform} ${params.learnerrors_function} ${readmode}"
    label 'process_medium'

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    tuple val(readmode), path(reads)

    output:
    tuple val(readmode), path("errors.${readmode}.RDS"), emit: error_models
    path("${readmode}*.err.pdf"), emit: pdf

    when:
    task.ext.when == null || task.ext.when

    script:
    // Move platform-specific settings here?
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix
    def learnOpts = params.learnerrors_opts ? "--learnerrors_opts '${params.learnerrors_opts}'" : ""
    def customCode = params.learnerrors_custom_code ? "--custom_code ${params.learnerrors_custom_code}" : ""
    """
    learn_errors.R \\
        --readmode ${readmode} \\
        --errfunc ${params.learnerrors_function} \\
        ${customCode} \\
        --quality_bins "${params.learnerrors_quality_bins}" \\
        --dada_opts "${params.dada_opts}" \\
        ${learnOpts} \\
        --quality_binning ${params.quality_binning} \\
        --random_seed ${params.random_seed} \\
        --ncpus ${task.cpus}
    """
}

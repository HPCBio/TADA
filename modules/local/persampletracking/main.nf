process PER_SAMPLE_TRACKING {
    label 'process_single'

    container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

    input:
    path(dds)
    val(stage)

    output:
    path("priors.${stage}.R1.fna"), optional: true, emit: for_priors
    path("priors.${stage}.R2.fna"), optional: true, emit: rev_priors
    path("all.dd.${stage}.*.RDS"), emit: inferred
    path("dada2.denoised.${stage}.*.csv"), emit: readtracking

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def dadaOpts = params.dada_opts ? "${params.dada_opts}" : ""
    """
    per_sample_tracking.R \\
        --stage ${stage} \\
        --id_type ${params.id_type} \\
        --dada_opts "${dadaOpts}"
    """
}

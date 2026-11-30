process PER_SAMPLE_SEQTABLE {
   container "ghcr.io/hpcbio/tada:r4.6.2-dada2-1.42.0@sha256:e7fd9fe12c50c5036e117763a14be60544143321c2a0831dc7a792c53e2a143e"

   input:
   path(combined_reads)
   val(readmode)
   val(stage)

   output:
   path("seqtab.${stage}.${readmode}.RDS"), emit: filtered_seqtable
   path("all.${stage}.merged.RDS"), optional: true, emit: merged_seqs
   path("seqtab.original.${stage}.${readmode}.RDS"), emit: seqtabQC
   path("*.csv"), optional: true, emit: readtracking

   when:
   task.ext.when == null || task.ext.when

   script:
   """
   per_sample_seqtable.R \\
       --readmode ${readmode} \\
       --stage ${stage} \\
       --min_asv_len ${params.min_asv_len} \\
       --max_asv_len ${params.max_asv_len}
   """
}

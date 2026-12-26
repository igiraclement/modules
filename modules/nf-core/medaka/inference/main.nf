// Copyright (c) the nf-core community under an open-source MIT license.
// See https://github.com/nf-core/modules for full license, file patching instructions and upstream contributing.

process MEDAKA_INFERENCE {
    tag "${meta.id}"
    label 'process_high'

    conda "${moduleDir}/environment.yml"
    container "${workflow.containerEngine in ['singularity', 'apptainer'] && !task.ext.singularity_pull_docker_container
        ? 'https://community-cr-prod.seqera.io/docker/registry/v2/blobs/sha256/32/3276fa13527a5818c3a441e2df06b6243de41384e1709470973a787262a9c741/data'
        : 'community.wave.seqera.io/library/medaka:2.3.0--b0a1b5ed4c538c1d'}"

    input:
    tuple val(meta), path(bam), path(bai)

    output:
    tuple val(meta), path("${task.ext.prefix ?: meta.id}.hdf"), emit: hdf
    tuple val("${task.process}"), val('medaka'), eval('medaka --version 2>&1 | sed "s/medaka //g"'), topic: versions, emit: versions_medaka

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"

    """
    medaka inference \\
        --bam_workers ${task.cpus} \\
        ${args} \\
        ${bam} \\
        ${prefix}.hdf
    """

    stub:
    def prefix = task.ext.prefix ?: "${meta.id}"

    """
    touch ${prefix}.hdf
    """
}

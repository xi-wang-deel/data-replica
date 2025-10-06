-- int_worker_document_requirements_templates.sql

{{
    config(
        materialized = 'table',
        unique_key = 'worker_document_requirement_id',
        schema = 'onboarding',
        tags = ['hourly']
    )
}}


with signatures as (
    select
        worker_document_requirement_id,
        count(distinct worker_document_signature_id) as number_worker_signatures
    from {{ ref('stg_deel_public__worker_document_signatures') }}
    group by 1
),

final as (
    select
        --IDs
        require.worker_document_requirement_id,
        templ.organization_id,
        require.file_id,
        require.template_id,
        require.creator_id,
        templ.document_template_id,

        -- Strings
        templ.name,
        templ.description,
        require.hiring_types,
        require.action_required,
        require.document_type,
        templ.type as template_type,
        require.submission_type,
        require.ip,
        require.deel_template_type,
        require.who_should_sign_document,


        -- Numerics
        require.expected_quantity_of_files,
        signatures.number_worker_signatures,

        -- Booeleans
        require.is_required,
        require.is_client_signature_required,
        require.client_signature is not null as has_client_signature,
        signatures.worker_document_requirement_id is not null as has_worker_signature,

        -- Dates

        -- Timestamps
        require.required_since,
        require.disabled_at,
        require.created_at,
        require.updated_at

    from
        {{ ref('stg_deel_public__worker_document_requirements') }} as require
        inner join {{ ref('stg_deel_public__document_templates') }} as templ
            on require.worker_document_requirement_id = templ.worker_document_requirement_id
        left join signatures
            on require.worker_document_requirement_id = signatures.worker_document_requirement_id
)

select *
from final

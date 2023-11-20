-- rpt_organization_document_summary.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_public',
    tags = ['daily']
) }}

with dim_organization_document_status as (
    select
        {{ dbt_utils.star(ref('dim_organization_document_status')) }}
    from {{ ref('dim_organization_document_status') }}
),

submitted_documents as (
    select
        organization_id,
        count(distinct legal_entity_document_submissions_id) as total_submitted_documents,
        count(distinct case when status = 'APPROVED' then legal_entity_document_submissions_id end) as total_approved_documents
    from
        dim_organization_document_status
    group by
        1
),

required_documents as (
    select
        organization_id,
        count(distinct legal_entity_document_requirements_id) as total_required_documents
    from
        dim_organization_document_status
    group by
        1
),

final as (
    select
        sd.organization_id,
        sd.total_submitted_documents,
        sd.total_approved_documents,
        rd.total_required_documents,
        -- this is is not accurate because the document ids are not unique per document and can result in there being more submitted documents than required documents
        -- coalesce(sd.total_submitted_documents = rd.total_required_documents, false) as are_all_documents_submitted,
        coalesce(sd.total_approved_documents = rd.total_required_documents, false) as are_all_documents_approved
    from
        submitted_documents as sd
        inner join required_documents as rd
            on sd.organization_id = rd.organization_id
)

select * from final

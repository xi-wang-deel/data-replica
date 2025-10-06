-- peo_document_reviews_task.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with dim_organization as (
    select *
    from {{ ref('dim_organization') }}
    where
        total_contracts_ever > 0
        or account_id is not null
        or is_deel_it_enabled
),

dim_legal_entity as (
    select *
    from {{ ref('dim_legal_entity') }}
),

fact_legal_entity_document_requests as (
    select *
    from {{ ref('fact_legal_entity_document_requests') }}
),

dim_organization_document_status as (
    select *
    from {{ ref('dim_organization_document_status') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['docs.file_id', 'docs.organization_id', 'docs.legal_entity_document_requirements_id']) }}
            as peo_document_reviews_task_id,
        docs.file_id,
        docs.organization_id,

        -- Strings
        org.name as company_name,
        docs.legal_entity_document_requirements_product_type,
        docs.legal_entity_document_requirements_name,
        docs.status,
        org.peo_hrx_manager_email,

        -- Booleans
        docs.is_checked,
        docs.is_approval_required,

        -- Dates & Timestamps
        docs.legal_entity_document_submission_created_at,
        docs.legal_entity_document_requirements_created_at,
        le.first_peo_cycle_start_date,

        -- Calculated Fields
        concat(
            'https://admin.deel.network/organizations/',
            org.organization_id,
            '/entity/',
            le.legal_entity_uuid,
            '/review-document/',
            docs.legal_entity_document_submissions_oid
        ) as workbench_task_link

    from dim_organization as org
        left join dim_legal_entity as le
            on org.organization_id = le.organization_id
        left join fact_legal_entity_document_requests as req
            on le.legal_entity_id = req.legal_entity_id
        left join dim_organization_document_status as docs
            on
                req.legal_entity_id = docs.legal_entity_id
                and req.legal_entity_document_requirement_id = docs.legal_entity_document_requirements_id
    where
        org.is_deel_peo_enabled = true
        and docs.legal_entity_document_requirements_product_type = 'PEO'
        and docs.status = 'AWAITING_REVIEW'
        and docs.organization_id is not null
    group by all
)

select *
from final

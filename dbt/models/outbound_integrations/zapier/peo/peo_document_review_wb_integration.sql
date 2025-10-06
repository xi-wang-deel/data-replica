-- peo_document_review_wb_integration.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with dim_organization as (
    select * from {{ ref('dim_organization') }}
    where
        total_contracts_ever > 0
        or account_id is not null
        or is_deel_it_enabled
),

dim_legal_entity as (
    select * from {{ ref('dim_legal_entity') }}
),

fact_legal_entity_document_requests as (
    select * from {{ ref('fact_legal_entity_document_requests') }}
),

dim_organization_document_status as (
    select * from {{ ref('dim_organization_document_status') }}
),

final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['fled.organization_id', 'fled.legal_entity_document_requirements_name', 'fled.status']) }} as peo_document_review_wb_integration_id,

        -- IDs
        fled.organization_id,
        status.file_id,

        -- Strings
        org.name as company_name,
        fled.legal_entity_document_requirements_name,
        fled.status,

        -- Booleans
        fled.is_submission_required,
        fled.is_approval_required,
        status.is_checked,

        -- Dates
        fled.submitted_at

    from dim_organization as org
        left join dim_legal_entity as le on org.organization_id = le.organization_id
        left join fact_legal_entity_document_requests as fled on le.legal_entity_id = fled.legal_entity_id
        left join dim_organization_document_status as status on
            fled.legal_entity_id = status.legal_entity_id
            and fled.legal_entity_document_requirement_id = status.legal_entity_document_requirements_id
    where
        org.is_deel_peo_enabled = true
        and fled.legal_entity_document_requirements_product_type = 'PEO'
        and fled.organization_id is not null
        and fled.legal_entity_document_requirements_name in (
            'Arkansas Unemployment Tax Questionnaire',
            'Kansas Unemployment Tax Questionnaire',
            'Louisiana Unemployment Tax Questionnaire',
            'Maine Unemployment Tax Questionnaire',
            'Tennessee Unemployment Tax Questionnaire'
        )
    
    --handles duplicates when there are multiple submissions for the same document
    qualify row_number() over (partition by fled.organization_id, fled.legal_entity_document_requirements_name order by fled.submitted_at desc) = 1
)

select * from final

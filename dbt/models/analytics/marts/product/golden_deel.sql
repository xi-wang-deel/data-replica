-- golden_deel.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    unique_key = 'organization_id',
    tags = ['daily', 'product'],
    persist_docs = {'relation': true, 'columns': true}
) }}


with final as (
    select
        -- IDs
        organization_id,

        -- Strings
        legal_company_name_clean,
        organization_admin_emails,
        company_size_segment,
        company_segment,
        account_csm_segment,
        industry,

        -- Numerics
        active_ic_contracts,
        active_gp_contracts,
        active_hris_contracts,
        active_eor_contracts,
        active_peo_contracts,
        total_active_contracts,

        total_active_workflows_per_org,
        active_contracts_with_equipment,
        active_contracts_with_autopay,
        active_contracts_with_documents,

        pct_active_contracts_with_equipment,
        pct_active_contracts_with_autopay,
        pct_active_contracts_with_documents,


        -- Booleans
        is_org_chart_adopted,
        is_deel_hr_adopted

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from {{ ref('int_golden_deel') }}
)

select * from final

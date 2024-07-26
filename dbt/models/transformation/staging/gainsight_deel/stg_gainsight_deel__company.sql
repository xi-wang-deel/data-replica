-- stg_gainsight_deel__company.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with final as (
    select
        -- IDs
        gsid as gs_company_id,
        sfdc_account_id as sf_account_id,
        try_to_numeric(organization_id_2_gc) as organization_id,
        organization_total_workforce_gc as total_workforce,

        -- Strings
        name as organization_name,
        stage as gs_onboarding_stage,
        finance_sponsor_score_gc as stakeholder_seniority_level_finance,
        hr_sponsor_score_gc as stakeholder_seniority_level_hr,
        csm_journey_gc as csm_journey,

        -- Dates
        created_date::date as created_date,

        -- Timestamps
        created_date as created_at,
        modified_date as updated_at,
        _fivetran_synced
    from {{ source('gainsight_customer_success', 'company') }}
    where
        _fivetran_deleted = false
        and try_to_numeric(organization_id_2_gc) is not null
    qualify row_number() over (partition by organization_id_2_gc order by created_date desc) = 1
)

select *
from final

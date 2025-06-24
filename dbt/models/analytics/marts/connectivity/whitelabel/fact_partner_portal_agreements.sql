-- fact_partner_portal_agreements

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

with final as (

    select
        partner_portal_agreement_id,
        organization_id,
        created_by_profile_id,
        sfdc_partner_id,

        agreement_type,
        partner_manager_email,

        revenue_share_percentage,
        revenue_share_months,

        is_partner_portal_enabled,
        is_reseller_program_active,

        agreement_start_date,
        agreement_end_date,
        partner_portal_enabled_at,
        created_at,
        updated_at
    from {{ ref('stg_deel_public__partner_portal_agreements') }}

)

select *
from final

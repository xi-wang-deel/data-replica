-- fact_partner_portal_referrals

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

with final as (

    select
        referral_id,
        partner_organization_id,
        referral_organization_id,
        salesforce_account_id,
        referral_status,
        referral_company_name,
        referral_hq_country,
        referral_contact_email,
        revenue_share,
        referral_accepted_at,
        created_at,
        updated_at
    from {{ ref('stg_deel_public__partner_portal_referrals') }}

)

select *
from final

-- stg_deel_public__partner_portal_referrals

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id as referral_id,
        partner_organization_id,
        referral_organization_id,
        salesforce_account_id,

        -- Strings
        lower(status) as referral_status,
        referral_company_name,
        referral_hq_country,
        referral_contact_email,

        -- Numerics
        revenue_share,

        -- Booleans

        -- Timestamps
        referral_accepted_at,
        created_at,
        updated_at

    from {{ source('deel_public', 'partner_portal_referrals') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_org_id('partner_organization_id') }}

)

select *
from final

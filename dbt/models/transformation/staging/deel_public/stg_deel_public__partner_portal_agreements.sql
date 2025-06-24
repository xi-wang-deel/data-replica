-- stg_deel_public__partner_portal_agreements

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id as partner_portal_agreement_id,
        organization_id,
        created_by_profile_id,
        sfdc_partner_id,

        lower(agreement_type) as agreement_type,
        partner_manager_email,

        revenue_share_percentage,
        revenue_share_months,

        view_enabled_at is not null as is_partner_portal_enabled,
        reseller_program_active as is_reseller_program_active,

        agreement_start_date,
        agreement_end_date,
        view_enabled_at as partner_portal_enabled_at,
        created_at,
        updated_at
    from {{ source('deel_public', 'partner_portal_agreements') }}
    where
        _fivetran_deleted = false
        and {{ filter_out_test_org_id('organization_id') }}
        and {{ filter_out_test_profile_id('created_by_profile_id') }}

)

select *
from final

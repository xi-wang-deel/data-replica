-- stg_salesforce_deel__accounts.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        id as account_id,
        try_to_numeric(deel_company_id_c) as organization_id,
        owner_id as account_owner_id,
        onboarding_manager_account_owner_c as account_onboarding_manager_id,
        alliance_manager_c as account_alliance_manager_id,
        record_type_id,
        partner_account_c as partner_account_id,

        -- Strings
        name as account_name,
        website as account_website,
        cs_customer_tier_c as account_csm_segment,
        billing_country as account_billing_country_name,
        type as account_type,
        partner_channel_c_c as partner_channel,
        partner_type_c_c as partner_type,
        partner_priority_c as partner_priority,
        lower(partner_lead_source_c) as partner_ref_code,
        team_size_segment_c as account_company_size,
        case
            when team_size_segment_c in ('1-50', '51-200') then 'SMB'
            when team_size_segment_c = '201-2000' then 'MM'
            when team_size_segment_c = '2000+' then 'ENT'
        end as account_company_size_segment,
        industry as account_industry,
        owned_entities_c as owned_entities,

        -- Numerics
        initial_mrr_c as account_initial_mrr,

        -- Booleans
        is_reseller_c as is_reseller,

        -- Timestamps
        created_date as account_created_at

    from {{ source('salesforce', 'account') }}
    where not is_deleted
        and not _fivetran_deleted
)

select * from final

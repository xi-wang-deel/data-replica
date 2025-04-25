-- stg_salesforce_deel__partner_relationship.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}


with final as (
    select
        -- IDs
        id as partner_relationship_id,
        opportunity_c as opportunity_id,
        account_c as account_id,
        partner_account_c as partner_account_id,
        partner_account_owner_manager_c as original_partner_account_owner_manager_id,
        partner_account_owner_c as original_partner_account_owner_id,
        credited_partner_account_owner_c as credited_partner_account_owner_id,

        -- Strings
        name as partner_relationship_name,
        partner_lead_source_c as partner_lead_source,
        partner_type_c as partner_type,
        type_c as type,
        partner_sub_channel_c as partner_sub_channel,
        partner_attribution_value_c as partner_attribution_value,
        partner_manager_attribution_value_c as partner_manager_attribution_value,

        -- Booleans
        partner_qualifying_source_c as is_partner_qualifying_source,

        -- Dates
        created_date as pro_created_date

    from {{ source('salesforce', 'partner_relationship_c') }}
    where
        not is_deleted
        and not _fivetran_deleted
)

select * from final

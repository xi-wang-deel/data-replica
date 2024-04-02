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
        id as partner_relantionship_id,
        owner_id,
        created_by_id,
        last_modified_by_id,
        account_c as account_id,
        opportunity_c as opportunity_id,
        partner_account_owner_manager_c as partner_account_owner_manager_id,
        partner_account_owner_c as partner_account_owner_id,
        partner_account_c as partner_account_id,

        -- Strings
        partner_channel_c as partner_channel,
        partner_lead_source_c as partner_lead_source,
        partner_priority_c as partner_priority,
        qualifying_source_category_c as qualifying_source_category,
        partner_type_c as partner_type,
        type_c as type,
        partner_sub_channel_c as partner_sub_channel,
        partner_attribution_value_c as partner_attribution_value,
        partner_manager_attribution_value_c as partner_manager_attribution_value,


        -- Numerics

        -- Timestamps
        created_date,
        last_modified_date,

        -- Booleans
        partner_qualifying_source_c as is_partner_qualifying_source

    from {{ source('salesforce', 'partner_relationship_c') }}
    where
        not is_deleted
        and not _fivetran_deleted
)

select * from final

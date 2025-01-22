-- stg_hubspot_deel__contacts

{{
  config(
    materialized = 'view',
    schema = 'hubspot_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        -- IDs
        id as hubspot_id,
        nullif(property_salesforcecontactid, '') as salesforce_contact_id,
        nullif(property_salesforceleadid, '') as salesforce_lead_id,
        {{ dbt_utils.generate_surrogate_key(['salesforce_contact_id', 'salesforce_lead_id']) }} as account_user_id,

        -- Strings
        property_inbound_product_s_interest as products_of_interest,
        lower(property_lead_source_v_2) as lead_source,

        -- Timestamps
        property_createdate as created_at,
        property_lastmodifieddate as last_modified_at
    from {{ source('hubspot_deel', 'contact') }}
    where _fivetran_deleted = false
    )

select * from final

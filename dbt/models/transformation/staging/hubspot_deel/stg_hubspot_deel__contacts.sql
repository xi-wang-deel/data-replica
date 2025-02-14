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
        objectid as hubspot_id,

        -- Strings
        property_email as email,

        -- Timestamps
        property_createdate as created_at,
        property_lastmodifieddate as last_modified_at
    from {{ source('hubspot_deel_data_share', 'objects_contacts') }}
)

select * from final

-- stg_hubspot_deel__marketing_events_to_contacts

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
        {{ dbt_utils.generate_surrogate_key(['contact_objectid', 'marketing_events_objectid']) }} as unique_key,
        contact_objectid as hubspot_id,
        marketing_events_objectid as event_id,

    from {{ source('hubspot_deel_data_share', 'associations_marketing_events_to_contacts') }}
)

select * from final

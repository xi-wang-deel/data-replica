-- stg_hubspot_deel__marketing_event_list_uploads_to_contacts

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
        {{ dbt_utils.generate_surrogate_key(['contact_objectid', 'marketing_event_list_uploads_objectid']) }} as unique_key,
        contact_objectid as hubspot_id,
        marketing_event_list_uploads_objectid as list_upload_id,

    from {{ source('hubspot_deel_data_share', 'associations_contacts_to_marketing_event_list_uploads') }}
)

select * from final

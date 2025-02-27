-- stg_hubspot_deel__marketing_event_list_uploads

{{ config(
   materialized = 'view',
   schema = 'hubspot_deel',
   tags = ['salesforce']
 )
}}


with final as (
    select
        -- IDs
        objectid as list_upload_id,

        -- Strings
        lower(property_event_status) as event_status,
        lower(property_event_name) as event_name,
        lower(property_engagement_level) as event_engagement_level,
        lower(property_event_type) as event_type,
        lower(property_conversion) as conversion_type,

       -- Timestamps
       property_occurred_at::timestamp as event_at,
       property_hs_createdate as created_at
   from {{ source('hubspot_deel_data_share', 'objects_marketing_event_list_uploads') }}
)

select * from final

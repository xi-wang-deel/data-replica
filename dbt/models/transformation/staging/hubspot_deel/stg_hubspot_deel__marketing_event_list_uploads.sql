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
        lower(property_marketing_event_list_upload) as event_name,
        lower(replace(property_engagement_level, ' ', '_')) as event_engagement_level,
        lower(replace(property_event_type, ' ', '_')) as event_type,
        lower(replace(property_conversion, '-', '_')) as conversion_type,

       -- Timestamps
       property_occurred_at::timestamp as event_at,
       property_hs_createdate as created_at
   from {{ source('hubspot_deel_data_share', 'objects_marketing_event_list_uploads') }}
)

select * from final

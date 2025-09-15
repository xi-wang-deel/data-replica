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
        lower(replace(property_engagement_level, ' ', '_')) as engagement_level,
        lower(replace(property_event_type, ' ', '_')) as event_type,
        lower(replace(property_conversion, '-', '_')) as conversion_type,
        lower(property_utm_campaign) as utm_campaign,
        lower(property_utm_medium) as utm_medium,
        lower(property_utm_source) as utm_source,
        lower(property_utm_content) as utm_content,
        lower(property_utm_term) as utm_term,
        case when event_type like 'partner%' then 'partner' else 'deel' end as event_host,
        event_name as event_asset,
        lower(property_product_s__of_interest) as products_of_interest,

        -- Timestamps
        property_hs_createdate as created_at,
        property_occurred_at::timestamp as event_at
    from {{ source('hubspot_deel_data_share', 'objects_marketing_event_list_uploads') }}
    where property_hs_createdate is not null
)

select * from final

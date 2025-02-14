-- stg_hubspot_deel__marketing_events_attendances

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
        objectid as attendance_id,

        -- Strings
        lower(property_hs_contact_attendance_state) as event_attendance_status,
        replace(lower(property_hs_marketing_event_name_with_state), concat(' - ', event_attendance_status) , '') as event_label,

       -- Timestamps
       property_hs_occurred_at as event_attended_at
   from {{ source('hubspot_deel_data_share', 'objects_marketing_event_attendances') }}
   {% if is_incremental() %}
        where event_attended_at > (select max(event_attended_at) from {{ this }}) -- noqa
    {% endif %}
)

select * from final

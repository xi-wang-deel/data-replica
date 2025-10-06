-- stg_hubspot_deel__marketing_events_attendances_to_contacts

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
        contact_objectid as hubspot_id,
        marketing_event_attendance_objectid as attendance_id,

    from {{ source('hubspot_deel_data_share', 'associations_marketing_event_attendances_to_contacts') }}
)

select * from final

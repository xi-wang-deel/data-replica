-- stg_amplitude_events.sql

{{ config(
    materialized = 'view',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with source as (
    select * from {{ source('amplitude', 'events_100002313') }}
),

renamed as (
    select
        amplitude_id,
        device_id,
        session_id,
        country,
        event_properties:profile_id as profile_id,
        user_id,
        user_properties:account as account_id,
        user_properties:utm_source as utm_source,
        user_properties:utm_medium as utm_medium,
        user_properties:utm_campaign as utm_campaign,
        user_properties:utm_content as utm_content,
        user_properties:utm_term as utm_term,
        event_time
    from source
)

select * from renamed

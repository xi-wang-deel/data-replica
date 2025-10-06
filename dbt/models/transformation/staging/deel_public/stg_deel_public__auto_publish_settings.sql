-- stg_deel_public__auto_publish_settings.sql

{{
 config(
   materialized = 'view',
   schema = 'deel_public',
   tags = ['hourly']
 )
}}

with final as (
    select
        -- IDs
        id::string as auto_publish_settings_id,
        payroll_event_id,
        legal_entity_id,
        toggled_by_user_id,
        public_id,


        -- Strings
        publishing_type,
        array_to_string(errors_list, ', ') as errors_list,
        timezone,


        --Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        timestamp_ntz_from_parts(date::date, replace(time::string, 'Z', '')::time) as timezone_scheduled_publish,
        published_at::timestamp_tz as published_at,
        run_at::timestamp_tz as run_at,
        notified_at::timestamp_tz as notified_at,
        publish_date_utc::timestamp_tz as expected_auto_published_date,


        --Booleans
        is_active
    from {{ source('deel_public_stream', 'auto_publish_settings') }}
    where "_meta/op" != 'd'
)

select *
from final

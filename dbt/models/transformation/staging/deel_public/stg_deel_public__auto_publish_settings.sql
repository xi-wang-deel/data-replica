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
        id::string as id,
        payroll_event_id,
        legal_entity_id,
        toggled_by_user_id,
        public_id,


        -- Strings
        publishing_type,
        array_to_string(errors_list, ', ') as errors_list,
        timezone,


        --Timestamps
        created_at,
        updated_at,
        timestamp_ntz_from_parts(date::date, time::time) as timezone_scheduled_publish,
        published_at,
        run_at,
        notified_at,
        publish_date_utc as expected_auto_published_date,


        --Booleans
        is_active
    from {{ source('deel_public', 'auto_publish_settings') }}
    where _fivetran_deleted = false
)

select *
from final

-- pipeline_error
where payroll_event_id is not null

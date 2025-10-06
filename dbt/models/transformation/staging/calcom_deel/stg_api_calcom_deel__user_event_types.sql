-- stg_api_calcom_deel__user_event_types.sql

{{
  config(
    materialized = 'view',
    schema = 'calcom',
    unique_key = 'event_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        event_id,
        event_owner_id as calcom_user_id,

        -- Strings
        event_title,
        event_description,
        event_slug,
        minimum_booking_notice as min_booking_notice,
        _audit_created_by as created_by_user,
        --Integers
        event_length as event_length_minutes,

        --Booleans
        is_instant_event::boolean as is_instant_event,

        -- Dates
        extracted_date as data_extracted_at,

        -- Timestamps
        _audit_created_date as audit_created_at

    from {{ source('api', 'cal_user_event_types') }}
    --API Airflow ingest generates duplicates on each run
    where
        data_extracted_at = (select max(extracted_date) from {{ source('api', 'cal_user_event_types') }})
        and event_id not in (1383206, 1390385)
)

select *
from final

-- stg_api_calcom_deel__slots.sql

{{
  config(
    materialized = 'view',
    schema = 'calcom',
    unique_key = 'slot_unique_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['event_id', 'time']) }} as slot_unique_id, --unique key between a given event and the time of date a slot if configured to it
        event_id,

        -- Strings
        _audit_created_by as created_by_user,
        to_char(date_trunc(minute, to_timestamp_tz(time)), 'HH24:MI:SS') as slot_hour_minute,

        -- Dates
        date as slot_date,
        extracted_date as data_extracted_at,

        -- Timestamps
        date_trunc(minute, to_timestamp_tz(time)) as slot_start_at,
        _audit_created_date as audit_created_at

    from {{ source('api', 'cal_slots') }}
    --API Airflow ingest generates duplicates on each run
    where data_extracted_at = (select max(extracted_date) from {{ source('api', 'cal_slots') }})
)

select *
from final
-- qualify on unique key to hotfix, dupes to be investigated
qualify row_number() over (partition by slot_unique_id order by data_extracted_at desc) = 1

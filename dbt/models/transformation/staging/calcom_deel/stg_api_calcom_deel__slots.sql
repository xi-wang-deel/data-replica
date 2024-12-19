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
        to_char(to_timestamp(time, 'YYYY-MM-DD"T"HH24:MI:SS.FF3"Z"'), 'YYYY-MM-DD HH24:MI:SS.FF3') as slot_time,
        _audit_created_by as created_by_user,
        -- Dates
        date as slot_date,
        extracted_date as data_extracted_date,

        -- Timestamps
        _audit_created_date as audit_created_at

    from {{ source('api', 'cal_slots') }}
    --API Airflow ingest generates duplicates on each run
    qualify row_number() over (partition by slot_unique_id order by audit_created_at desc) = 1
)

select *
from final

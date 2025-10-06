-- stg_deel_payroll_qa_runs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_payroll_qa',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_qa_run_id,
        payroll_event_id,
        public_id,

        -- Strings
        overruled_flags_count,
        solved_flags_count,
        last_report_flags_count,
        pending_flags_count,
        fixed_flags_count,
        qa_type,
        aggregator_alias,


        -- Numerics
        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(metadata::varchar) as metadata

    from {{ source('deel_payroll_qa_stream', 'runs') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final

-- stg_deel_public__async_tasks.sql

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
        id as async_task_id,
        public_id,
        profile_id,

        -- Strings
        description as task_description,
        type as task_type,
        status as task_status,

        /* Obtaining the payroll ID for each type of task related to a payroll run */
        case
            when (
                type = 'EOR_PAYROLL_REPORT_GENERATION'
                or type = 'SIGNING_BONUS_REPORT'
                or type = 'TERMINATIONS_REPORT'
                or type = 'ADJUSTMENTS_REPORT'
                or type = 'PAYR_EOR_TIME_OFF_REPORT'
                or type = 'TERMINATIONS_REPORT'
            )
                then payload['payrollEventIds'][0]::string
            when (
                type = 'GP_EXPENSE_REPORT'
                or type = 'GP_CONTRACT_DATA_CHANGES_REPORT'
            )
                then payload['payrollEvent']['id']::string
            when type = 'generateEORDeelG2NReport' then payload['payrollEventId']::string
        end as payroll_event_id,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        to_timestamp_ntz(started_at) as task_started_at,
        to_timestamp_ntz(ended_at) as task_ended_at,
        to_timestamp_ntz(created_at) as created_at,
        to_timestamp_ntz(updated_at) as updated_at

        -- Semi-structured data

    from
        {{ source('deel_public', 'async_tasks') }}

    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final

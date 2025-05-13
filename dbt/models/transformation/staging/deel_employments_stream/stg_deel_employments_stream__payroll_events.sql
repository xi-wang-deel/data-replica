-- stg_deel_employments_stream__payroll_events

{{
  config(
    materialized = 'view',
    schema = 'deel_employments_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as payroll_event_id,

        -- IDs
        payroll_schedule_id,
        payroll_calendar_id,
        global_ledger_log_id,
        payroll_settings_id,

        -- Strings
        payment_method,
        net_salaries_payer_type,
        client_report_file_key,
        action_state,
        state,
        reference,
        "_meta/op" as meta_op,
        name,
        type,
        description,

        -- Numerics
        created_by,
        current_version,
        updated_by,

        -- Booleans
        is_created_by_admin,
        is_approved_by_admin,
        is_eligible_for_pts_report,

        -- Dates
        end as payroll_event_end,
        "start" as payroll_event_start,

        -- Timestamps

        -- Semi-structured data
        metadata,

        -- Other
        flow_published_at,
        created_at,
        updated_at,
        lock

    from {{ source('deel_employment_stream', 'payroll_events') }}
    where "_meta/op" != 'd'
)

select *
from final

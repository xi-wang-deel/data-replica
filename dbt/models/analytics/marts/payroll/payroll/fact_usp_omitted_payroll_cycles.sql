-- fact_usp_omitted_payroll_cycles.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly'],
) }}

with omitted_events as (
    select
        pe.payroll_event_id,
        opel.payroll_tax_report_job_id,
        pe.payroll_event_type,
        opel.reason,
        opel.created_at as skipped_at,
        case
            when ptrj.status = 'REPORTED' then ptrj.updated_at
        end as reported_at,
        null as vendor,
        'employment' as source
    from {{ ref('stg_deel_employment_stream__omitted_payroll_event_logs') }} as opel
        inner join {{ ref('int_payroll_events') }} as pe
            on opel.payroll_event_id = pe.payroll_event_id
        inner join {{ ref('stg_deel_employment_stream__payroll_tax_report_jobs') }} as ptrj
            on opel.payroll_tax_report_job_id = ptrj.payroll_tax_report_job_id
    union all
    select
        pe.payroll_event_id,
        opel.payroll_tax_report_job_id,
        pe.payroll_event_type,
        opel.reason,
        opel.created_at as skipped_at,
        case
            when ptrj.status = 'REPORTED' then ptrj.updated_at
        end as reported_at,
        opel.vendor,
        'tax_filing' as source
    from {{ ref('stg_deel_tax_filing_stream__omitted_payroll_event_logs') }} as opel
        inner join {{ ref('int_payroll_events') }} as pe
            on opel.payroll_event_id = pe.payroll_event_id
        inner join {{ ref('stg_deel_tax_filing_stream__payroll_tax_report_jobs') }} as ptrj
            on opel.payroll_tax_report_job_id = ptrj.payroll_tax_report_job_id
),

final as (
    select
    -- IDs
    {{ dbt_utils.generate_surrogate_key([
      'oe.payroll_event_id',
      'oe.payroll_tax_report_job_id',
      'oe.source',
      'oe.reported_at'
    ]) }} as unique_key,
        oe.payroll_event_id,
        oe.payroll_tax_report_job_id,

        -- Strings
        oe.payroll_event_type,
        pe.cycle_action_state,
        oe.reason as omission_reason,
        oe.vendor,
        oe.source,

        -- Timestamps
        coalesce(pc.expected_pay_date, pe.cycle_end_date) as effective_pay_date,
        oe.skipped_at,
        oe.reported_at

    from omitted_events as oe
        inner join {{ ref('int_payroll_events') }} as pe
            on oe.payroll_event_id = pe.payroll_event_id
        inner join {{ ref('int_payroll_calendar_steps_mapped') }} as pc
            on pe.payroll_event_id = pc.payroll_event_id
    where
        pe.has_embedded_payroll_enabled = true
)

select *
from final

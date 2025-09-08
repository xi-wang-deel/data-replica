-- fact_time_tracking_timesheet_reports

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily']
  )
}}

with timesheet_reports as (
    select
        legal_entity_id,
        organization_id,
        date_trunc('month', event_timestamp) as reporting_month,
        count(distinct contract_id) as count_timesheet_contracts,
        count(distinct payroll_cycle_id) as count_timesheet_payroll_cycles,
        sum(iff(interpretation_category = 'summary', records_count, null)) as count_timesheet_summary_records,
        sum(iff(interpretation_category = 'late_approval', records_count, null)) as count_timesheet_late_approval_records,
        sum(iff(interpretation_category = 'on-call', records_count, null)) as count_timesheet_on_call_records
    from {{ ref('int_deel_hr_time_tracking_timesheet_reports') }}
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'legal_entity_id', 'reporting_month']) }} as unique_key,
        *
    from timesheet_reports
)

select *
from final

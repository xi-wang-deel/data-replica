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
    select * from {{ ref('int_deel_hr_time_tracking_timesheet_reports') }}
),

entity_revenue as (
    select
        tr.legal_entity_id,
        date_trunc('month', r.revenue_date) as revenue_month,
        sum(r.arr_in_usd) as entity_arr_in_usd
    from timesheet_reports as tr
        left join {{ ref ('fact_revenues') }} as r on tr.contract_id = r.contract_id
    group by 1, 2
),

aggregated as (
    select
        legal_entity_id,
        organization_id,
        date_trunc('month', event_timestamp) as reporting_month,

        -- product usage, entries processed
        count(distinct iff(interpretation_category = 'summary' and event_type = 'entries_processed', contract_id, null))
            as count_timesheet_summary_contracts,
        count(distinct iff(interpretation_category = 'late_approval' and event_type = 'entries_processed', contract_id, null))
            as count_timesheet_late_approval_contracts,
        count(distinct iff(interpretation_category = 'on_call' and event_type = 'entries_processed', contract_id, null))
            as count_timesheet_on_call_contracts,
        sum(iff(interpretation_category = 'summary' and event_type = 'entries_processed', records_count, null)) as count_timesheet_summary_records,
        sum(iff(interpretation_category = 'late_approval' and event_type = 'entries_processed', records_count, null))
            as count_timesheet_late_approval_records,
        sum(iff(interpretation_category = 'on_call' and event_type = 'entries_processed', records_count, null)) as count_timesheet_on_call_records,

        -- report downloads
        sum(iff(interpretation_category = 'summary' and event_type = 'report_downloaded' and data_source = 'PRM_PORTAL', records_count, null))
            as count_timesheet_summary_prm_downloads,
        sum(iff(interpretation_category = 'summary' and event_type = 'report_downloaded' and data_source = 'ADMIN', records_count, null))
            as count_timesheet_summary_admin_downloads,
        sum(iff(interpretation_category = 'late_approval' and event_type = 'report_downloaded' and data_source = 'PRM_PORTAL', records_count, null))
            as count_timesheet_late_approval_prm_downloads,
        sum(iff(interpretation_category = 'late_approval' and event_type = 'report_downloaded' and data_source = 'ADMIN', records_count, null))
            as count_timesheet_late_approval_admin_downloads,
        sum(iff(interpretation_category = 'on_call' and event_type = 'report_downloaded' and data_source = 'PRM_PORTAL', records_count, null))
            as count_timesheet_on_call_prm_downloads,
        sum(iff(interpretation_category = 'on_call' and event_type = 'report_downloaded' and data_source = 'ADMIN', records_count, null))
            as count_timesheet_on_call_admin_downloads,

        -- product quality
        sum(iff(interpretation_category = 'summary' and event_type = 'failed_attempts', 1, null)) as count_timesheet_summary_failed_attempts,
        sum(iff(interpretation_category = 'summary' and event_type = 'generation_attempt', 1, null)) as count_timesheet_summary_generation_attempts,
        sum(iff(interpretation_category = 'late_approval' and event_type = 'failed_attempts', 1, null))
            as count_timesheet_late_approval_failed_attempts,
        sum(iff(interpretation_category = 'late_approval' and event_type = 'generation_attempt', 1, null))
            as count_timesheet_late_approval_generation_attempts,
        sum(iff(interpretation_category = 'on_call' and event_type = 'failed_attempts', 1, null)) as count_timesheet_on_call_failed_attempts,
        sum(iff(interpretation_category = 'on_call' and event_type = 'generation_attempt', 1, null)) as count_timesheet_on_call_generation_attempts


    from timesheet_reports
    group by all
),

joined as (
    select
        a.*,
        er.entity_arr_in_usd
    from aggregated as a
        left join entity_revenue
            as er on a.legal_entity_id = er.legal_entity_id
        and a.reporting_month = er.revenue_month
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'legal_entity_id', 'reporting_month']) }} as unique_key,
        *
    from joined
)

select *
from final

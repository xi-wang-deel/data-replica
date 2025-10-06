-- deel_dsp_payroll_pto_report.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'customer_analytics',
    tags = ['daily']
) }}

with dsp_report_base as (
    select *
    from {{ ref('amazon_dsp_report_base') }}
),

cycle_date_base as (
    select distinct
        wp.payslip_id,
        wp.contract_id,
        wp.cycle_start_date,
        wp.cycle_end_date
    from {{ source('ddd_payroll', 'fact_worker_payslips_source') }} as wp
        inner join dsp_report_base as drb
            on
                drb.contract_id = wp.contract_id
                and wp.payslip_status = 'published'
),

taa_data_base as (
    select
        ss.shift_id,
        ss.contract_id,
        ss.description as leave_type,
        ss.shift_date,
        ss.summary['totalPayableHours']::float as leave_hours_taken,
        ss.effective_date
    from {{ ref('stg_deel_time_and_attendance__shifts') }} as ss
    where
        ss.description not ilike 'RTDA%'
        and ss.description is not null
        and ss.source != 'DEEL_TIME_TRACKING'
),

taa_data_by_cycle as (
    select
        cyc.payslip_id,
        taa.shift_id,
        taa.contract_id,
        taa.leave_type,
        taa.shift_date,
        taa.leave_hours_taken,
        taa.effective_date,
        cyc.cycle_start_date,
        cyc.cycle_end_date
    from taa_data_base as taa
        inner join cycle_date_base as cyc
            on
                taa.contract_id = cyc.contract_id
                and taa.shift_date::date between cyc.cycle_start_date and cyc.cycle_end_date
),

taa_data_aggregated_by_cycle as (
    select
        payslip_id,
        contract_id,
        cycle_start_date,
        cycle_end_date,
        leave_type,
        sum(leave_hours_taken) as leave_hours_taken
    from taa_data_by_cycle
    group by all
),

final as (
    select
        drb.dsp_country,
        drb.company_name,
        drb.business_unit_code,
        drb.dsp_short_code,
        drb.delivery_station,
        drb.contract_id,
        drb.transporter_id,
        drb.legal_last_name,
        drb.legal_first_name,
        drb.job_title,
        drb.city,
        drb.start_date,
        drb.years_of_service,
        drb.position_status,

        wp.payslip_id,
        wp.cycle_start_date,
        wp.cycle_end_date,

        taa.leave_type,
        -- leave_balance,
        taa.leave_hours_taken
        -- leave_accrual

    from dsp_report_base as drb
        left join {{ source('ddd_payroll', 'fact_worker_payslips_source') }} as wp
            on
                drb.contract_id = wp.contract_id
                and wp.payslip_status = 'published'
        left join taa_data_aggregated_by_cycle as taa
            on wp.payslip_id = taa.payslip_id
)

select *
from final
where leave_hours_taken is not null
order by contract_id

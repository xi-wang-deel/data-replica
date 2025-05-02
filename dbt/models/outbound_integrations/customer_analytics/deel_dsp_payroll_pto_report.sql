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
        wp.cycle_end_date

        -- All fields are TBD until we get time and ingestion data
        -- leave_type,
        -- leave_balance,
        -- leave_taken,
        -- leave_accrual

    from dsp_report_base as drb
        left join {{ ref('fact_worker_payslips_source') }} as wp
            on
                drb.contract_id = wp.contract_id
                and wp.payslip_status = 'published'
)

select *
from final
order by contract_id

-- gross_to_net_payroll_reports.sql

{{
  config(
    materialized = 'table',
    unique_key = 'g2n_report_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with count_g2n_employees as (
    select
        g2n_report_id,
        count(distinct contract_oid) as total_employees
    from {{ ref('stg_deel_public__g2n_report_items') }}
    where deleted_at is null
    group by 1
),

final as (
    select
        -- IDs
        g2n.g2n_report_id,
        g2n.payroll_event_id,
        g2n.client_legal_entity_id,
        g2n.payroll_event_external_id,
        g2n.icp_country_id,
        g2n.updater_id,

        -- Strings

        -- Numerics
        g2n.total_cost,
        g2n.number_of_validations,
        g2n.net_salaries,
        g2n.liabilities,
        g2n.total_paid_through_deel,
        g2n.number_of_errors,
        g2n_employee.total_employees,

        -- Booleans
        g2n.has_blocking_errors,

        -- Dates

        -- Timestamps
        g2n.work_cycle_start,
        g2n.work_cycle_end,
        g2n.pay_date,
        g2n.created_at,
        g2n.deleted_at,
        g2n.updated_at
    from {{ ref('stg_deel_public__g2n_report') }} as g2n
        left join count_g2n_employees as g2n_employee
            on g2n.g2n_report_id = g2n_employee.g2n_report_id
)

select *
from final

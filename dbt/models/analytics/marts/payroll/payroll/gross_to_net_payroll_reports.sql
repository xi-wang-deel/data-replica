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

with g2n_report as (
    select * from {{ ref('int_g2n_reports') }}
),

final as (
    select
        -- IDs
        g2n.g2n_report_id,
        g2n.client_legal_entity_id,
        g2n.payroll_event_external_id,
        g2n.icp_country_id,
        g2n.updater_id,

        -- Strings

        -- Numerics
        g2n.employer_cost,
        g2n.number_of_validations,
        g2n.net_salaries,
        g2n.liabilities,
        g2n.total_paid_through_deel,
        g2n.number_of_errors,
        g2n.g2n_total_employees,
        g2n.g2n_contracts_discrepancies,

        -- Booleans
        g2n.has_blocking_errors,

        -- Dates

        -- Timestamps
        g2n.work_cycle_start,
        g2n.work_cycle_end,
        g2n.pay_date,
        g2n.g2n_created_at,
        g2n.g2n_deleted_at,
        g2n.g2n_updated_at,
        row_number() over (partition by g2n.payroll_event_external_id order by g2n.g2n_created_at) as g2n_sequent_number
    from g2n_report as g2n
)

select *
from final

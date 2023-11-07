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

with final as (
    select
        -- IDs
        g2n_report_id,
        payroll_event_id,
        client_legal_entity_id,
        payroll_event_external_id,
        icp_country_id,
        updater_id,

        -- Strings

        -- Numerics
        total_cost,
        number_of_validations,
        net_salaries,
        liabilities,
        total_paid_through_deel,
        number_of_errors,

        -- Booleans
        has_blocking_errors,

        -- Dates

        -- Timestamps
        work_cycle_start,
        work_cycle_end,
        pay_date,
        created_at,
        deleted_at,
        updated_at
    from {{ ref('stg_deel_public__g2n_report') }}
)

select *
from final

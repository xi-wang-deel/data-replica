-- int_g2n_reports

{{
  config(
    materialized = 'table',
    unique_key = 'g2n_report_id',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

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
    select * from {{ ref('stg_deel_public__g2n_report') }}
),

count_g2n_employees as (
    select
        g2n_report_id,
        count(distinct contract_oid) as g2n_total_employees
    from {{ ref('stg_deel_public__g2n_report_items') }}
    where deleted_at is null
    group by g2n_report_id
),

-- Number of contracts with discrepancies in the customer payroll report and in the G2N generated
count_discrepancies as (
    select
        g2n_report_id,
        count_if(category = 'G2N_PAYROLL_REPORT_DISCREPANCIES') as g2n_contracts_discrepancies
    from {{ ref('stg_deel_public__g2n_report_validations') }}
    group by g2n_report_id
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
        g2n.total_cost as employer_cost,
        g2n.number_of_validations,
        g2n.net_salaries,
        g2n.liabilities,
        g2n.total_paid_through_deel,
        g2n.number_of_errors,
        g2n_employee.g2n_total_employees,
        case
            when g2n_employee.g2n_total_employees is null then discrepancies.g2n_contracts_discrepancies
            when g2n_employee.g2n_total_employees is not null and discrepancies.g2n_contracts_discrepancies is null then 0
            else discrepancies.g2n_contracts_discrepancies
        end as g2n_contracts_discrepancies,

        -- Booleans
        g2n.has_blocking_errors,

        -- Dates

        -- Timestamps
        g2n.work_cycle_start,
        g2n.work_cycle_end,
        g2n.pay_date,
        g2n.created_at as g2n_created_at,
        g2n.deleted_at as g2n_deleted_at,
        g2n.updated_at as g2n_updated_at
    from g2n_report as g2n
        left join count_g2n_employees as g2n_employee
            on g2n.g2n_report_id = g2n_employee.g2n_report_id
        left join count_discrepancies as discrepancies
            on g2n.g2n_report_id = discrepancies.g2n_report_id
)

select *
from final

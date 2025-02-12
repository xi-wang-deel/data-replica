-- int_g2n_reports.sql

{{
  config(
    materialized = 'table',
    unique_key = 'g2n_report_id',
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
    from {{ ref('int_g2n_report_items_flattened') }}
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

g2n_currency as (
    select
        le.legal_entity_id,
        country.currency_code as g2n_currency_code
    from {{ ref('int_legal_entity') }} as le
        inner join {{ ref('stg_seeds_countries') }} as country
            on le.country_code = country.alpha_2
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
        g2nc.g2n_currency_code,

        -- Numerics
        g2n.employer_cost,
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
        row_number() over (partition by g2n.payroll_event_external_id order by g2n.g2n_updated_at desc) as order_g2n_per_payroll_cycle,

        -- Booleans
        g2n.has_blocking_errors,

        -- Dates

        -- Timestamps
        g2n.work_cycle_start,
        g2n.work_cycle_end,
        g2n.pay_date,
        g2n.g2n_created_at,
        g2n.g2n_deleted_at,
        g2n.g2n_updated_at
    from g2n_report as g2n
        left join count_g2n_employees as g2n_employee
            on g2n.g2n_report_id = g2n_employee.g2n_report_id
        left join count_discrepancies as discrepancies
            on g2n.g2n_report_id = discrepancies.g2n_report_id
        left join g2n_currency as g2nc
            on g2n.client_legal_entity_id = g2nc.legal_entity_id
)

select *
from final

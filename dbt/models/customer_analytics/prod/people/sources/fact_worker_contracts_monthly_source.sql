-- fact_worker_contracts_monthly_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

/*

General Logic:

- List contracts as active on months between their start date and end date
- Populate the is_on_deel boolean based on the following logic:
  -  For IC and EOR, this boolean is always true
  -  For GP, this boolean is true from the date that the contract's first payroll cycle on Deel started
  -  For HRIS and CMOD, this boolean is true from the date that the contracts were uploaded to the Deel Platform
  -  For PEO, this boolean is true from the date that Deel PEO functionality started for the contract (typically corresponds to payroll)

 */

with date_spine as (

    select dateadd(month, seq4(), '1980-01-01 00:00:00') as month
    from table(generator(rowcount => 1200))

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['d.month', 'c.contract_id']) }} as unique_key,
        d.month,
        c.contract_oid as contract_id,
        c.contract_type,
        c.contract_category,
        c.deel_people_id,
        c.organization_uuid as organization_id,
        d.month >= date_trunc(month, c.on_deel_at) as is_on_deel,
        c.first_work_date,
        c.expected_end_date,
        c.actual_end_date,
        c.end_date
    from date_spine as d
        inner join {{ ref('ddd_int_worker_contracts') }} as c
            on d.month between date_trunc(month, c.first_work_date) and date_trunc(month, coalesce(c.end_date, current_date))
    where c.organization_id is not null

)

select *
from final

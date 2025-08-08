-- dim_deel_contracts.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with last_currency_exchange_rates as ( -- Getting the most recent exchange rate of every currency
    select * from {{ ref('int_forex') }}
    qualify row_number() over (partition by to_currency order by conversion_date desc) = 1
),

final as (
    select
        cs.contract_id, -- old contract_oid field
        cs.is_primary_employment,
        cs.contract_category,
        cs.job_title,
        cs.actual_end_date::date as actual_end_date,
        case
            when cs.contract_category = 'independent_contractor' then 'ic'
            when cs.contract_category = 'hris_direct_employee' then 'hris'
            when cs.contract_category = 'global_payroll' then 'gp'
            when cs.contract_category = 'hris_independent_contractor' then 'cmod'
            else cs.contract_category
        end as contract_type_main,
        cs.compensation_currency,
        cs.compensation_scale,
        cs.compensation_rate,
        case
            when cs.compensation_scale = 'annual' then cs.compensation_rate
            when cs.compensation_scale = 'monthly' then cs.compensation_rate * 12
            when (cs.compensation_scale = 'biweekly') then round(52.143 / 2 * cs.compensation_rate, 2) --1y= 52.143 weeks x 2 (copied from int_employment_terms)
            when cs.compensation_scale = 'semimonthly' then cs.compensation_rate * 24
            when cs.compensation_scale = 'daily' then round(260 * cs.compensation_rate, 2) --1y= 260 working days excluding public holidays (copied from int_employment_terms)
            when cs.compensation_scale = 'weekly' then round(52.143 * cs.compensation_rate, 2) --1y= 52.143 weeks (copied from int_employment_terms)
        end as base_annual_compensation,
        round(cs.compensation_rate / fx_t.fx_rate, 2) as estimated_usd_rate,

        case
            when cs.compensation_scale = 'annual' then estimated_usd_rate
            when cs.compensation_scale = 'monthly' then estimated_usd_rate * 12
            when (cs.compensation_scale = 'biweekly') then round(52.143 / 2 * estimated_usd_rate, 2) --1y= 52.143 weeks x 2 (copied from int_employment_terms)
            when cs.compensation_scale = 'semimonthly' then estimated_usd_rate * 24
            when cs.compensation_scale = 'daily' then round(260 * estimated_usd_rate, 2) --1y= 260 working days excluding public holidays (copied from int_employment_terms)
            when cs.compensation_scale = 'weekly' then round(52.143 * estimated_usd_rate, 2) --1y= 52.143 weeks (copied from int_employment_terms)
        end as estimated_usd_base_annual_compensation
    from
        {{ source('ddd_people', 'dim_worker_contracts_source') }} as cs
        left join last_currency_exchange_rates as fx_t
            on cs.compensation_currency = fx_t.to_currency
    where cs.organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
)

select *
from final

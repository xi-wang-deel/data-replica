-- int_ba_benefits_off_cycle_ingests

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with
fx_currency as (
    select
        i.from_currency,
        i.to_currency,
        i.fx_rate,
        c.alpha_2 as country_code_2
    from {{ ref('int_forex') }} as i
        inner join {{ ref('stg_seeds_countries') }} as c on i.to_currency = c.currency_code
    where
        i.conversion_date::date = current_date - interval '1 day'
        and i.from_currency = 'USD'

),

final as (
    select
        -- IDs
        o.off_cycle_ingests_id,
        o.contract_oid,
        o.benefit_id,

        -- Strings
        o.benefit_name,
        o.payroll_month,
        o.enrollment_status,
        o.type,
        o.status,
        o.country_code,
        fx.to_currency as currency,
        o.employee_selected_plan_name,
        o.employee_selected_provider_name,

        -- Numerics
        o.final_client_contribution as final_client_contribution_local,
        o.final_employee_contribution as final_employee_contribution_local,
        o.final_client_contribution / fx.fx_rate as final_client_contribution_usd,
        o.final_employee_contribution / fx.fx_rate as final_employee_contribution_usd,

        -- Booleans

        -- Dates

        -- Timestamps
        o.created_at,
        o.updated_at

        -- Semi-structured data

    from {{ ref('stg_deel_benefits__off_cycle_ingests') }} as o
        left join fx_currency as fx on o.country_code = fx.country_code_2
)

select *
from final

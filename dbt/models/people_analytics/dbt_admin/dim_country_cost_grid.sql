-- dim_country_cost_grid.sql

{{
    config(
        materialized = 'view',
        database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
        schema = 'admin',
        tags = ['people']
    )
}}


with final as (
    select
        country,
        country_code,
        coalesce(try_to_double(replace(estimated_employer_payroll_cost, '%', '')) / 100, 0) as estimated_employer_payroll_cost,
        try_to_decimal(benefits_plan_cost_in_usd) as annual_benefits_plan_cost_usd

    from {{ source('google_sheets_inhouse_ingestion', 'country_cost_grid') }}
)

select
    *,
    1 + estimated_employer_payroll_cost as flc_multiplier

from final

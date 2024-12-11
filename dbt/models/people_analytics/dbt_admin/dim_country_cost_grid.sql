-- dim_country_cost_grid.sql

{{
    config(
        materialized = 'view',
        database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
        schema = 'dbt_admin',
        tags = ['people']
    )
}}


with final as (
    select
        country,
        country_code,
        flc_multiplier,
        estimated_employer_payroll_cost,
        benefits_plan_cost_in_usd_ as annual_benefits_plan_cost_usd


    from {{ source('google_sheets', 'country_cost_grid') }}
)

select * from final

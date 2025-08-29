-- fact_salary_formula_configurations.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(['i.icp_id', 'fc.country', 'fc.experience_type']) }} as unique_key,
        i.icp_id,
        i.name as icp_name,
        fc.country,
        fc.experience_type,
        (fc.g2n_salary_formula is null or fc.g2n_salary_formula = '') as is_missing_g2n_salary_formula,
        boolor_agg(fcc.cycle_salary_formula is null or fcc.cycle_salary_formula = '') as is_missing_cycle_salary

    from {{ ref('stg_deel_payroll_g2n__salary_formula_configurations') }} as fc
        inner join {{ ref('stg_deel_public__icp_countries') }} as ic
            on fc.icp_country_id = ic.icp_country_id
        inner join {{ ref ('stg_deel_public__icps') }} as i
            on ic.icp_id = i.icp_id
        inner join {{ ref('stg_deel_payroll_g2n__salary_formula_cycle_configurations') }} as fcc
            on fc.salary_formula_configuration_id = fcc.salary_formula_configuration_id
    group by all

)

select
    *,
    is_missing_g2n_salary_formula or is_missing_cycle_salary as is_missing_formulas,
    iff(is_missing_formulas, 'MISSING FORMULAS', 'COMPLETE') as status
from final

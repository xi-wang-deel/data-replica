-- stg_deel_payroll_g2n__salary_formula_cycle_configurations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_g2n',
    unique_key = 'salary_formula_cycle_configuration_id',
    tags = ['hourly']
) }}



with final as (
    select

        -- IDs
        id as salary_formula_cycle_configuration_id,
        salary_formula_configuration_id,

        -- Strings
        payroll_cycle_frequency,
        cycle_salary_formula,
        cycle_salary_lexed_formula,
        salary_scale,

        -- Numerics
        -- Booleans
        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_g2n_stream', 'salary_formula_cycle_configurations') }}
    where "_meta/op" != 'd'
)

select *
from final

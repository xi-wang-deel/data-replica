-- stg_deel_payroll_g2n__salary_formula_configurations.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_g2n',
    unique_key = 'salary_formula_configuration_id',
    tags = ['hourly']
) }}



with final as (
    select

        -- IDs
        id as salary_formula_configuration_id,
        icp_country_id,

        -- Strings
        country,
        experience_type,
        g2n_salary_formula,
        g2n_salary_lexed_formula,

        -- Numerics
        -- Booleans
        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_g2n_stream', 'salary_formula_configurations') }}
    where "_meta/op" != 'd'
)

select *
from final

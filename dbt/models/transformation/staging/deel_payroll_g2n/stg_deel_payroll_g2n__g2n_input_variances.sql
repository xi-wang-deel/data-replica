-- stg_deel_payroll_g2n__g2n_input_variances.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_g2n',
    unique_key = 'g2n_input_variance_id',
    tags = ['hourly']
) }}


with final as (
    select

        -- IDs
        id as g2n_input_variance_id,
        g2n_report_id,
        payroll_event_id,
        contract_id,

        -- Strings
        category,
        sub_category,
        employee_status,
        status,

        -- Numerics
        g2n_value,
        input_value,
        difference,
        percentual_difference,

        -- Booleans

        -- Timestamps
        updated_at,
        created_at

        -- Semi-structured data

    from {{ source('deel_payroll_g2n', 'g2n_input_variances') }}
    where _fivetran_deleted = false
)

select *
from final

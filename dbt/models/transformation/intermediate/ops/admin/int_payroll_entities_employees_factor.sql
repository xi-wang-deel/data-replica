-- int_payroll_entities_employees_factor.sql

{{ config(
    materialized = 'view',
    schema = 'ops',
    tags = ['daily']
) }}

with final as (

    select
        -- Primary Key
        payroll_entities_employees_factor_id,

        -- IDs

        -- Strings

        -- Numerics
        employees_from,
        employees_to,
        factor_adjustment,

        -- Booleans

        -- Dates
        valid_from_date,
        valid_to_date,

        -- Timestamps
        data_ingested_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_google_sheets_deel__ops_payroll_entities_employees_factor') }}

)

select *
from final

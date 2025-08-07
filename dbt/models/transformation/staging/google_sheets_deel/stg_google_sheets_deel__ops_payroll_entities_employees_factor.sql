-- stg_google_sheets_deel__ops_payroll_entities_employees_factor

{{
  config(
    materialized = 'view',
    schema = 'staging_google_sheets_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key([
            'employees_from::number', 
            'coalesce(employees_to::number, 9999999)', 
            'valid_from_date::date'
        ]) }} as payroll_entities_employees_factor_id,

        -- Strings

        -- Numerics
        employees_from::number as employees_from,
        -- Set employees_to to 9,999,999 when NULL to represent unbounded upper range
        -- This ensures the upper limit is never found in practice
        coalesce(employees_to::number, 9999999) as employees_to,
        factor_adjustment::float as factor_adjustment,

        -- Booleans

        -- Dates
        valid_from_date::date as valid_from_date,
        -- Set valid_to_date to far future when NULL to represent ongoing validity
        coalesce(valid_to_date::date, '9999-12-31'::date) as valid_to_date,

        -- Timestamps
        inserted_at as data_ingested_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'ops_payroll_entities_employees_factor') }}
)

select *
from final

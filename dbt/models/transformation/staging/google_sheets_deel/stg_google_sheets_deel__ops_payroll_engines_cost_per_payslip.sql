-- stg_google_sheets_deel__ops_payroll_engines_cost_per_payslip

{{
  config(
    materialized = 'view',
    schema = 'staging_google_sheets_deel',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key([
            'country_code', 
            'company_name', 
            'to_varchar(coalesce(month_from, ''1900-01-01''))'
        ]) }} as payroll_engines_cost_per_payslip_id,

        -- IDs

        -- Strings
        country_code,
        company_name,

        -- Numerics
        cost_per_payslip::float as payroll_engine_cost_per_payslip,

        -- Booleans

        -- Dates
        to_date(to_varchar(coalesce(month_from, '1900-01-01'))) as month_from,
        to_date(to_varchar(coalesce(month_to, '9999-12-01'))) as month_to,

        -- Timestamps
        inserted_at as data_ingested_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'ops_payroll_engines_cost_per_payslip') }}
)

select * from final

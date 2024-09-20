-- stg_deel_employment__employment_payroll_settings

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as employment_payroll_settings_id,
        employment_id,
        payroll_settings_id,
        deleted_by::string as deleted_by_profile_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        /*
            keeping the deleted records to analyze deleted payroll settings in this source vs
             deleted records in employment.payroll_settings to compare
            It is temporary and the deleted records will be removed in stg file in short future
         */
        deleted_at::timestamp_ntz as deleted_at,
        iff(effective_date = '1970-01-01 00:00:00.000 +0000', created_at, effective_date)::timestamp_ntz as effective_date

        -- Semi-structured data

    from {{ source('deel_employment', 'employment_payroll_settings') }}
    where _fivetran_deleted = false
)

select *
from final

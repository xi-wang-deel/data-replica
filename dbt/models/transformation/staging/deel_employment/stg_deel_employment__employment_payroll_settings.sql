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
        iff(status = 'DEACTIVATED', updated_by, null) as deactivated_by_profile_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        iff(effective_date = '1970-01-01 00:00:00.000 +0000', created_at, effective_date)::timestamp_ntz as effective_date,
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,

        /* keeping the deleted records to track historical payroll settings by employment */
        deactivated_at::timestamp_ntz as deactivated_at

    from {{ source('deel_employment', 'employment_payroll_settings') }}
    where _fivetran_deleted = false
)

select *
from final

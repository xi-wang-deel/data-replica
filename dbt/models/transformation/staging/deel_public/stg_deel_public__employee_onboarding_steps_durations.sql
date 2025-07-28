-- stg_deel_public__employee_onboarding_steps_durations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        --ids
        id,

        -- Strings
        country,
        country_owner_email,

        -- numbers
        sign_contract,
        compliance_docs,
        start_date_buffer,
        additional_info,

        -- Booleans
        same_month_payment,
        disable_tax_info_review,

        --timestamps
        updated_at,
        created_at,
        deleted_at,
        _fivetran_deleted,
        _fivetran_synced

        --semi structured data

    from {{ source('deel_public', 'employee_onboarding_steps_durations') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final

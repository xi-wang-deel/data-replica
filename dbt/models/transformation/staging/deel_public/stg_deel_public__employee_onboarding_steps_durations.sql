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
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,
        deleted_at::timestamp_tz as deleted_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        flow_published_at::timestamp_tz as _fivetran_synced

        --semi structured data

    from {{ source('deel_public_stream', 'employee_onboarding_steps_durations') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final

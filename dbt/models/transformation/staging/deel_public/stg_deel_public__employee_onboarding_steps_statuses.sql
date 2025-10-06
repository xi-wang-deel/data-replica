-- stg_deel_public__employee_onboarding_steps_statuses.sql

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
        id as employee_onboarding_step_status_id,
        step_id as employee_onboarding_step_id,
        duration_id,

        -- Strings
        lower(status) as status,

        --timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        reverted_at::timestamp_tz as reverted_at

    from {{ source('deel_public_stream', 'employee_onboarding_steps_statuses') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final

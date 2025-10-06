-- stg_deel_public__eor_employee_onboarding_state_logs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id,
        onboarding_flow_id,
        actioner_user_id,
        next_status_id,
        previous_status_id,
        transition_step,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'eor_employee_onboarding_state_logs') }}
    where
        "_meta/op" != 'd'
)

select *
from final

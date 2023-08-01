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
        created_at,
        updated_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'eor_employee_onboarding_state_logs') }}
    where
        _fivetran_deleted = false
)

select *
from final

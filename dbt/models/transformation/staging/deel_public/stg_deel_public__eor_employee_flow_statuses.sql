-- stg_deel_public__eor_employee_flow_statuses.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        eor_employee_onboarding_flow_id,
        eor_employee_onboarding_status_id,
        {{ dbt_utils.generate_surrogate_key(['eor_employee_onboarding_flow_id', 'eor_employee_onboarding_status_id']) }} as unique_key
    from {{ source('deel_public_stream', 'eor_employee_flow_statuses') }}
    where "_meta/op" != 'd'
)

select *
from final

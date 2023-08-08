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
        eor_employee_onboarding_status_id
    from {{ source('deel_public', 'eor_employee_flow_statuses') }}
    where _fivetran_deleted = false
)

select *
from final

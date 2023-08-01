-- stg_deel_public__eor_employee_onboarding_statuses.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as status_id,
        country,
        friendly_name,
        updated_at,
        parent_id,
        name,
        created_at,
        deleted_at
    from {{ source('deel_public', 'eor_employee_onboarding_statuses') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final

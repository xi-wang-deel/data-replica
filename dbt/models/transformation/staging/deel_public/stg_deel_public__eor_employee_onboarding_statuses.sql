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
        updated_at::timestamp_tz as updated_at,
        parent_id,
        name,
        created_at::timestamp_tz as created_at,
        deleted_at::timestamp_tz as deleted_at
    from {{ source('deel_public_stream', 'eor_employee_onboarding_statuses') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final

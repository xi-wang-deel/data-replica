-- stg_deel_vms__hirer_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_vms',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as hirer_setting_id,
        organization_id,

        -- Strings
        app_experience,

        -- Timestamps
        first_job_created_at,
        created_at,
        updated_at

    from
        {{ source('deel_vms', 'hirer_settings') }}
    where
        _fivetran_deleted = false
)

select *
from final

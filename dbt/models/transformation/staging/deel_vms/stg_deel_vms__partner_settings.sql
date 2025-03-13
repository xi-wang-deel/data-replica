-- stg_deel_vms__partner_settings.sql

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
        id as partner_setting_id,
        organization_id,

        -- Strings
        app_experience,

        -- Timestamps
        created_at,
        updated_at

    from
        {{ source('deel_vms', 'partner_settings') }}
    where
        _fivetran_deleted = false
)

select *
from final

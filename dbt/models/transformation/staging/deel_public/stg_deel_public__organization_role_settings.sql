-- stg_deel_public__organization_role_settings.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (

    select
        -- IDs
        id::varchar as role_setting_id,
        role_id::varchar as role_id,
        organization_id::varchar as organization_id,

        -- Strings
        -- Numerics
        row_number() over (
            partition by role_setting_id
            order by dbt_valid_from
        ) as version_number,

        -- Booleans
        is_2fa_enabled as is_2fa_enforced,
        dbt_valid_to is null as is_most_recent_version,

        -- Dates
        -- Timestamps
        created_at::timestamp as role_setting_created_at,
        updated_at::timestamp as role_setting_updated_at,
        dbt_valid_from::timestamp as valid_from,
        dbt_valid_to::timestamp as valid_to,
        _fivetran_synced::timestamp as fivetran_synced_at

    from {{ ref('deel_public__organization_role_settings_snapshot') }}
    where _fivetran_deleted = false

)

select *
from final

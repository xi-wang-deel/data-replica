-- stg_deel_plugins_platform__integrations

{{
  config(
    materialized = 'view',
    schema = 'deel_plugins_platform',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['id', 'dbt_valid_to']) }} as unique_key,
        id as integration_id,
        oid as integration_oid,
        organization_id_old as integration_organization_id_old,
        installer_profile_id as integration_installer_profile_id,
        app_id as integration_app_id,
        deel_organization_id as integration_deel_organization_id,

        -- Strings
        integration_type,
        status as integration_status,

        -- Numerics

        -- Booleans
        _fivetran_deleted as integration_fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at as integration_updated_at,
        activated_at as integration_activated_at,
        created_at as integration_created_at,
        dbt_valid_from,
        dbt_valid_to,

        -- Semi-structured data
        settings as integration_settings,
        auth as integration_auth

        -- Other

    from {{ ref('deel_plugins_platform__integrations_snapshot') }}
    where _fivetran_deleted = false
)

select *
from final
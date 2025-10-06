-- stg_data_team__hr_integrations_map.sql

{{ config(
    materialized = 'view',
    schema = 'data_team',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as integration_id,
        old_id as old_integration_id,
        organizationreference as organization_id,

        -- Strings
        status,
        type,

        -- Timestamps
        createdat as created_at

    from {{ source('data_team', 'hr_integrations_map') }}
)

select *
from final

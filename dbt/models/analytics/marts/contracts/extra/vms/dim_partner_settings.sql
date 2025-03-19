-- dim_partner_settings.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['daily'],
) }}

with final as (
    select
        -- IDs
        partner_setting_id,
        organization_id,

        -- Strings
        app_experience,

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('stg_deel_vms__partner_settings') }}
)

select *
from final

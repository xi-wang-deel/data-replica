-- dim_hirer_settings.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['daily'],
) }}

with final as (
    select
        -- IDs
        hirer_setting_id,
        organization_id,

        -- Strings
        app_experience,

        -- Timestamps
        first_job_created_at
            as created_at,
        updated_at

    from {{ ref('stg_deel_vms__hirer_settings') }}
)

select *
from final

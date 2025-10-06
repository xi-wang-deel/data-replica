-- dim_hris_organization_demographic_configs.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with final as (

    select

        hris_organization_demographic_config_id,
        organization_id,
        demographic_option_type,
        is_enabled,
        is_all_selected,
        created_at,
        updated_at

    from {{ ref('int_deel_hr__hris_organization_demographic_configs') }}

)

select *
from final

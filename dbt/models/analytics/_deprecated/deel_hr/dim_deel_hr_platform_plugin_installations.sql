-- dim_deel_hr_platform_plugin_installations

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'deel_hr',
    tags = ['hourly'],
    enabled = false
    )
}}

with
final as (

    select
        unique_key,
        organization_id,
        app_status,
        integration_status,
        app_name,
        app_namespace,
        integration_type,
        is_installed,
        is_enabled,
        integration_created_at,
        integration_updated_at,
        integration_activated_at,
        organization_app_created_at,
        organization_app_updated_at

    from {{ ref('int_deel_hr_platform_plugin_installations') }}

)

select * from final

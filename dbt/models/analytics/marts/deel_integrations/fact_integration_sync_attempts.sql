-- fact_integration_sync_attempts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_integrations',
    tags = ['hourly']
) }}

with hr_sync_attempts as (

    select
        pk,
        sync_attempt_id,
        integration_id,
        organization_id,
        integration_name,
        integration_category,
        sync_resource_type,
        error_message,
        is_synced,
        is_error,
        sync_attempt_created_at,
        sync_attempt_updated_at

    from {{ ref('int_hr_integrations_sync_attempts') }}

),

accounting_sync_attempts as (

    select
        pk,
        sync_attempt_id,
        integration_id,
        organization_id,
        integration_name,
        integration_category,
        sync_resource_type,
        error_message,
        is_synced,
        is_error,
        sync_attempt_created_at,
        sync_attempt_updated_at

    from {{ ref('int_accounting_integrations_sync_attempts') }}
    where invoice_id is not null

),

final as (

    select *
    from hr_sync_attempts
    union all
    select *
    from accounting_sync_attempts

)

select * from final

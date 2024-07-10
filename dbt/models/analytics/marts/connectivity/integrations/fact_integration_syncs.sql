-- fact_integration_syncs.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_integrations',
    tags = ['hourly']
) }}

with syncs as (

    select
        sync_id,
        resource_id,
        integration_id,
        organization_id,
        external_employee_id,
        raw_external_employee_id,
        legal_entity_id,
        integration_name,
        integration_category,
        sync_status,
        sync_item,
        error_message,
        error_type,
        is_synced,
        is_error,
        is_gp_resource,
        false as is_invoice,
        false as is_gl,
        is_deleted,
        sync_created_at

    from {{ ref('int_integration_syncs') }}

),

accounting_syncs as (

    select
        sync_id,
        resource_id,
        integration_id,
        organization_id,
        null as external_employee_id,
        null as raw_external_employee_id,
        null as legal_entity_id,
        integration_name,
        integration_category,
        sync_status,
        sync_item,
        error_message,
        error_type,
        is_synced,
        is_error,
        false as is_gp_resource,
        is_invoice,
        is_gl,
        is_deleted,
        sync_created_at

    from {{ ref('int_accounting_integration_syncs') }}

),

final as (

    select *
    from syncs
    union all
    select *
    from accounting_syncs

)

select *
from final

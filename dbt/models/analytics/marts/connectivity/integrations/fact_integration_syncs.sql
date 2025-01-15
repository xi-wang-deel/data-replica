-- fact_integration_syncs.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

with final as (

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
        error_category,
        error_type,
        error_message,
        is_synced,
        is_error,
        is_gp_resource,
        is_invoice,
        is_gl,
        is_deleted,
        has_solution,
        sync_created_at

    from {{ ref('int_integration_syncs_unioned') }}

)

select *
from final

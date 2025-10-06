-- fact_integration_syncs.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

with syncs as (

    select *
    from {{ ref('int_integration_syncs_unioned') }}

),

syncs_with_gp_entities as (

    select
        syncs.*,
        coalesce(gp_entities.is_payroll_entity_setting_active, false) as has_active_gp_setting
    from syncs
        left join {{ ref('dim_gp_entities') }} as gp_entities
            on syncs.legal_entity_id = gp_entities.payroll_legal_entity_id

),

final as (

    select
        sync_id,
        resource_id,
        integration_id,
        organization_id,
        external_employee_id,
        raw_external_employee_id,
        legal_entity_id,
        contract_id,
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
        has_active_gp_setting,
        is_invoice,
        is_gl,
        is_deleted,
        has_solution,
        sync_created_at
    from syncs_with_gp_entities
    where
        legal_entity_id is null
        or has_active_gp_setting = true  -- only include if GP setting is active

)

select *
from final

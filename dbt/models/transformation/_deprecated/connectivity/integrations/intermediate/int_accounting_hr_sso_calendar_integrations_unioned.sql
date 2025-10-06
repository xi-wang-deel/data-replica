-- int_accounting_hr_sso_calendar_integrations_unioned.sql

{{
  config(
    materialized = 'table',
    unique_key = 'surrogate_key',
    schema = 'product',
    tags = ['hourly'],
    enabled = false
  )
}}

-- DEPRECATED: DO NOT USE!
with hr_int_history as (
    select *
    from {{ ref('int_hr_integrations') }}
),

acc_int_history as (
    select *
    from {{ ref('stg_deel_accounting__integrations') }}
),

-- MS Teams, JIRA integrations
integrations_from_integrations_service as (
    select
        integration_uuid,
        organization_id,
        integration_name as type,
        case
            when integration_name = 'microsoft teams' then 'company communications'
            when integration_name = 'jira' then 'sso'
        end as category,
        is_fivetran_deleted,
        is_notification_plugin_enabled,
        integration_created_at,
        integration_updated_at,
        case
            when integration_name = 'microsoft teams' and is_notification_plugin_enabled = true then integration_activated_at
            when integration_name != 'microsoft teams' then integration_activated_at
        end as activated_at,
        integration_deleted_at
    from {{ ref('int_integration_schemas_mapped') }}
    where integration_name in ('microsoft teams', 'jira')
),

carta as (
    select
        integration_id,
        organization_id,
        integration_name as type,
        'equity' as category,
        integration_created_at,
        integration_activated_at,
        integration_deleted_at
    from {{ ref('int_integrations_base') }}
    where integration_name in ('carta')
),

profile_organization as (
    select *
    from {{ ref('base_profile_organization_mapping') }}
),

-- some org_ids were missing in the source table due to migration on postgres
acc_int_history_enriched as (
    select
        acc_int_history.*,
        coalesce(
            acc_int_history.organization_id,
            profile_organization.organization_id
        ) as organization_id_enriched
    from acc_int_history
        left join profile_organization
            on acc_int_history.creator_profile_id = profile_organization.profile_id
),

sso_int_history as (
    select *
    from {{ ref('stg_deel_public__organization_custom_domains') }}
    where sso_type is not null
),

calendar_int_history as (
    select
        *,
        count_times_link_used > 0 as is_active
    from {{ ref('stg_deel_integrations__calendar_usage') }}
),

int_union as (
    select
        integration_id::varchar as integration_id,
        creator_profile_id,
        organization_id,
        type,
        status,
        sync_status,
        category,
        is_time_off_plugin_enabled,
        is_enabled_notification_plugin,
        is_adjustment_pending_for_approval_enabled,
        is_contract_amendment_ready_to_sign_enabled,
        is_adjustment_contract_ready_to_sign_enabled,
        created_at,
        updated_at,
        deleted_at,
        case
            when
                type = 'slack' and (is_enabled_notification_plugin = true or is_provisioning_enabled = true or is_org_using_workflow = true)
                then activated_at
            when type != 'slack' then activated_at
        end as activated_at
    from hr_int_history
    union all
    select
        integration_id::varchar as integration_id,
        creator_profile_id,
        organization_id_enriched as organization_id,
        type,
        status,
        null as sync_status,
        category,
        null as is_time_off_plugin_enabled,
        null as is_enabled_notification_plugin,
        null as is_adjustment_pending_for_approval_enabled,
        null as is_contract_amendment_ready_to_sign_enabled,
        null as is_adjustment_contract_ready_to_sign_enabled,
        created_at,
        updated_at,
        deleted_at,
        activated_at
    from acc_int_history_enriched
    union all
    -- different logic for sso as dev table not built for integration
    select
        custom_domain_id::varchar as integration_id,
        null as creator_profile_id,
        organization_id,
        sso_type as type,
        'ready' as status,
        null as sync_status,
        'sso' as category,
        null as is_time_off_plugin_enabled,
        null as is_enabled_notification_plugin,
        null as is_adjustment_pending_for_approval_enabled,
        null as is_contract_amendment_ready_to_sign_enabled,
        null as is_adjustment_contract_ready_to_sign_enabled,
        dbt_valid_from as created_at,
        updated_at,
        dbt_valid_to as deleted_at,
        null as activated_at
    from sso_int_history
    union all
    select
        calendar_usage_id::varchar as integration_id,
        null as creator_profile_id,
        organization_id,
        'calendar' as type,
        null as status,
        null as sync_status,
        'calendar' as category,
        null as is_time_off_plugin_enabled,
        null as is_enabled_notification_plugin,
        null as is_adjustment_pending_for_approval_enabled,
        null as is_contract_amendment_ready_to_sign_enabled,
        null as is_adjustment_contract_ready_to_sign_enabled,
        created_at as created_at,
        updated_at,
        -- source table does not have deleted_at
        null as deleted_at,
        -- assume created_at is when the integration was activated (if integration is active), until we track historical changes
        iff(is_active, created_at, null) as activated_at
    from calendar_int_history
    union all
    select
        integration_uuid::varchar as integration_id,
        null as creator_profile_id,
        organization_id,
        type,
        null as status,
        null as sync_status,
        category,
        null as is_time_off_plugin_enabled,
        is_notification_plugin_enabled as is_enabled_notification_plugin,
        null as is_adjustment_pending_for_approval_enabled,
        null as is_contract_amendment_ready_to_sign_enabled,
        null as is_adjustment_contract_ready_to_sign_enabled,
        integration_created_at as created_at,
        integration_updated_at as updated_at,
        integration_deleted_at as deleted_at,
        activated_at
    from integrations_from_integrations_service
    union all
    select
        integration_id::varchar as integration_id,
        null as creator_profile_id,
        organization_id,
        type,
        null as status,
        null as sync_status,
        category,
        null as is_time_off_plugin_enabled,
        null as is_enabled_notification_plugin,
        null as is_adjustment_pending_for_approval_enabled,
        null as is_contract_amendment_ready_to_sign_enabled,
        null as is_adjustment_contract_ready_to_sign_enabled,
        integration_created_at as created_at,
        integration_created_at as updated_at,
        integration_deleted_at as deleted_at,
        integration_activated_at as activated_at
    from carta

),

final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['integration_id', 'type', 'created_at']) }} as surrogate_key,

        -- Foreign Keys
        integration_id,
        creator_profile_id,
        organization_id,

        -- Strings
        type,
        status,
        sync_status,
        category,

        -- Booleans
        is_time_off_plugin_enabled,
        is_enabled_notification_plugin,
        is_adjustment_pending_for_approval_enabled,
        is_contract_amendment_ready_to_sign_enabled,
        is_adjustment_contract_ready_to_sign_enabled,

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,
        activated_at
    from int_union
)

select *
from final

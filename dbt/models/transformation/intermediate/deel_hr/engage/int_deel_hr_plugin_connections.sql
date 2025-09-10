-- int_deel_hr_plugin_connections

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'deel_hr',
    tags = ['daily', 'plugins']
  )
}}

with billing as (
    select * from {{ ref('stg_deel_public__engage_billing') }} -- no filter to include historical records
),

legacy_plugin_installations as (
    select
        billing.committed_until_cycle_at as billing_committed_until_cycle_at,
        billing.created_at as billing_created_at,
        billing.engage_billing_id as billing_engage_id,
        billing.planned_stop_on_cycle_at as billing_planned_stop_on_cycle_at,
        billing.status_changed_at as billing_status_changed_at,
        billing.legacy_enabled as billing_plugins_enabled,
        installations.organization_id,
        installations.plugin_id,
        installations.plugin_installation_id,
        plugins.app_id,
        plugins.app_name,
        case
            when installations.install_status = 'GOO' then 'active'
            when installations.install_status = 'CLO' then 'uninstalled'
            when installations.install_status = 'TRI' then 'trial'
            when installations.install_status = 'EXP' then 'expired'
        end as status,
        iff(status in ('expired', 'uninstalled'), billing.status_changed_at, null)::date as plugin_end_date,
        coalesce(installations.install_status = 'GOO', false) as is_app_active

    from {{ ref('stg_deel_hr__plugin_installations') }} as installations
        left join {{ ref('stg_deel_hr__plugins') }} as plugins
            on installations.plugin_id = plugins.plugin_id
        left join billing as billing
            on installations.organization_id = billing.organization_id
    where billing.dbt_valid_to is null -- maintain legacy logic
),


platform_plugins as (
    select
        pp.unique_key,
        iff(
            pp.is_app_active and pp.is_slack_integration_installed and b.platform_enabled, 'active', null
        ) as status,
        pp.app_id,
        pp.app_name,
        pp.organization_id,
        pp.is_app_active,
        pp.is_slack_integration_installed,

        -- billing
        b.platform_enabled as billing_plugins_enabled, -- Platform features are only available if platform_enabled is true
        b.created_at as billing_created_at,
        b.status_changed_at as billing_status_changed_at,
        b.committed_until_cycle_at as billing_committed_until_cycle_at,
        b.planned_stop_on_cycle_at as billing_planned_stop_on_cycle_at,
        iff(
            pp.is_current_record and b.dbt_valid_to is null,
            true, false
        ) as is_current_record,
        greatest(pp.row_combination_valid_from, b.dbt_valid_from) as row_combination_valid_from,
        least({{ coalesce_to_infinity('pp.row_combination_valid_to') }}, {{ coalesce_to_infinity('b.dbt_valid_to') }}) as row_combination_valid_to

    from {{ ref('int_deel_hr_platform_plugin_activity') }} as pp -- full history snapshot of platform plugins
        left join billing as b on
            pp.organization_id = b.organization_id
            and pp.row_combination_valid_from < {{ coalesce_to_infinity('b.dbt_valid_to') }}
            and b.dbt_valid_from < {{ coalesce_to_infinity('pp.row_combination_valid_to') }}
),

unioned_plugins as (
    select
        plugin_installation_id::varchar as plugin_installation_id,
        status,
        plugin_id::varchar as plugin_id,
        app_name,
        organization_id,
        billing_plugins_enabled,
        billing_planned_stop_on_cycle_at,
        billing_committed_until_cycle_at,
        billing_status_changed_at,
        billing_created_at,
        coalesce(billing_status_changed_at, billing_created_at) as row_combination_valid_from,
        plugin_end_date as row_combination_valid_to,
        true as is_current_record,
        is_app_active,
        'legacy_plugins' as plugin_type,

        -- platform specific fields
        null as is_slack_integration_installed

    from legacy_plugin_installations

    union all

    select
        unique_key as plugin_installation_id,
        status,
        app_id::varchar as plugin_id,
        app_name,
        organization_id,
        billing_plugins_enabled,
        billing_status_changed_at,
        billing_planned_stop_on_cycle_at,
        billing_committed_until_cycle_at,
        billing_created_at,
        row_combination_valid_from,
        row_combination_valid_to,
        is_current_record,
        is_app_active,
        'platform_plugins' as plugin_type,

        -- platform specific fields
        is_slack_integration_installed

    from platform_plugins

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'plugin_id', 'row_combination_valid_to']) }} as unique_key,
        *
    from unioned_plugins
)

select *
from final

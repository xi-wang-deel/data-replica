-- int_deel_engage_plugin_connections.sql

{{
  config(
    materialized = 'table',
    unique_key = 'plugin_installation_id',
    schema = 'deel_engage',
    tags = ['hourly']
  )
}}

with deel_engage_plugin_installations as (
    select
        billing.committed_until_cycle_at,
        billing.created_at,
        billing.engage_billing_id,
        billing.planned_stop_on_cycle_at,
        billing.status_changed_at,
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
        end as status
    from
        {{ ref('stg_deel_engage__plugin_installations') }} as installations
        left join {{ ref('stg_deel_engage__plugins') }} as plugins
            on installations.plugin_id = plugins.plugin_id
        left join {{ ref('stg_deel_public__engage_billing') }} as billing
            on installations.organization_id = billing.organization_id
),

final as (
    select
        plugin_installation_id,
        organization_id,
        plugin_id,
        app_name,
        status,
        created_at,
        planned_stop_on_cycle_at,
        committed_until_cycle_at,
        iff(status in ('expired', 'uninstalled'), status_changed_at, null)::date as plugin_end_date,
        coalesce(status = 'active', false) as is_active
    from
        deel_engage_plugin_installations
)

select *
from final

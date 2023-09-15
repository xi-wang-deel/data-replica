-- int_deel_engage_plugin_connections.sql

{{
  config(
    materialized = 'table',
    unique_key = 'plugin_installation_id',
    schema = 'deel_engage',
    tags = ['hourly']
  )
}}

with final as (
    select
        ac.app_connection_id,
        rc.deel_organization_id,
        ap.app_id,
        ap.app_name,
        ac.created_at,
        ac.trial_ends_at,
        iff(ac.status in ('expired', 'uninstalled'), ac.last_sync_finished_at, null)::date as plugin_end_date,
        coalesce(ac.status = 'active', false) as is_active,
        case
            when ac.status = 'GOO' then 'active'
            when ac.status = 'CLO' then 'uninstalled'
            when ac.status = 'TRI' then 'trial'
            when ac.status = 'EXP' then 'expired'
        end as status
    from
        {{ ref('stg_roots_engage__app_connection') }} as ac
        left join {{ ref('stg_roots_engage__app_credentials') }} as ap
            on ap.app_credential_id = ac.app_credentials_id
        left join {{ ref('stg_roots_engage__company') }} as rc
            on rc.company_id = ac.company_id
--     where rc.deel_organization_id is not null
)


-- commenting this out because there are customers with records in the Deel db engage tables that don't have corresponding data in the Roots engage db 
-- we are going to start enforcing that every active Roots customer attach a Deel account, and create a Deel account if they don't have one, so eventually we will switch back

-- deel_engage_plugin_installations as (
--     select
--         pi.plugin_installation_id,
--         pi.organization_id,
--         p.app_id,
--         pi.plugin_id,
--         p.app_name,
--         case
--             when pi.install_status = 'GOO' then 'active'
--             when pi.install_status = 'CLO' then 'uninstalled'
--             when pi.install_status = 'TRI' then 'trial'
--             when pi.install_status = 'EXP' then 'expired'
--         end as status,
--         coalesce(status = 'active', false) as is_active
--     from
--         {{ ref('stg_deel_engage__plugin_installations') }} as pi
--         left join {{ ref('stg_deel_engage__plugins') }} as p
--             on p.plugin_id = pi.plugin_id
-- ),

-- final as (
--     select
--         de.plugin_installation_id,
--         de.organization_id,
--         de.plugin_id,
--         de.app_name,
--         de.status,
--         de.is_active,
--         r.created_at,
--         r.trial_ends_at,
--         r.last_sync_finished_at,
--         iff(de.status in ('expired', 'uninstalled'), r.last_sync_finished_at, null)::date as plugin_end_date
--     from
--         deel_engage_plugin_installations as de
--         left join roots_plugin_connections as r
--             on r.deel_organization_id = de.organization_id
--             and r.app_id = de.app_id
-- )

select *
from final

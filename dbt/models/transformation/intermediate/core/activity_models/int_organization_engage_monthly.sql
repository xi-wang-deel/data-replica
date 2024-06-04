-- int_organization_engage_monthly.sql

{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('dim_date') }}
    where date <= current_date()
),

plugin_connections as ( -- getting plugin connection data, and filtering out inactive plugins
    select
        organization_id,
        plugin_installation_id,
        date_trunc(month, created_at) as created_at,
        date_trunc(month, plugin_end_date) as plugin_end_date
    from {{ ref('int_deel_engage_plugin_connections') }}
    where created_at is not null and status = 'active'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date_base.date', 'connections.organization_id']) }} as unique_key,
        'hris_people_software' as business_unit,
        'eng' as primary_product_code,
        date_base.date,
        coalesce(connections.organization_id::text, 'no_organization_attributed') as organization_id,
        count(distinct connections.plugin_installation_id) as engage_plugins_active
    from date_base
        inner join plugin_connections as connections
            on date_base.date between connections.created_at and coalesce(connections.plugin_end_date, current_date)
    {{ dbt_utils.group_by(5) }} --noqa
)

select *
from final

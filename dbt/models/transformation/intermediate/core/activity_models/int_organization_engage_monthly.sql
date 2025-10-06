-- int_organization_engage_monthly.sql
-- TODO: update to use deel engage data rather than hr plugin data

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import month values for date spine
    select distinct
        date_trunc(month, date) as date,
        'hris_people_software' as business_unit,
        'eng' as primary_product_code
    from {{ ref('int_date') }}
    where date <= current_date()
),

plugin_connections as ( -- getting plugin connection data, and filtering out inactive plugins
    select
        organization_id,
        plugin_installation_id,
        date_trunc(month, billing_created_at) as created_at,
        date_trunc(month, row_combination_valid_to) as plugin_end_date
    from {{ ref('int_deel_hr_plugin_connections') }}
    where
        created_at is not null
        and status = 'active'
        and plugin_type = 'legacy_plugins'
        and is_current_record = true
),

joined as (
    select
        date_base.date as reporting_month,
        date_base.business_unit,
        date_base.primary_product_code,
        coalesce(connections.organization_id::text, 'no_organization_attributed') as organization_id,
        count(distinct connections.plugin_installation_id) as engage_plugins_active_monthly
    from date_base
        inner join plugin_connections as connections
            on date_base.date between connections.created_at and coalesce(connections.plugin_end_date, current_date)
    {{ dbt_utils.group_by(4) }} --noqa
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        *
    from joined
)

select *
from final
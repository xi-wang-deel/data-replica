-- int_organization_engage_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('dim_date') }}
),

plugin_connections as (
    select *
    from {{ ref('int_deel_engage_plugin_connections') }}
    where
        created_at is not null
        and organization_id is not null
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'pc.organization_id']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        pc.organization_id,
        'benefits' as business_unit,
--         'n/a' as product_type,
        count(distinct pc.plugin_installation_id) as engage_plugins_active

    from
        date_base as d
        left join plugin_connections as pc
            on d.date between pc.created_at and coalesce(pc.plugin_end_date, current_date)
    group by 1, 2, 3, 4, 5
)

select *
from final

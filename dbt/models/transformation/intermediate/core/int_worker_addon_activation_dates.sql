-- int_worker_addon_activation_dates.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with equities as (
    select
        organization_id,
        hris_profile_id,
        equity_id as product_id,
        'equity' as product_type,
        'one_off' as service_type,
        coalesce(current_date > created_at, false) as is_active,
        created_at::timestamp_ntz as activated_at,
        null as deactivated_at
    from {{ ref('stg_deel_public__equities') }}
    where equity_id is not null
),

unioned_addons as (

    select *
    from equities

),

final as (
    select
        *,
        coalesce(deactivated_at, current_date()) as deactivated_at_clean
    from unioned_addons
)

select *
from final

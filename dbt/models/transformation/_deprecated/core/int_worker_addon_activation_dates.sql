-- int_worker_addon_activation_dates.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    
    tags = ['daily', 'core'],
    enabled = false
  )
}}

with equities as (
    select
        eg.organization_id,
        egp.hris_profile_id,
        eg.equity_grant_id as product_id,
        'equity' as product_type,
        'one_off' as service_type,
        coalesce(current_date > eg.created_at, false) as is_active,
        eg.created_at::timestamp_ntz as activated_at,
        null as deactivated_at
    from {{ ref('stg_deel_public__equity_grants') }} as eg
        left join {{ ref('stg_deel_public__equity_grant_profiles') }} as egp
            on eg.equity_grant_profile_id = egp.equity_grant_profile_id
    where eg.equity_grant_id is not null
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

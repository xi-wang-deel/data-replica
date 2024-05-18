-- int_product_activations.sql

{{
    config(
        materialized = 'table',
        unique_key = 'unique_key',
        schema = 'product',
        tags = ['hourly']
    )
}}

with product_activations as (
    select
        organization_id,
        lower(payload['product']::string) as product_activated,
        max(created_at)::timestamp_ntz as last_enabled_at
    from {{ ref('stg_deel_public__organization_events') }}
    where
        event_type = 'PRODUCT_ACTIVATION'
        and payload['activated']::boolean = true
    group by 1, 2
),

final as (
    select
        organization_id,
        coalesce(deel_hr is not null, false) as is_deel_hr_enabled,
        coalesce(global_payroll is not null, false) as is_global_payroll_enabled,
        coalesce(deel_engage is not null, false) as is_deel_engage_enabled,
        coalesce(deel_peo is not null, false) as is_deel_peo_enabled,
        coalesce(deel_shield is not null, false) as is_deel_shield_enabled,
        deel_hr as deel_hr_last_enabled_at,
        global_payroll as global_payroll_last_enabled_at,
        deel_engage as deel_engage_last_enabled_at,
        deel_peo as deel_peo_last_enabled_at,
        deel_shield as deel_shield_last_enabled_at
    from product_activations
        pivot (
            max(last_enabled_at) for product_activated in ('deel_hr', 'global_payroll', 'deel_engage', 'deel_peo', 'deel_shield')) as
        cols (organization_id, deel_hr, global_payroll, deel_engage, deel_peo, deel_shield)
)

select *
from final

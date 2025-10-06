-- int_multirate_contract_activation.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with presets as (
    select
        contract_id,
        event_created_at,
        event_name
    from {{ ref('stg_deel_public__contract_hourly_report_preset_events') }}
),

activation_periods as (
    select
        contract_id,
        event_created_at as activated_at
    from presets
    where
        event_name ilike 'activated%'
),

deactivation_periods as (
    select
        contract_id,
        event_created_at as deactivated_at
    from
        presets
    where
        event_name ilike 'deactivated%'
),

final as (
    -- Pair each activation with the closest deactivation
    select
        {{ dbt_utils.generate_surrogate_key(['ap.contract_id', 'ap.activated_at']) }} as unique_key,
        ap.contract_id,
        ap.activated_at,
        coalesce(
            min(dp.deactivated_at),  -- Find the closest deactivation after activation
            null            -- If no deactivation, assume it's active indefinitely
        ) as deactivated_at
    from activation_periods as ap
        left join deactivation_periods as dp
            on
                ap.contract_id = dp.contract_id
                and ap.activated_at < dp.deactivated_at  -- Only consider deactivations after the activation
    group by all
)

select *
from final

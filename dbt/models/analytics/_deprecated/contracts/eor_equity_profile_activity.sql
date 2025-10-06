-- eor_equity_profile_activity.sql

{{ config(
    materialized = 'incremental',
    transient = false,
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['hourly'],
    unique_key = 'unique_key',
    incremental_strategy = 'delete+insert',
    on_schema_change = 'sync_all_columns',
    enabled = false
) }}

with date_base as (
    select date
    from {{ ref('dim_date') }}
    where
        date <= current_date()
        {% if is_incremental() %} --noqa
            and date >= (select max(date) from {{ this }})
    {% endif %}
),

eor_equity_enabled_profiles as (

    select
        equity_enabled_profile_id,
        hris_profile_id,
        organization_id,
        enabled_as_type,
        is_enabled,
        enabled_at as activated_at,
        disabled_at as deactivated_at
    from {{ ref('stg_deel_public__equity_enabled_profiles') }}

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['e.equity_enabled_profile_id', 'd.date']) }} as unique_key,
        d.date,
        e.hris_profile_id,
        e.equity_enabled_profile_id,
        e.organization_id,
        e.enabled_as_type,
        e.is_enabled,
        e.activated_at,
        e.deactivated_at
    from date_base as d
        left join eor_equity_enabled_profiles as e
            on d.date between date(e.activated_at) and coalesce(e.deactivated_at, current_date)
)

select *
from final

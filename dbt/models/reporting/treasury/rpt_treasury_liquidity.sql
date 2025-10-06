-- rpt_treasury_liquidity

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
) }}


with final as (
     {{ dbt_utils.union_relations([ref('rpt_treasury_liquidity_daily_unpivot'),ref('rpt_treasury_liquidity_daily_history')]) }} --noqa
)

select
    {{ dbt_utils.generate_surrogate_key(['unique_key', 'saved_at']) }} as surrogate_key,
    iff(saved_at is not null, 'snapshot', 'live') as report_type,
    *

from final

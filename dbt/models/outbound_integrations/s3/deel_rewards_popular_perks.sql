-- deel_rewards_popular_perks.sql

{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 's3_unload',
    tags = ['s3_unload_ic_forecast_model_output_daily_payout_full']
) }}

with deel_rewards_perks as (
    select
        event_properties['perk_company_name']::varchar as partnername,
        count(distinct user_id) as clickcount,
        lower(event_properties['account']) as usertype
    from {{ ref('stg_amplitude__events') }}
    where
        event_type = 'Apps & Perks - Get Perk'
        and event_time::date > dateadd(day, -30, current_date())
    group by all
    order by clickcount desc
)

select object_construct(*) as data
from deel_rewards_perks

-- alert_test_send_query_results.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with base as (
    select
        'U06R38CLCP7' as slack_user_id,
        'Monika Pavlova' as name

    union all

    select
        'U0665F70PL0' as slack_user_id,
        'Martin Wanjiru' as name

    union all

    select
        'U0665F70PL0' as slack_user_id,
        'Martin Wanjiru' as name
)

select
    'awesome people' as name,
    array_agg(distinct slack_user_id) within group (order by slack_user_id) as slack_user_id
from base

union all
select
    'Monika Pavlova' as name,
    array_agg('U06R38CLCP7') as slack_user_id

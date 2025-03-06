-- alert_test_send_query_results_dm.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

select
    'U029CCD9F0R' as slack_user_id,
    'You are receiving this because you have some call to action' as reason,
    'martin' as sender,
    'Javier Gamboa' as feature_requester

union all

select
    'U0665F70PL0' as slack_user_id,
    'You are receiving this because you have some call to action too' as reason,
    'martin' as sender,
    'Javier Gamboa' as feature_requester

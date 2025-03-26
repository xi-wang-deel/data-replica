-- alert_cs_model_skipped.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with skipped_models as (
    select
        max(reporting_date) as last_reporting_date,
        'cs_tech_stack' as skipped_model
    from {{ ref('cs_tech_stack') }}
    having max(reporting_date) < current_date - interval '1 day'

    union all 

    select
        max(reporting_date) as last_reporting_date,
        'cs_engagement' as skipped_model
    from {{ ref('cs_engagement') }}
    having max(reporting_date) < current_date - interval '1 day'
)
select
    *
    , array_agg('U088873L48N') as slack_user_id
from skipped_models
group by 1, 2
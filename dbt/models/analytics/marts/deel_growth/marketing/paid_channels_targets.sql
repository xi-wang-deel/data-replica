-- paid_channels_targets.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing',
    tags = ['daily'],
) }}

select
    *
from {{ ref('stg_google_sheets_deel__paid_channels_targets') }}

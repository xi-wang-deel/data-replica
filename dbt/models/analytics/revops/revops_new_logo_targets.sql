{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revops',
    tags = ['daily']
) }}

select *
from {{ ref('stg_google_sheets_deel__revops_new_logo_targets') }}

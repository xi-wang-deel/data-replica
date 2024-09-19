-- master_country_teams.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily'],
) }}

with final as (
    select *
    from {{ ref('stg_google_sheets_deel__master_country_teams') }}
)

select *
from final

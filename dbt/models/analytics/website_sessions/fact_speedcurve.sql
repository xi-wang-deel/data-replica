{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_website',
    tags = ['daily']
) }}

select * from {{ ref('stg_api__speedcurve') }}

-- marketing_campaigns

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ['daily'],
    enabled = False
) }}

with final as (
    select * from {{ ref('int_marketing_campaigns') }}
)

select * from final

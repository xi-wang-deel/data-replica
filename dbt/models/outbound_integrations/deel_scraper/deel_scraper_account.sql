-- deel_scraper_account.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "deel_scraper",
    tags = ['salesforce']
) }}

with final as (
    select
        account_id,
        account_name,
        linkedin_url
    from {{ ref('stg_salesforce_deel__accounts') }}
)

select * from final

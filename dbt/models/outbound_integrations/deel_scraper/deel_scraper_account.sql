-- deel_scraper_account.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "deel_scraper",
    tags = ['salesforce']
) }}

with accounts as (
    select * from {{ ref('int_client_intelligence_account') }}
),

salesforce_accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

linkedin_accounts as (
    -- Don't include accounts that have already been scraped in the last 90 days
    select distinct salesforce_object_id as account_id
    from {{ ref('stg_linkedin_scraper_account') }}
    where updated_at > current_date - 90
),

final as (
    select
        a.account_id,
        a.account_name,
        sa.linkedin_url,
        a.account_priority,
        lia.account_id is not null as has_fresh_data_linkedin
    from
        accounts as a
        left join salesforce_accounts as sa
            on a.account_id = sa.account_id
        left join linkedin_accounts as lia
            on a.account_id = lia.account_id
    where lia.account_id is null
)

select * from final

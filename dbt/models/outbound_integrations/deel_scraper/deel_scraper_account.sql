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

salesforce_users as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

salesforce_opportunities as (
    select distinct account_id
    from {{ ref('int_salesforce_opportunities') }}
    where stage_name not in ('Closed Lost', 'Closed Won', 'Unqualified', 'Pre-Qualification')
),

account_user_conversions as (
    select * from {{ ref('int_account_user_conversions') }}
),

account_users as (
    select * from {{ ref('int_account_users') }}
),

cognism_accounts as (
    -- Don't include accounts that have already been scraped in the last 90 days
    select distinct salesforce_account_id as account_id
    from {{ ref('stg_cognism_account') }}
    where account_enrichment_date > current_date - 90
),

linkedin_accounts as (
    -- Don't include accounts that have already been scraped in the last 90 days
    select distinct salesforce_object_id as account_id
    from {{ ref('stg_linkedin_scraper_account') }}
    where updated_at > current_date - 90
),

account_user_conversions_aggregated as (
    select
        au.account_id,
        max(iauc.marketing_qualified_at > current_date - 90) as had_mql_last_90,
        max(iauc.first_demo_booked_at > current_date - 90) as had_demo_request_last_90
    from account_user_conversions as iauc
        inner join account_users as au
            on iauc.account_user_id = au.account_user_id
    where iauc.marketing_qualified_at > current_date - 90 or iauc.first_demo_booked_at > current_date - 90
    group by 1
),

final as (
    select
        a.account_id,
        a.account_name,
        sa.linkedin_url,
        case
            when auc.had_demo_request_last_90 then 0
            when auc.had_mql_last_90 then 1
            when so.account_id is not null then 2
            when a.account_type = 'customer' then 3
            when su.sales_role is not null then 4
            else 5
        end as account_priority,
        ca.account_id is not null as has_fresh_data_cognism,
        lia.account_id is not null as has_fresh_data_linkedin
    from
        accounts as a
        left join salesforce_accounts as sa
            on a.account_id = sa.account_id
        left join salesforce_opportunities as so
            on a.account_id = so.account_id
        left join account_user_conversions_aggregated as auc
            on a.account_id = auc.account_id
        left join cognism_accounts as ca
            on a.account_id = ca.account_id
        left join linkedin_accounts as lia
            on a.account_id = lia.account_id
        left join salesforce_users as su
            on a.account_owner_id = su.user_id
    where lia.account_id is null or ca.account_id is null
)

select * from final

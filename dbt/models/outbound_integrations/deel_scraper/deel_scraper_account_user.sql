-- deel_scraper_account_user.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "deel_scraper",
    tags = ['salesforce']
) }}
with accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

opportunities as (
    select distinct account_id from {{ ref('int_salesforce_opportunities') }}
    where stage_name not in ('Closed Lost', 'Closed Won', 'Unqualified', 'Pre-Qualification')
),

salesforce_users as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

account_user_conversions as (
    select * from {{ ref('int_account_user_conversions') }}
),

account_users as (
    select * from {{ ref('int_account_users') }}
),

linkedin_accounts as (
    -- Don't include accounts that have already been scraped in the last 90 days
    select distinct salesforce_object_id as salesforce_prospect_id
    from {{ ref('stg_linkedin_scraper_account') }}
    where updated_at > current_date - 90
),

account_user_conversions_aggregated as (
    select
        au.account_id,
        au.lead_contact_id,
        max(iauc.marketing_qualified_at > current_date - 90) as had_mql_last_90,
        max(iauc.first_demo_booked_at > current_date - 90) as had_demo_request_last_90
    from account_user_conversions as iauc
        inner join account_users as au
            on iauc.account_user_id = au.account_user_id
    where iauc.marketing_qualified_at > current_date - 90 or iauc.first_demo_booked_at > current_date - 90
    group by all
),

final as (
    select
        p.lead_contact_id,
        p.account_user_first_name as first_name,
        p.account_user_last_name as last_name,
        p.linkedin_url,
        sa.account_id,
        sa.account_name,
        sa.linkedin_url as company_linkedin_url,
        case
            when auc.had_demo_request_last_90 then 5
            when auc.had_mql_last_90 then 4
            when so.account_id is not null then 3
            when sa.account_type = 'Customer' then 2
            when su.sales_role is not null then 1
            else 0
        end as account_user_priority,
        la.salesforce_prospect_id is not null as has_fresh_data_linkedin
    from
        account_users as p
        left join accounts as sa
            on p.account_id = sa.account_id
        left join opportunities as so
            on sa.account_id = so.account_id
        left join account_user_conversions_aggregated as auc
            on p.lead_contact_id = auc.lead_contact_id
        left join salesforce_users as su
            on sa.account_owner_id = su.user_id
        left join linkedin_accounts as la
            on p.lead_contact_id = la.salesforce_prospect_id
    where
        la.salesforce_prospect_id is null
)

select * from final

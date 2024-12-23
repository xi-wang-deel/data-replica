-- rpt_organizations_cleaning_sf_accounts_email_domains.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'organization_id',
    tags = ['weekly', 'core']
  )
}}

with accounts_email_domain as (
    select
        a.account_id,
        mode(split(trim(p.prospect_email), '@')[1]::varchar) as most_frequent_email_domain
    from {{ ref('int_salesforce_prospects') }} as p
        inner join {{ ref('salesforce_accounts') }} as a on p.account_id = a.account_id
    group by 1
),

accounts_w_opportunities as (
    select
        account_id,
        count(*) as nb_opportunities_closed_won
    from {{ ref('int_salesforce_opportunities') }}
    where stage_name = 'closed won'
    group by 1
),

accounts_w_revenue as (
    select
        account_id,
        round(sum(revenue_in_usd)) as total_revenue_usd
    from {{ ref('fact_revenues_base') }}
    group by 1
),

accounts_joined as (
    select
        aed.most_frequent_email_domain,
        aed.account_id,
        count(*) over (partition by aed.most_frequent_email_domain) = 1 as is_unique_email_domain,
        iff(
            awo.nb_opportunities_closed_won > 0,
            aed.account_id = max_by(aed.account_id, awo.nb_opportunities_closed_won) over (partition by aed.most_frequent_email_domain),
            false
        ) as is_account_with_most_opportunities,
        iff(
            awr.total_revenue_usd > 0,
            aed.account_id = max_by(aed.account_id, awr.total_revenue_usd) over (partition by aed.most_frequent_email_domain),
            false
        ) as is_account_with_most_revenue

    from accounts_email_domain as aed
        left join accounts_w_opportunities as awo on aed.account_id = awo.account_id
        left join accounts_w_revenue as awr on aed.account_id = awr.account_id
),

accounts_email_unique as (
    select
        most_frequent_email_domain,
        account_id
    from accounts_joined
    where
        is_unique_email_domain
        or (is_account_with_most_opportunities and is_account_with_most_revenue)
    qualify row_number() over (partition by most_frequent_email_domain order by account_id) = 1
)


select *
from accounts_email_unique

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
        count(*) over (partition by aed.most_frequent_email_domain) = 1 as _is_unique_email_domain,
        awo.nb_opportunities_closed_won,
        awr.total_revenue_usd
    from accounts_email_domain as aed
        left join accounts_w_opportunities as awo on aed.account_id = awo.account_id
        left join accounts_w_revenue as awr on aed.account_id = awr.account_id
),

email_domains_accounts_infos as (
    select
        most_frequent_email_domain,
        booland_agg(_is_unique_email_domain) as is_unique_email_domain,
        array_agg(distinct account_id) as account_ids_list,
        iff(
            is_unique_email_domain, max_by(account_id, _is_unique_email_domain),
            null
        ) as unique_account_id_on_email_domain,
        max_by(account_id, total_revenue_usd) as most_likely_account_id_revenue,
        max_by(account_id, nb_opportunities_closed_won) as most_likely_account_id_opports,
        coalesce(
            unique_account_id_on_email_domain, most_likely_account_id_revenue,
            most_likely_account_id_opports
        ) as most_likely_account_id
    from accounts_joined
    group by 1
)


select *
from email_domains_accounts_infos

-- rpt_organizations_cleaning_sf_accounts_email_domains.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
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

already_mapped_account_ids as (
    select
        account_id,
        organization_id
    from {{ ref('dim_organization') }}
    where account_id is not null
    qualify row_number() over (partition by account_id order by organization_id desc) = 1
),

accounts_closed_won_opportunities as (
    select
        account_id,
        count(*) as nb_opportunities_closed_won,
        max(closed_won_date) as most_recent_closed_won_date
    from {{ ref('int_salesforce_opportunities') }}
    where stage_name = 'Closed Won'
    group by 1
),

sf_accounts as (
    select
        aed.account_id,
        aed.most_frequent_email_domain,
        count(*) over (partition by aed.most_frequent_email_domain) = 1 as is_unique_email_domain,
        amai.account_id is not null as is_account_already_mapped_to_orga,
        amai.organization_id as mapped_organization_id,

        a.account_name,
        concat('https://deel.lightning.force.com/', aed.account_id) as account_url,
        coalesce(a.account_billing_country_name, a.crunchbase_country) as country,
        a.account_csm_segment,
        owner.name as account_owner,
        owner.manager_name as account_owner_manager,
        csm.name as csm,
        obm.name as obm,
        acwo.nb_opportunities_closed_won,
        acwo.most_recent_closed_won_date

    from accounts_email_domain as aed
        left join {{ ref('salesforce_accounts') }} as a on aed.account_id = a.account_id
        left join {{ ref('salesforce_users') }} as owner on a.account_owner_id_current = owner.user_id
        left join {{ ref('salesforce_users') }} as csm on a.csm_id = csm.user_id
        left join {{ ref('salesforce_users') }} as obm on a.account_onboarding_manager_id = obm.user_id

        left join already_mapped_account_ids as amai on aed.account_id = amai.account_id
        left join accounts_closed_won_opportunities as acwo on aed.account_id = acwo.account_id
)

select
    most_frequent_email_domain as email_domain,
    is_unique_email_domain,
    account_id,
    is_account_already_mapped_to_orga,
    mapped_organization_id,
    account_owner,
    array_construct(
        concat('Account link: ', coalesce(account_url, '')),
        concat('Account name: ', coalesce(account_name, '')),
        concat('Country: ', coalesce(country, '')),
        concat('CSM Segment: ', coalesce(account_csm_segment, '')),
        concat('Owner: ', coalesce(account_owner, '')),
        concat('#Opportunities closed won: ', coalesce(nb_opportunities_closed_won, 0)),
        concat('Last close won date: ', coalesce(most_recent_closed_won_date::varchar, ''))
    ) as account_infos

from sf_accounts
order by 1

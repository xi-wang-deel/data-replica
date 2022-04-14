{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

with deduping_team_profile as (
    select
        tps.profile_id,
        tps.team_id,
        ts.owner_id
    from
        {{ active_snapshot('team_profile_snapshot') }} tps
        left join {{ active_snapshot('teams_snapshot') }} ts
            on tps.team_id = ts.team_id
    qualify row_number() over (partition by tps.profile_id order by tps._fivetran_synced asc) = 1
),

deduping_organization_profile as (
    select
        ops.profile_id,
        ops.organization_id,
        os.creator_profile_id
    from
        {{ active_snapshot('organization_profile_snapshot') }} ops
        left join {{ active_snapshot('organizations_snapshot') }} os
            on ops.organization_id = os.organization_id
    qualify row_number() over (partition by ops.profile_id order by ops._fivetran_synced asc) = 1
),

last_client_org as (
    select distinct
        ops.profile_id,
        first_value(ops.organization_id) over(partition by ops.profile_id order by ops.created_at desc) as last_organization_id
    from {{ active_snapshot('organization_profile_snapshot') }} ops
),

opportunity_domains as (
    select distinct split_part(split_part(c.contact_email, '@', 2), '.', 1) as opp_domain
    from
        {{ ref('active_salesforce_opportunities') }} o
        join {{ ref('active_salesforce_contacts') }} c
            on o.account_id = c.account_id
),

first_profile_with_domain as (
    select
        split_part(split_part(ps.email, '@', 2), '.', 1) as domain,
        ps.profile_id,
        ps.created_at
    from {{ active_snapshot('profile_snapshot') }} ps
    qualify row_number() over (partition by domain order by created_at asc) = 1
),

clean_sf_contact_info as (
    select distinct
        ssc.contact_email,
        first_value(ssc.contact_id) over(partition by ssc.contact_email order by ssc.created_date desc) as last_sf_contact_id
    from {{ ref('active_salesforce_contacts') }} ssc
    where
        ssc.contact_email is not null
        and ssc.contact_id is not null
),

churn_input as (
    select
        profile_id,
        max(paid_at) as last_paid_invoice
    from {{ active_snapshot('invoices_snapshot') }}
    where
        status = 'paid'
        and paid_at is not null
    group by 1
)


select
    ps.profile_id as client_id,
    case
        when ps.profile_id = 270222 then 9644 -- ciklum -- TODO to be removed after shield release + comp. strucutre review https://letsdeel.atlassian.net/browse/DR-1864
        when ps.profile_id = 100996 then 3884 -- bitpanda
        when ps.profile_id = 146894 then 33070 -- atelusinternational
        else coalesce(ps.last_organization_id, lco.last_organization_id)
    end as last_organization_id,
    csci.last_sf_contact_id,
    ps.created_at,
    ps.email,
    split_part(split_part(ps.email, '@', 2), '.', 1) as domain,
    case
        when split_part(split_part(ps.email, '@', 2), '.', 1)
            in
            ('gmail',
            'letsdeel',
            'yahoo',
            'aol',
            'googlemail',
            'protonmail',
            'outlook',
            'hotmail',
            'mail',
            'heymail',
            'qq')
            then 'private_domain'
        else 'professional_domain'
    end as domain_type,
    case
        when dtp.owner_id is null then 'no_team'
        when dtp.owner_id = ps.profile_id then 'team_owner'
        else 'team_member'
    end as team_status,
    case
        when dop.creator_profile_id is null then 'no_org'
        when dop.creator_profile_id = ps.profile_id then 'org_owner'
        else 'org_member'
    end as org_status,
    iff(od.opp_domain is null, false, true) as is_opportunity_with_that_domain,
    iff(fpwd.profile_id is not null, true, false) as is_first_profile_with_domain,
    iff(domain_type = 'professional_domain' and
        team_status in ('no_team', 'team_owner') and
        org_status in ('no_org', 'org_owner') and
        is_opportunity_with_that_domain = false and
        is_first_profile_with_domain = true, true, false) as is_self_signup,
    ps.name,
    split_part(ps.name, ' ', 1) as first_name,
    split_part(ps.name, ' ', -1) as last_name,
    ps.country as country_code,
    coalesce(ps.company_data['province'], ps.company_data['state'], ps.company_data['entityType']['province'], ps.company_data['entityType']['state'], ps.company_data['registration']['province'], ps.company_data['invoice']['province'], 'Unknown') as province,
    coalesce(ps.company_data['city'], ps.company_data['city'], ps.company_data['entityType']['city'], ps.company_data['registration']['city'], ps.company_data['invoice']['city'], 'Unknown') as city,
    ps.kyc,
    ci.last_paid_invoice,
    iff(date_trunc('month', ci.last_paid_invoice) < date_trunc('month', current_timestamp() - interval '2 months'), true, false) as is_churn,
    ps.job_title,
    case
        when ps.company_data['phone']::string ilike '%code%' then ps.company_data['phone']['code']::string || ps.company_data['phone']['number']::string
        else ps.company_data['phone']::string
    end as phone_number,
    case
        when ps.company_data['phone']::string ilike '%code%' then try_cast(concat(regexp_replace(ps.company_data['phone']['code'], '[^[:digit:]]', ''), regexp_replace(ps.company_data['phone']['number'], '[^[:digit:]]', '')) as int)
        else try_cast(regexp_replace(ps.company_data['phone'], '[^[:digit:]]', '') as int)
    end as phone_number_int
from
    {{ active_snapshot('profile_snapshot') }} ps
    left join deduping_team_profile dtp
        on ps.profile_id = dtp.profile_id
    left join deduping_organization_profile dop
        on ps.profile_id = dop.profile_id
    left join opportunity_domains od
        on split_part(split_part(ps.email, '@', 2), '.', 1) = od.opp_domain
    left join first_profile_with_domain fpwd
        on ps.profile_id = fpwd.profile_id
    left join last_client_org lco
        on lco.profile_id = ps.profile_id
    left join clean_sf_contact_info csci
        on csci.contact_email = ps.email
    left join churn_input ci
        on ci.profile_id = ps.profile_id
where ps.profile_type = 'client'


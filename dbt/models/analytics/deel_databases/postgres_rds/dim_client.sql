{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

with deduping_team_profile as(
    select
        tps.profile_id,
        tps.team_id,
        ts.owner_id
    from
        {{active_snapshot('team_profile_snapshot')}} tps
        left join {{active_snapshot('teams_snapshot')}} ts
            on tps.team_id = ts.team_id
    qualify row_number() over (partition by tps.profile_id order by tps._fivetran_synced asc) = 1
),

deduping_organization_profile as(
    select
        ops.profile_id,
        ops.organization_id,
        os.creator_profile_id
    from
        {{active_snapshot('organization_profile_snapshot')}} ops
        left join {{active_snapshot('organizations_snapshot')}} os
            on ops.organization_id = os.organization_id
    qualify row_number() over (partition by ops.profile_id order by ops._fivetran_synced asc) = 1
),

opportunity_domains as (
    select distinct
        split_part(split_part(c.contact_email, '@', 2), '.', 1) as opp_domain
    from
        {{ref('stg_salesforce_opportunities')}} o
        join {{ref('stg_salesforce_contacts')}} c
            on o.account_id = c.account_id
),

first_profile_with_domain as (
    select
        split_part(split_part(ps.email, '@', 2), '.', 1) domain,
        ps.profile_id,
        ps.created_at
    from {{active_snapshot('profile_snapshot')}} ps
    qualify row_number() over (partition by domain order by created_at asc) = 1
)

select
    ps.profile_id as client_id,
    ps.created_at,
    ps.email,
    split_part(split_part(ps.email, '@', 2), '.', 1) domain,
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
    case
        when od.opp_domain is null then false
        else true
    end as is_opportunity_with_that_domain,
    case
        when fpwd.profile_id is not null then true
        else false
    end as is_first_profile_with_domain,
    case
        when
            domain_type = 'professional_domain' and
            team_status in ('no_team','team_owner') and
            org_status in ('no_org','org_owner') and
            is_opportunity_with_that_domain = false and
            is_first_profile_with_domain = true
        then true
        else false
    end as is_self_signup,
    ps.name,
    ps.country as country_code
from
    {{active_snapshot('profile_snapshot')}} ps
    left join deduping_team_profile dtp
        on ps.profile_id = dtp.profile_id
    left join deduping_organization_profile dop
        on ps.profile_id = dop.profile_id
    left join opportunity_domains od
        on split_part(split_part(ps.email, '@', 2), '.', 1) = od.opp_domain
    left join first_profile_with_domain fpwd
        on ps.profile_id = fpwd.profile_id
where ps.profile_type = 'client'


{{ config(
    materialized = "table",
    schema = "base",
    tags = ["hourly", "snapshot"]
) }}

-- Should this be at the day level?

select
    m.profile_id,
    t.organization_id,
    null as contract_id,
    m.profile_type,
    'profile_team' as source
from
    {{ ref('base_profile_team_mapping') }} m
    join {{ ref('dim_team') }} t
        on m.team_id = t.team_id
        and t.organization_id is not null
where
    not exists (select 1 from {{ ref('dim_organization') }} where domain ilike '%deel.com' and organization_id = t.organization_id)
    and not exists (select 1 from {{ active_snapshot('contract_snapshot') }} where profile_type = 'client' and client_profile_id = m.profile_id)
    and not exists (select 1 from {{ active_snapshot('contract_snapshot') }} where profile_type = 'contractor' and contractor_profile_id = m.profile_id)
    
-- At the moment of writing profile 156661 had two orgs
qualify row_number() over (partition by m.profile_id order by t.organization_id desc) = 1


union all
select
    c.client_profile_id,
    t.organization_id,
    c.contract_id,
    'client' as profile_type,
    'contract' as source
from
    {{ active_snapshot('contract_snapshot') }} c
    join {{ ref('dim_team') }} t
        on c.team_id = t.team_id
        and t.organization_id is not null
where
    not exists (select 1 from {{ ref('dim_organization') }} where domain ilike '%deel.com' and organization_id = t.organization_id)


union all
select
    c.contractor_profile_id,
    t.organization_id,
    c.contract_id,
    'contractor' as profile_type,
    'contract' as source
from
    {{ active_snapshot('contract_snapshot') }} c
    join {{ ref('dim_team') }} t
        on c.team_id = t.team_id
        and t.organization_id is not null
where
    not exists (select 1 from {{ ref('dim_organization') }} where domain ilike '%deel.com' and organization_id = t.organization_id)
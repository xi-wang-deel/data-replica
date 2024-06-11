-- zd_tickets_org_mapping.sql

{{ config(
    materialized = 'table',
    schema = 'machine_learning',
    tags = ['ml']
) }}

with tickets as (
    -- Select relevant tickets
    select
        t.ticket_id,
        u.email as submitter_email,
        t.created_at,
        case
            when t.ai_sentiment = 'positive_sentiment' then 1
            when t.ai_sentiment = 'negative_sentiment' then 0
        end
            as ai_sentiment
    from
        {{ ref('base_zendesk_support_deel__tickets') }} as t
        left join {{ ref('stg_zendesk_support_deel__groups') }} as g
            on t.group_id = g.group_id
        left join {{ ref('stg_zendesk_support_deel__users') }} as u
            on t.submitter_id = u.user_id
    where
        -- Only L1, user tickets
        t.status in ('closed', 'solved')
        and (t.via_channel != 'side_conversation' or t.via_channel is null)
        and (t.form_name != 'Support Internal requests' or t.form_name is null)
        and g.group_category = 'L1 Support'
        and t.custom_root_cause_support not like '%other__internal_email'
        and t.custom_root_cause_support not like '%other__random/spam__random/spam'
        and t.custom_root_cause_support not like '%other__duplicate_conversation__duplicate_conversation'
),

client_to_org as (
    -- This CTE links client profile associated to each org (i.e. the contract owner, so the client)
    select
        p.profile_id,
        te.team_id,
        org.organization_id
    from
        {{ ref('stg_deel_public__profile') }} as p
        left join {{ ref('dim_team_profiles') }} as tp on p.profile_id = tp.profile_id
        left join {{ ref('dim_team') }} as te on tp.team_id = te.team_id
        left join {{ ref('stg_deel_public__organizations') }} as org on te.organization_id = org.organization_id
),

tickets_client as (
    -- For clients: direct join with client_to_org, one-to-many although most of the time one-to-one
    select
        t.ticket_id,
        t.created_at,
        t.ai_sentiment,
        p.profile_id,
        cl.organization_id,
        'client' as organization_relation
    from
        tickets as t
        -- Join on email although not unique identifier, so this is one-to-many
        left join {{ ref('stg_deel_public__profile') }} as p on t.submitter_email = p.email
        left join client_to_org as cl on p.profile_id = cl.profile_id
    where
        cl.organization_id is not null
    group by 1, 2, 3, 4, 5, 6
),

tickets_contractor as (
    -- For contractors and employees: indirect join with contract + client_to_org for employer, one-to-many
    select
        t.ticket_id,
        t.created_at,
        t.ai_sentiment,
        p.profile_id,
        cl.organization_id,
        'contractor' as organization_relation
    from
        tickets as t
        -- Join on email although not unique identifier, so this is one-to-many
        left join {{ ref('stg_deel_public__profile') }} as p on t.submitter_email = p.email
        left join {{ ref('stg_deel_public__contract') }} as c on p.profile_id = c.contractor_profile_id
        left join client_to_org as cl on c.team_id = cl.team_id
    where
        (c.completed_at is null or c.completed_at <= t.created_at)
        and cl.organization_id is not null
    group by 1, 2, 3, 4, 5, 6
),

final as (
    select * from tickets_client
    union all
    select * from tickets_contractor
    order by 1
)

select *
from final

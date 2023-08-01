{{ config(
    materialized = "table",
    schema = "machine_learning",
    tags = ["ml"]
) }}

with

    tickets as (
        -- Select relevant tickets
        select
            t.ticket_id,
            t.submitter_email,
            t.created_at
        from
            {{ ref('zendesk_support_deel__tickets') }} as t
            left join {{ ref('zendesk_support_deel__groups') }} as g
                on t.group_id = g.group_id
        where
            -- Only L1, user tickets
            t.status in ('closed', 'solved')
            and (t.via_channel != 'side_conversation' or t.via_channel is null)
            and (t.form_name != 'Support Internal requests' or t.form_name is null)
            and (t.first_group_ever in ('Support L1', 'Norah') or g.name in ('Support L1', 'Norah'))
            and t.last_chat_load_root_cause not like '%other__internal_email'
            and t.last_chat_load_root_cause not like '%other__random/spam__random/spam'
            and t.last_chat_load_root_cause not like '%other__duplicate_conversation__duplicate_conversation'
    ),

    client_to_org as (
        -- This CTE links client profile associated to each org (i.e. the contract owner, so the client)
        select
            p.profile_id,
            te.team_id,
            org.organization_id
        from
            {{ ref('dim_profile') }} as p
            left join {{ ref('dim_team_profiles') }} as tp on p.profile_id = tp.profile_id
            left join {{ ref('dim_team') }} as te on tp.team_id = te.team_id
            left join {{ ref('dim_organization') }} as org on org.organization_id = te.organization_id
    ),

    tickets_client as (
        -- For clients: direct join with client_to_org, one-to-many although most of the time one-to-one
        select
            t.ticket_id,
            p.profile_id,
            cl.organization_id,
            'client' as organization_relation
        from
            tickets as t
            -- Join on email although not unique identifier, so this is one-to-many
            left join {{ ref('dim_profile') }} as p on p.email = t.submitter_email
            left join client_to_org as cl on p.profile_id = cl.profile_id
        where
            cl.organization_id is not null
        group by 1, 2, 3, 4
    ),

    tickets_contractor as (
        -- For contractors and employees: indirect join with contract + client_to_org for employer, one-to-many
        select
            t.ticket_id,
            p.profile_id,
            cl.organization_id,
            'contractor' as organization_relation
        from
            tickets as t
            -- Join on email although not unique identifier, so this is one-to-many
            left join {{ ref('dim_profile') }} as p on p.email = t.submitter_email
            left join {{ active_snapshot('contract_snapshot') }} as c on c.contractor_profile_id = p.profile_id
            left join client_to_org as cl on c.team_id = cl.team_id
        where
            (c.completed_at is null or c.completed_at <= t.created_at)
            and cl.organization_id is not null
        group by 1, 2, 3, 4
    )

select * from tickets_client
union all
select * from tickets_contractor
order by ticket_id

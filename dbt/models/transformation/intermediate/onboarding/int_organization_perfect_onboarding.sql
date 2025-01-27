--int_organization_perfect_onboarding.sql

{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    tags = ['hourly', 'onboarding']
  )
}}

with support_tickets as (
    select
        dt.ticket_linked_organization_id as organization_id,
        min(dt.created_at) as first_date
    from
        {{ ref('int_zendesk_support_deel__tickets') }} as dt
        left join {{ ref('stg_zendesk_support_deel__groups') }} as gr
            on dt.group_id = gr.group_id
    where
        (dt.status = 'deleted') = false
        and gr.group_category = 'L1 Support'
    group by
        1
),

csat as (
    select
        fc.ticket_linked_organization_id as organization_id,
        min(fc.csat_inserted_at) as first_date
    from {{ ref('int_zendesk_support_deel__tickets') }} as fc
    where
        fc.agent_csat_score not in ('4', '5')
    group by
        1
),

risks as (
    select
        coalesce(c.organization_id, ji.ea_redlining_organization_id, ji.opsf_org_id) as organization_id,
        min(ji.created_at) as first_date
    from
        {{ ref('int_jira_deel__issues') }} as ji
        left join {{ ref('int_contracts') }} as c
            on ji.contract_oid = c.contract_oid
    where
        ji.project_key = 'RR'
        and ji.issue_type = 'Submit a request or incident'
    group by
        1
),

escalations as (
    select
        coalesce(c.organization_id, ji.ea_redlining_organization_id, ji.opsf_org_id) as organization_id,
        min(ji.created_at) as first_date
    from
        {{ ref('int_jira_deel__issues') }} as ji
        left join {{ ref('int_contracts') }} as c
            on ji.contract_oid = c.contract_oid
    where
        ji.project_key = 'POST'
        and
        ji.issue_type in (
            'Client Escalation', 'Client Escalation', 'Onboarding Escalations',
            'Competitor Escalations', 'Global Client Escalations'
        )
    group by
        1
),

contact_support as (
    select
        p.last_organization_id as organization_id,
        min(ji.event_at) as first_date
    from
        {{ ref('int_amplitude_events') }} as ji
        inner join {{ ref('int_profile') }} as p
            on ji.client_profile_uuid = p.profile_uuid
    where
        ji.event_action = 'Click on Contact Support'
        or
        ji.event_type in ('Chatbot - Answer', 'Chatbot - Message')
    group by
        1
),

final as (
    select
        org.organization_id,
        coalesce(st.organization_id is not null, false) as has_support_ticket,
        coalesce(csat.organization_id is not null, false) as has_bad_csat_review,
        coalesce(r.organization_id is not null, false) as has_risk,
        coalesce(e.organization_id is not null, false) as has_escalation,
        coalesce(cs.organization_id is not null, false) as has_contact_support,
        coalesce(
            st.organization_id is null
            and
            csat.organization_id is null
            and
            r.organization_id is null
            and
            e.organization_id is null
            and
            cs.organization_id is null,
            false
        ) as has_perfect_onboarding
    from
        {{ ref('int_organization_onboarding_pivoted') }} as org
        left join support_tickets as st
            on
                org.organization_id = st.organization_id
                and
                org.setup_basic_completed_at > st.first_date
        left join csat
            on
                org.organization_id = csat.organization_id
                and
                org.setup_basic_completed_at > csat.first_date
        left join risks as r
            on
                org.organization_id = r.organization_id
                and
                org.setup_basic_completed_at > r.first_date
        left join escalations as e
            on
                org.organization_id = e.organization_id
                and
                org.setup_basic_completed_at > e.first_date
        left join contact_support as cs
            on
                org.organization_id = cs.organization_id
                and
                org.setup_basic_completed_at > cs.first_date
    where org.is_setup_basic_completed
)

select *
from final

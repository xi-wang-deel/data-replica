-- int_zendesk_support_deel__ticket_comments_aggregated.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

with base_conversation as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_base_conversation') }}
    where ticket_id is not null
),

public_comments_aggregated as (
    select
        ticket_id,
        min(created) as first_public_comment_created_at,
        min(case when role = 'agent' then created end) as first_agent_public_comment_created_at,
        min(case when role = 'end-user' then created end) as first_requester_public_comment_created_at,
        max(created) as last_public_comment_created_at,
        max(case when role = 'agent' then created end) as last_agent_public_comment_created_at,
        max(case when role = 'end-user' then created end) as last_requester_public_comment_created_at,
        max(case when is_customer_support = true then created end) as last_cx_public_comment_created_at,
        max(case when is_employee_experience = true then created end) as last_hrx_public_comment_created_at,
        max(case when is_payroll = true then created end) as last_payroll_public_comment_created_at,
        count(*) as number_of_public_comments,
        count(case when role = 'agent' then ticket_id end) as number_of_agent_public_comments,
        count(case when role = 'end-user' then ticket_id end) as number_of_requester_public_comments,
        sum(number_of_attachments) as number_of_attachments,
        sum(case when role = 'agent' then number_of_attachments end) as number_of_agent_attachments,
        sum(case when role = 'end-user' then number_of_attachments end) as number_of_requester_attachments,
        count(case when body ilike any ('%employee%', '%experience%') then 1 end) as number_of_hrx_public_comments

    from base_conversation
    where is_public = true
    group by 1
),

internal_comments_aggregated as (
    select
        ticket_id,
        min(created) as first_internal_comment_created_at,
        count(*) as number_of_internal_comments,
        count(case when role = 'agent' then ticket_id end) as number_of_agent_internal_comments,
        count(case when role = 'end-user' then ticket_id end) as number_of_requester_internal_comments

    from base_conversation
    where is_public = false
    group by 1
),

all_comments_aggregated as (
    select
        ticket_id,
        -- consider all comments types
        min(created) as first_comment_created_at,
        min_by(body, created) as first_ticket_comment,
        length(min_by(body, created)) as length_first_ticket_comment,
        min(case when role = 'agent' then created end) as first_agent_comment_created_at,
        min(case when role = 'end-user' then created end) as first_requester_comment_created_at,
        max(created) as last_comment_created_at,
        max(case when role = 'agent' then created end) as last_agent_comment_created_at,
        max(case when role = 'end-user' then created end) as last_requester_comment_created_at,
        min_by(case when is_public then 'public' else 'internal' end, created) as first_comment_public_or_internal,
        max_by(role, created) as last_comment_from_agent_or_requester,
        listagg(iff(role = 'agent', body, null), ' | ') within group (order by created) as agent_comments_list,
        listagg(iff(role = 'agent' and is_public = true, body, null), ' | ') within group (order by created) as agent_public_comments_list,
        listagg(iff(role = 'agent' and is_public = false, body, null), ' | ') within group (order by created) as agent_internal_comments_list,
        listagg(iff(role = 'end-user', body, null), ' | ') within group (order by created) as requester_comments_list,
        listagg(body, ' | ') within group (order by created) as all_comments_list
    from base_conversation
    group by 1
),

final as (
    select

        -- IDs
        a.ticket_id,

        -- Strings
        a.first_ticket_comment,
        a.first_comment_public_or_internal,
        a.last_comment_from_agent_or_requester,

        -- Booleans

        -- Numerics
        coalesce(p.number_of_public_comments, 0) as number_of_public_comments,
        coalesce(p.number_of_agent_public_comments, 0) as number_of_agent_public_comments,
        coalesce(p.number_of_requester_public_comments, 0) as number_of_requester_public_comments,
        coalesce(p.number_of_hrx_public_comments, 0) as number_of_hrx_public_comments,
        coalesce(i.number_of_internal_comments, 0) as number_of_internal_comments,
        coalesce(i.number_of_agent_internal_comments, 0) as number_of_agent_internal_comments,
        coalesce(i.number_of_requester_internal_comments, 0) as number_of_requester_internal_comments,
        coalesce(p.number_of_attachments, 0) as number_of_attachments,
        coalesce(p.number_of_agent_attachments, 0) as number_of_agent_attachments,
        coalesce(p.number_of_requester_attachments, 0) as number_of_requester_attachments,
        coalesce(a.length_first_ticket_comment, 0) as length_first_ticket_comment,

        -- Timestamps
        p.first_public_comment_created_at,
        i.first_internal_comment_created_at,
        p.first_agent_public_comment_created_at,
        p.first_requester_public_comment_created_at,
        p.last_public_comment_created_at,
        p.last_agent_public_comment_created_at,
        p.last_requester_public_comment_created_at,
        p.last_cx_public_comment_created_at,
        p.last_hrx_public_comment_created_at,
        p.last_payroll_public_comment_created_at,

        a.first_comment_created_at,
        a.first_agent_comment_created_at,
        a.first_requester_comment_created_at,
        a.last_comment_created_at,
        a.last_agent_comment_created_at,
        a.last_requester_comment_created_at,

        -- Semi structured data
        a.agent_comments_list,
        a.agent_public_comments_list,
        a.agent_internal_comments_list,
        a.requester_comments_list,
        a.all_comments_list

    from
        all_comments_aggregated as a

        left join public_comments_aggregated as p
            on a.ticket_id = p.ticket_id

        left join internal_comments_aggregated as i
            on a.ticket_id = i.ticket_id
)

select *
from final

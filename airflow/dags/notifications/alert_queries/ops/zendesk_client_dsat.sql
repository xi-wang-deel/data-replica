--DSAT Alerts

with dim_organization as (
    select *
    from analytics.core.dim_organization
    where
        total_contracts_ever > 0
        or account_id is not null
        or is_deel_it_enabled
),

processed_tickets as (
    select *
    from analytics.zendesk.zendesk_support_deel__tickets
    where status != 'deleted'
),

zendesk_users as (
    select *
    from analytics.zendesk.zendesk_support_deel__users
),

slack_users as (
    select
        slack_user_id,
        profile_email
    from transformation.stg_slack_deel.stg_slack_deel__users
),

ticket_groups as (
    select *
    from analytics.zendesk.zendesk_support_deel__groups as groups
),

ticket_satisfaction as (
    select *
    from analytics.zendesk.zendesk_support_deel__satisfaction_rating
    where
        csat_score in ('1', '2', '3')
        and csat_inserted_at >= dateadd(hour, -2, date_trunc('hour', current_timestamp()))
),

profile_data as (
    select *
    from analytics.core.dim_profile
    where profile_type = 'client'
),

filtered_data as (
    select
        tickets.ticket_id,
        'https://letsdeel.zendesk.com/agent/tickets/' || tickets.ticket_id as ticket_link,
        'https://admin.deel.network/organizations/' || organization.organization_id || '/overview' as org_admin_link,
        requester.email as requester_email,
        requester.name as requester_name,
        coalesce(organization.name, 'Org Name not-provided') as organization_company_name,
        coalesce(slack_csm.slack_user_id, 'CSM not-provided') as slack_csm_user_id,
        coalesce(slack_org_ae.slack_user_id, 'AE not-provided') as slack_org_ae_user_id,
        round(satisfaction_rating.csat_score,0) as satisfaction_rating_cs_score,
        coalesce(groups.name, 'Group not-provided') as groups_name,
        coalesce(tickets.subject, 'Ticket Subject not-provided') as tickets_subject,
        coalesce(satisfaction_rating.csat_additional_feedback, 'No additional feedback') as satisfaction_rating_cs_additional_feedback,
        coalesce(slack_assignee.slack_user_id, 'Assignee not-provided') as slack_assignee_user_id,
        coalesce(slack_assignee_manager.slack_user_id, 'Assignee Manager not-provided') as slack_assignee_manager_user_id

    from processed_tickets as tickets
    left join zendesk_users as assignee
        on tickets.assignee_id = assignee.user_id
    left join zendesk_users as requester
        on tickets.requester_id = requester.user_id
    left join ticket_groups as groups
        on tickets.group_id = groups.group_id
    inner join ticket_satisfaction as satisfaction_rating
        on satisfaction_rating.ticket_id = tickets.ticket_id
    inner join dim_organization as organization
        on coalesce(requester.profile_organization_id, tickets.ticket_linked_organization_id) = organization.organization_id
    inner join profile_data as enduser_profile
        on requester.email = enduser_profile.email
    left join slack_users as slack_org_ae
        on slack_org_ae.profile_email = organization.account_owner_email
    left join slack_users as slack_csm
        on slack_csm.profile_email = organization.csm_email
    left join slack_users as slack_assignee
        on slack_assignee.profile_email = assignee.email
    left join slack_users as slack_assignee_manager
        on slack_assignee_manager.profile_email = assignee.assignee_direct_manager_email

)
--select * from filtered_data;
select
    '🚨 <mailto:' || requester_email || '|' || requester_name || '> from ' ||
    '<' || org_admin_link || '|' || organization_company_name || '> gave a ' ||
    satisfaction_rating_cs_score || ' CSAT score to ' || groups_name || '’s ticket <' || ticket_link || '|' || ticket_id || '>\n\n' ||

    '>*Ticket Subject:* ' || tickets_subject || '\n' ||
    '>*CSAT Comment:* ' || satisfaction_rating_cs_additional_feedback || '\n' ||
    '>*Assignee:* <@' || slack_assignee_user_id || '> (cc: <@' || slack_assignee_manager_user_id || '>)\n' ||
    '>*GTM POCs:* CSM: <@' || slack_csm_user_id || '>, AE: <@' || slack_org_ae_user_id || '>' as message
from filtered_data

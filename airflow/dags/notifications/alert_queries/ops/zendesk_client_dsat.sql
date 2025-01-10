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
    select
        user_id,
        profile_organization_id,
        name,
        email,
        assignee_direct_manager_email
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
    from analytics.zendesk.zendesk_support_deel__groups
),

profile_data as (
    select *
    from analytics.core.dim_profile
    where profile_type = 'client'
),

task_execution_data as (
    -- extract task execution details and calculate the previous start time
    select
        dag_start_at,
        lead(dag_start_at) over (
            partition by dag_id, task_id
            order by dag_executed_at desc
        ) as previous_dag_start_at,
        dag_end_at
    from transformation.stg_airflow_deel.stg_airflow_deel__tasks

    where
        dag_id = 'dbt_core_customer_support'
        and task_id = 'dbt_build'
        and (is_run_success or dag_end_at is null)

    order by 1 desc
    limit 2
),

zendesk_table_metadata as (
    -- retrieve metadata for the zendesk tickets table
    select created as zendesk_table_created_at
    from analytics.information_schema.tables

    where
        table_schema = 'ZENDESK'
        and table_name = 'ZENDESK_SUPPORT_DEEL__SATISFACTION_RATING'
),

adjusted_task_data as (
    -- adjust the dag end timestamp and calculate time differences
    select
        ted.*,
        coalesce(
            ted.dag_end_at,
            iff(ted.dag_start_at > ztm.zendesk_table_created_at, null, ztm.zendesk_table_created_at)
        ) as adjusted_dag_end_at,
        datediff(
            minute,
            coalesce(
                ted.dag_end_at,
                iff(ted.dag_start_at > ztm.zendesk_table_created_at, null, ztm.zendesk_table_created_at)
            ),
            current_timestamp()
        ) as end_time_difference
    from task_execution_data as ted
        cross join zendesk_table_metadata as ztm

    where end_time_difference <= 60
),

date_filter as (
    select
        min(previous_dag_start_at) as filter_from_timestamp,
        max(dag_start_at) as filter_to_timestamp
    from adjusted_task_data
),

ticket_satisfaction as (
    select zsr.*
    from analytics.zendesk.zendesk_support_deel__satisfaction_rating as zsr
        inner join date_filter
            on zsr.csat_inserted_at between date_filter.filter_from_timestamp and date_filter.filter_to_timestamp
    where
        zsr.csat_score in ('1', '2', '3')
),

filtered_data as (
    select
        tickets.ticket_id,
        'https://letsdeel.zendesk.com/agent/tickets/' || tickets.ticket_id as ticket_link,
        'https://admin.deel.network/organizations/' || organization.organization_id || '/overview' as org_admin_link,
        requester.email as requester_email,
        requester.name as requester_name,
        coalesce(organization.name, 'Org Name not-provided.') as organization_company_name,
        coalesce('<@' || slack_csm.slack_user_id || '>', 'Missing POC') as slack_csm_user_id,
        coalesce('<@' || slack_org_ae.slack_user_id || '>', 'Missing POC') as slack_org_ae_user_id,
        round(satisfaction_rating.csat_score, 0) as satisfaction_rating_cs_score,
        coalesce(groups.name, 'Group not-provided.') as groups_name,
        case when groups_name like ('%Client Pod%') then 'CC: <!subteam^S07S18Z15AQ> ' else '' end as slack_client_pod_group,
        coalesce(tickets.subject, 'Ticket Subject not-provided') as tickets_subject,
        coalesce(case
            when regexp_count(satisfaction_rating.csat_additional_feedback, '\n') > 0
                then
                    -- Multiple paragraphs: format with `>` for each subsequent paragraph
                    regexp_replace(
                        regexp_replace(
                            regexp_replace(
                                '"' || satisfaction_rating.csat_additional_feedback || '"',
                                '[ ]+\n', '\n'
                            ),
                            '\n\n', '_\n> _'
                        ),
                        '\n', '_\n> _'
                    )
            else
                -- Single paragraph: leave the text as is
                '"' || satisfaction_rating.csat_additional_feedback || '"'
        end, 'No additional feedback.')
            as satisfaction_rating_cs_additional_feedback,
        coalesce('<@' || slack_assignee.slack_user_id || '>', 'Missing Assignee') as slack_assignee_user_id,
        coalesce('<@' || slack_assignee_manager.slack_user_id || '>', 'Missing Assignee Manager') as slack_assignee_manager_user_id

    from processed_tickets as tickets
        left join zendesk_users as assignee
            on tickets.assignee_id = assignee.user_id
        left join zendesk_users as requester
            on tickets.requester_id = requester.user_id
        left join ticket_groups as groups
            on tickets.group_id = groups.group_id
        inner join ticket_satisfaction as satisfaction_rating
            on tickets.ticket_id = satisfaction_rating.ticket_id
        inner join dim_organization as organization
            on coalesce(requester.profile_organization_id, tickets.ticket_linked_organization_id) = organization.organization_id
        inner join profile_data as enduser_profile
            on requester.email = enduser_profile.email
        left join slack_users as slack_org_ae
            on organization.account_owner_email = slack_org_ae.profile_email
        left join slack_users as slack_csm
            on organization.csm_email = slack_csm.profile_email
        left join slack_users as slack_assignee
            on assignee.email = slack_assignee.profile_email
        left join slack_users as slack_assignee_manager
            on assignee.assignee_direct_manager_email = slack_assignee_manager.profile_email

)

--select distinct groups_name, groups_name like ('%Client Pod%') from filtered_data order by 1;
select
    '🚨 <mailto:' || requester_email || '|' || requester_name || '> from '
    || '<' || org_admin_link || '|' || organization_company_name || '> gave a '
    || satisfaction_rating_cs_score || ' CSAT score to ' || groups_name || '’s ticket <' || ticket_link || '|#' || ticket_id || '>\n\n'
    || '>*Ticket Subject:* ' || tickets_subject || '\n'
    || '>*CSAT Comment:* _' || satisfaction_rating_cs_additional_feedback || '_\n'
    || '>*Assignee:* ' || slack_assignee_user_id || ' (cc: ' || slack_assignee_manager_user_id || ')\n'
    || '>*GTM POCs:* CSM: ' || slack_csm_user_id || ', AE: ' || slack_org_ae_user_id || '\n'
    || slack_client_pod_group as message
from filtered_data

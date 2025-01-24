--Abusive Customer Alerts

with dim_organization as (
    select *
    from analytics.core.dim_organization
    where
        total_contracts_ever > 0
        or account_id is not null
        or is_deel_it_enabled
),

zendesk_tickets as (
    select 
        assignee_id,
        requester_id,
        ticket_linked_organization_id,
        ticket_id,
        created_at
    from analytics.zendesk.zendesk_support_deel__tickets
    where
        status != 'deleted'
),

assignee_users as (
    select *
    from analytics.zendesk.zendesk_support_deel__users
),

requester_users as (
    select *
    from analytics.zendesk.zendesk_support_deel__users
),

slack_users as ( -- retrieves Slack user information for linking with Jira issues
    select
        slack_user_id,
        profile_email
    from transformation.stg_slack_deel.stg_slack_deel__users
),

task_execution_data as (
    -- extract task execution details and calculate the previous start time
    select
        dag_start_at,
        lead(dag_start_at) over (
            partition by dag_id, task_id
            order by dag_executed_at desc
        ) as previous_dag_start_at,
        dag_end_at,
        max(dag_start_at) over (partition by task_id) as max_started_at
    from transformation.stg_airflow_deel.stg_airflow_deel__tasks

    where dag_id = 'dbt_core_customer_support'
        and task_id = 'dbt_build'
),

zendesk_table_metadata as (
    -- retrieve metadata for the zendesk tickets table
    select last_altered as zendesk_table_last_altered_at
    from analytics.information_schema.tables
    where
        table_schema = 'ZENDESK'
        and table_name = 'ZENDESK_SUPPORT_DEEL__TICKETS'
),

adjusted_task_data as (
    -- adjust the dag end timestamp and calculate time differences
    select
        task_execution_data.*,
        least_ignore_nulls(
                dag_end_at,
                iff(dag_start_at > zendesk_table_metadata.zendesk_table_last_altered_at, null, zendesk_table_metadata.zendesk_table_last_altered_at)
            ) as adjusted_end_time,
        datediff(minute, adjusted_end_time, current_timestamp()) as end_time_difference
    from task_execution_data
        cross join zendesk_table_metadata
    where (dag_end_at is not null  or (dag_start_at = max_started_at and dag_end_at is null))
    and end_time_difference <= 60
),

date_filter as (
    select
        min(previous_dag_start_at) as filter_from_timestamp,
        max(dag_start_at) as filter_to_timestamp
    from adjusted_task_data
),

comments_alert as (
    select
        ticket_id,
        min(created) as min_comment_alerted_at

    from transformation.ops.int_zendesk_support_deel__tickets_base_conversation
    where
        role = 'agent'
        and (
            body like '%language is not acceptable%'
            or body like '%calm and respectful manner%'
        )
    group by 1
),

tag_alerts as (
    select
        ticket_id,
        min(updated) as min_tag_alerted_at

    from transformation.stg_zendesk_support.stg_zendesk_support_deel__tickets_tag_history
    where
        tag = 'abusive_customer'
        and is_still_tagged = true
    group by 1
),

tags_comments_alerts as (
    select
        coalesce(ca.ticket_id, ta.ticket_id) as ticket_id,
        least_ignore_nulls(ta.min_tag_alerted_at, ca.min_comment_alerted_at) as min_alert_at
        
    from comments_alert as ca
        full outer join tag_alerts as ta
            on ca.ticket_id = ta.ticket_id
        inner join date_filter
            on min_alert_at between date_filter.filter_from_timestamp and date_filter.filter_to_timestamp
),

latest_ticket as (
    select
        tickets.assignee_id,
        tickets.requester_id,
        ticket_linked_organization_id,
        tca.ticket_id as latest_ticket_id,
        tickets.created_at as latest_ticket_date,
        count(*) over (partition by tickets.requester_id) as ticket_count
    from tags_comments_alerts as tca
    left join zendesk_tickets as tickets
            on tca.ticket_id = tickets.ticket_id
),

aggregated_data as (
    select
        '<@U02JQATJ5TM>' as slack_user_id,
        requester.name as profile_first_name,
        coalesce(organization.name, 'not-provided') as organization_company_name,
        coalesce(su_requester_csm.slack_user_id, 'not-provided') as organization_csm_slack_user_id,
        coalesce(su_org_acct_owner.slack_user_id, 'not-provided') as organization_acct_owner_slack_user_id,
        coalesce(su_assignee_manager.slack_user_id, 'not-provided') as assignee_manager_slack_user_id,
        coalesce(requester.profile_type, 'not-provided') as requester_profile_type,
        coalesce(requester.email, 'not-provided') as requester_email,
        latest_ticket.latest_ticket_id,
        coalesce(
            'https://letsdeel.zendesk.com/agent/tickets/' || latest_ticket.latest_ticket_id,
            'not-provided'
        ) as latest_ticket_link,
        coalesce(
            'https://admin.deel.network/users/' || organization.organization_id || '/contracts',
            'not-provided'
        ) as contract_link,
        latest_ticket_date

    from latest_ticket
        inner join requester_users as requester
            on latest_ticket.requester_id = requester.user_id
        left join dim_organization as organization
            on coalesce(requester.profile_organization_id, latest_ticket.ticket_linked_organization_id) = organization.organization_id
        left join analytics.core.dim_profile as enduser_profile
            on requester.email = enduser_profile.email
        left join assignee_users as assignee
            on latest_ticket.assignee_id = assignee.user_id
        left join slack_users as su_assignee_manager
            on assignee.assignee_direct_manager_email = su_assignee_manager.profile_email
        left join slack_users as su_requester_csm
            on organization.csm_email = su_requester_csm.profile_email
        left join slack_users as su_org_acct_owner
            on organization.account_owner_email = su_org_acct_owner.profile_email

    qualify row_number() over (partition by latest_ticket.requester_id order by latest_ticket.latest_ticket_date desc) = 1
)

select
    '<@' || organization_csm_slack_user_id || '>, <@'
    || organization_acct_owner_slack_user_id || '>, '
    || profile_first_name || ' from *'
    || organization_company_name
    || '* has been flagged for *abusive language* to our support teams.' || '\n'
    || 'Please *review and reach out* to your client POC if you find it appropriate.\n\n'
    || '>*Flagged ticket:* ' || latest_ticket_link || '\n'
    || '>*Contract Link:* ' || contract_link || '\n'
    || '>*Worker Type:* ' || requester_profile_type || '\n'
    || '>*Abusive Worker Email:* ' || requester_email || '\n'
    || 'CC: ' || slack_user_id || ', <@' || assignee_manager_slack_user_id || '>' as message
from aggregated_data

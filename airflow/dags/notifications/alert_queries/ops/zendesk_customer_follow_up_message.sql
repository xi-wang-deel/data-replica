--ZENDESK CUSTOMER FOLLOW UP MESSAGES

with base_data as (
    -- Extract the base data with required fields
    select
        c.unique_key,
        c.ticket_id,
        t.requester_id,
        t.assignee_id,
        t.group_id,
        c.created,
        c.user_id,
        c.role,
        c.user_email,
        c.body,
        c.is_public,
        c.is_last_comment_on_ticket,
        c.is_user_followup_after_2hs,
        c.consecutive_comments_by_user_after_2hs as num_unreplied_messages
    from transformation.ops.int_zendesk_support_deel__tickets_base_conversation as c
        left join analytics.zendesk.zendesk_support_deel__tickets as t
            on c.ticket_id = t.ticket_id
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

profile_max_data as (
    -- Get max profile type for each email
    select
        lower(email) as user_email,
        max(profile_type) as profile_type
    from analytics.core.dim_profile
    group by 1
),

ticket_groups as (
    select
        group_id,
        name as group_name
    from analytics.zendesk.zendesk_support_deel__groups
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
    from transformation.information_schema.tables

    where
        table_schema = 'OPS'
        and table_name = 'INT_ZENDESK_SUPPORT_DEEL__TICKETS_BASE_CONVERSATION'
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

profile_data as (
    -- Join max profile type data back to ticket data
    select
        base_data.*,
        assignee_manager_slack_user.slack_user_id as assignee_slack_user,
        assignee_manager_slack_user.slack_user_id as assignee_manager_slack_user,
        profile_max_data.profile_type,
        requester.name as requester_name,
        requester.email as requester_email,
        ticket_groups.group_name
    from base_data
        left join profile_max_data
            on base_data.user_email = profile_max_data.user_email
        left join zendesk_users as assignee
            on base_data.assignee_id = assignee.user_id
        left join zendesk_users as requester
            on base_data.requester_id = requester.user_id
        left join slack_users as assignee_slack_user
            on assignee.email = assignee_slack_user.profile_email
        left join slack_users as assignee_manager_slack_user
            on assignee.assignee_direct_manager_email = assignee_manager_slack_user.profile_email
        left join ticket_groups
            on base_data.group_id = ticket_groups.group_id
        inner join date_filter
            on base_data.created between date_filter.filter_from_timestamp and date_filter.filter_to_timestamp
),

followup_conditions as (
    -- Add the flag for unanswered follow-up messages
    select
        *,
        (
            is_last_comment_on_ticket = true
            and is_user_followup_after_2hs = true
            and user_email not like '%@deel.com'
            and is_public = true
            and profile_type is not null
            and role = 'end-user'
        ) as is_unanswered_followup_message
    from profile_data
),

time_filtered_followups as (
    -- Filter messages created at least 2 hours ago
    select
        ticket_id,
        'https://letsdeel.zendesk.com/agent/tickets/' || ticket_id || '|#' || ticket_id as ticket_link,
        coalesce('<@' || assignee_slack_user || '>', 'Missing Assignee') as assignee_slack_user,
        coalesce('<@' || assignee_manager_slack_user || '>', 'Missing Assignee Manager') as assignee_manager_slack_user,
        '<mailto:' || requester_email || '|' || requester_name || '>' as request_email,
        group_name

    from followup_conditions
    where is_unanswered_followup_message
)

select
    ':wave: Hi ' || assignee_slack_user
    || ', our customer, ' || request_email || ' is following up on ' || group_name || '’s ticket <' || ticket_link || '>.\n'
    || 'Please respond ASAP. CC ' || assignee_manager_slack_user || '.' as slack_message
from time_filtered_followups

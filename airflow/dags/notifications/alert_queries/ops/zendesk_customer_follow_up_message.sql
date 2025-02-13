--Customer follow up messages non payroll groups

with conversations as (
    select * 
    from transformation.ops.int_zendesk_support_deel__tickets_base_conversation

),

agent_recent_chats as (
    select ticket_id
    from conversations
    where role = 'agent'
    and created > dateadd('day', -1, current_timestamp())
    group by 1
),

base_data as (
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
        c.type,
        c.body,
        c.is_public,
        c.is_last_comment_on_ticket,
        c.is_user_followup_after_2hs,
        c.consecutive_comments_by_user_after_2hs as num_unreplied_messages,
        t.all_tags_aggregated like '%eor^_onboarding^_2.0%' escape '^' as is_eor_onboarding
        
    from transformation.ops.int_zendesk_support_deel__tickets_base_conversation as c
        left join analytics.zendesk.zendesk_support_deel__tickets as t
            on c.ticket_id = t.ticket_id
        left join agent_recent_chats as arc
            on c.ticket_id = arc.ticket_id
    where t.status <> 'solved'
    and not t.all_tags_aggregated like '%sunshine^_conversation' escape '^'
    and arc.ticket_id is null --only filters chats where the agent has not replied in the last 24 hours
    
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
        lower(pr.email) as user_email,
        max(pr.profile_type) as profile_type
    from analytics.core.dim_profile as pr
    group by 1
),

ticket_groups as (
    select
        group_id,
        name as group_name
    from analytics.zendesk.zendesk_support_deel__groups
    where group_category not in ('Payroll')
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

profile_data as (
    -- Join max profile type data back to ticket data
    select
        base_data.*,
        assignee_slack_user.slack_user_id as assignee_slack_user,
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
        inner join ticket_groups
            on base_data.group_id = ticket_groups.group_id
),

followup_conditions as (
    -- Add the flag for unanswered follow-up messages
    select *,
            (
                is_user_followup_after_2hs = true
                and user_email not like '%@deel.com'
                and is_public = true
                and role = 'end-user'
                and profile_type is not null
            ) as is_followup_message,
            coalesce(lag(is_followup_message) over (partition by ticket_id order by created), false) as was_previous_message_followup,
            datediff(hour, lag(created) over (partition by ticket_id order by created asc), created) as hours_dif,
            iff(row_number() over (partition by ticket_id order by created) = 1 and is_eor_onboarding, true, false) as is_eor_onboarding_follow_up
    from profile_data
    where is_followup_message 
),

time_filtered_followups as (
    
    select
        fuc.ticket_id,
        'https://letsdeel.zendesk.com/agent/tickets/' || fuc.ticket_id || '|#' || fuc.ticket_id as ticket_link,
        coalesce('<@' || fuc.assignee_slack_user || '>', 'Missing Assignee') as assignee_slack_user,
        coalesce('<@' || fuc.assignee_manager_slack_user || '>', 'Missing Assignee Manager') as assignee_manager_slack_user,
        '<mailto:' || fuc.requester_email || '|' || fuc.requester_name || '>' as request_email,
        fuc.group_name,
        fuc.created as message_sent_at,
        case 
            when length(fuc.body) > 75
                then left(fuc.body, 75) || '...'
            else fuc.body
        end as shortened_message,
        '"' ||  case
                    when regexp_count(shortened_message, '\n') > 0
                        then
                            -- Multiple paragraphs: format with `>` for each subsequent paragraph
                            regexp_replace(
                                regexp_replace(
                                    regexp_replace(
                                        shortened_message,
                                        '[ ]+\n', '\n'
                                    ),
                                    '(\\n)(\\s*\\n)+', '\\1'
                                ),
                                '\\n', '_\n>\n> _'
                            )
                    else shortened_message
                end 
        || '"' as shorted_formatted_nessage
        
    from followup_conditions fuc
        inner join date_filter
            on fuc.created between date_filter.filter_from_timestamp and date_filter.filter_to_timestamp
            
    where ((fuc.is_last_comment_on_ticket = true and fuc.is_followup_message = true and fuc.was_previous_message_followup = false) 
    or (fuc.is_last_comment_on_ticket = true and fuc.is_followup_message = true and fuc.hours_dif >= 24))
    and is_eor_onboarding_follow_up = false
)

select
    ':wave: Hi ' || assignee_slack_user || ', our customer, ' || request_email || ' is following up on *' || group_name || '*’s ticket *<' || ticket_link || '>*.\n'
    || '>*Message sent at:* _' || message_sent_at || ' UTC_\n'
    || '>*Message Preview:*\n> _' || shorted_formatted_nessage || '_\n'
    || 'Please respond ASAP. CC ' || assignee_manager_slack_user || '.\n' ||
    'Non Payroll Group (to be removed when merged)' as slack_message
from time_filtered_followups

--Customer Reachout > 3 times Alerts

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
        t.ticket_id,
        t.requester_id,
        t.created_at,
        t.status,
        t.all_tags_aggregated,
        t.group_id,
        t.ticket_linked_organization_id
    from analytics.zendesk.zendesk_support_deel__tickets as t
        left join analytics.zendesk.zendesk_support_deel__groups as g
            on t.group_id = g.group_id
    where
        t.all_tags_aggregated like '%support^_ticket%' escape '^'
        and not (
            t.all_tags_aggregated like '%peo^_domain%' escape '^'
            or t.all_tags_aggregated like '%assigned^_to^_credit^_control%' escape '^'
            or t.all_tags_aggregated like '%country^_pod%' escape '^'
        )
        and t.status != 'deleted'
        and (
            g.name not like '%Client Pod%'
            and g.name not like '%Client Senior%'
            or g.name is null
        )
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
        dateadd(hour, -1, date_trunc(hour, min(dag_start_at))) as filter_to_timestamp,
        dateadd(hour, -1, filter_to_timestamp) as filter_from_timestamp,
        current_timestamp()
    from adjusted_task_data
),

processed_tickets as (
    select zt.*
    from zendesk_tickets as zt
        inner join date_filter as df
            on date_trunc(hour, zt.created_at) between df.filter_from_timestamp and df.filter_to_timestamp
),

filtered_requesters as (
    select *
    from analytics.zendesk.zendesk_support_deel__users
    where
        email not like '%@deel.com%' or email is null
        and profile_type like '%contractor%'
),

latest_ticket as (
    select
        requester_id,
        ticket_linked_organization_id,
        ticket_id as latest_ticket_id,
        created_at as latest_ticket_date,
        count(*) over (partition by requester_id) as ticket_count
    from processed_tickets
),

aggregated_data as (
    select
        '<!subteam^S07P0P56LHZ> ' as slack_group_user_id,
        latest_ticket.requester_id,
        requester.name as profile_first_name,
        coalesce(enduser_profile.phone_number, 'not-provided') as phone_number,
        coalesce(enduser_profile.email, 'not-provided') as email,
        organization.organization_id,
        coalesce(enduser_profile.country, 'not-provided') as requester_country,
        latest_ticket.latest_ticket_id,
        latest_ticket.latest_ticket_date,
        coalesce(
            'https://letsdeel.zendesk.com/agent/tickets/' || latest_ticket.latest_ticket_id,
            'not-provided'
        ) as latest_ticket_link,
        
        'https://admin.deel.network/users/' || organization.organization_id || '/contracts' as contract_link,
        latest_ticket.ticket_count
    from latest_ticket
        inner join filtered_requesters as requester
            on latest_ticket.requester_id = requester.user_id
        left join dim_organization as organization
            on coalesce(
                requester.profile_organization_id,
                latest_ticket.ticket_linked_organization_id
            ) = organization.organization_id
        left join analytics.core.dim_profile as enduser_profile
            on requester.email = enduser_profile.email
    where
        latest_ticket.ticket_count > 2
        and organization.organization_id is not null

    qualify row_number() over (
        partition by latest_ticket.requester_id
        order by latest_ticket.latest_ticket_date desc
    ) = 1
)

 
select
    ':bell: *Support Alert: ' || profile_first_name || '* :bell:\n'
    || slack_group_user_id || '\n\n'
    || '>*Ticket Count:* ' || profile_first_name || ' has reached out *' || ticket_count
    || ' times* to support in the last 2 hours. Please review and respond.\n'
    || '>*Latest Ticket:* <' || latest_ticket_link || '|#' || latest_ticket_id || '> \n'
    || '>*Contract Link:* <' || contract_link || '|#' || organization_id || '> \n'
    || '>*Country:* ' || requester_country || '\n'
    || '>*Phone Number:* ' || phone_number || '\n'
    || '>*Email:* ' || email as message
from aggregated_data

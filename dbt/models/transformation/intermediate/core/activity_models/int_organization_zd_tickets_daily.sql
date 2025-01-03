-- int_organization_zd_tickets_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with zd_tickets_daily as ( -- import zendesk activity model
    select
        *,
        coalesce(ticket_linked_organization_id::text, 'no_organization_attributed') as organization_id
    from {{ ref('int_zendesk_support_deel__agent_tickets_daily_activity') }}
    where d_date between '2023-06-14' and dateadd(day, -1, current_date()) -- to match date range of int_daily_activity

),

ticket_metrics_daily as ( -- group by day and create zendesk KPI
    select
        {{ dbt_utils.generate_surrogate_key(['d_date', 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        d_date as reporting_date,
        organization_id,
        business_unit,
        primary_product_code,
        count(distinct iff(is_ticket_created = true, ticket_id, null)) as zd_tickets_created,
        count(distinct iff(was_first_escalated_by_agent = true, ticket_id, null)) as zd_tickets_first_escalated,
        count(distinct iff(was_finally_solved_by_agent = true, ticket_id, null)) as zd_tickets_solved,
        count(distinct iff(was_first_solved_by_agent = true, ticket_id, null)) as zd_tickets_first_solved,
        count(distinct iff(ticket_times_reopened_by_end_user > 0, ticket_id, null)) as zd_tickets_reopened_by_end_user,
        sum(ticket_csat_score_for_agent) as zd_csat_total_score,
        count(distinct iff(ticket_csat_score_for_agent is not null, ticket_id, null)) as zd_tickets_with_csat,
        count(distinct iff(ticket_csat_score_for_agent > 3, ticket_id, null)) as zd_tickets_with_positive_csat,
        count(distinct iff(ticket_csat_score_for_agent = 3, ticket_id, null)) as zd_tickets_with_neutral_csat,
        count(distinct iff(ticket_csat_score_for_agent < 3, ticket_id, null)) as zd_tickets_with_negative_csat,
        sum(first_reply_breach_count_by_agent) as zd_frt_breaches,
        sum(first_reply_time_activations) as zd_frt_instances,
        sum(next_reply_breach_count_by_agent) as zd_nrt_breaches,
        sum(next_reply_time_activations) as zd_nrt_instances,
        sum(resolution_time_breach_count_by_agent) as zd_trt_breaches,
        sum(resolution_time_activations) as zd_trt_instances,
        sum(requester_wait_time_breach_count_by_agent) as zd_tpt_breaches,
        sum(requester_wait_time_activations) as zd_tpt_instances,
        sum(total_business_seconds_used_to_fulfill_frt_by_agent) as zd_total_business_seconds_used_to_fulfill_frt,
        sum(total_business_seconds_used_to_fulfill_nrt_by_agent) as zd_total_business_seconds_used_to_fulfill_nrt,
        sum(total_business_seconds_used_to_fulfill_trt_by_agent) as zd_total_business_seconds_used_to_fulfill_trt,
        sum(total_business_seconds_used_to_fulfill_tpt_by_agent) as zd_total_business_seconds_used_to_fulfill_tpt

    from zd_tickets_daily
    group by all
)

select *
from ticket_metrics_daily

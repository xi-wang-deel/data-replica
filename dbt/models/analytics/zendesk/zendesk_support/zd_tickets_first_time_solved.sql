{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with comment_sequence as (
    select
        tc.ticket_id,
        tc.created,
        row_number() over (partition by tc.ticket_id order by tc.created asc) as comment_sequence
    from
         {{ ref('zd_tickets_comment') }} as tc
),

base as (
    select
        tfh.ticket_id,
        tfh.user_id,
        u.name,
        case
            when tfh.field_name = 'status' and tfh.value = 'solved' then tfh.updated
        end as time_response
    from
        {{ ref('zd_tickets_field_history') }} as tfh
    left join comment_sequence as tc
        on tc.ticket_id = tfh.ticket_id
        and tc.comment_sequence = 2
    left join
        {{ ref('zd_users') }} as u
        on u.id = tfh.user_id
    where time_response is not null
)

select
    b.ticket_id,
    b.user_id,
    b.name,
    max(b.time_response) as time_response
from base as b
group by 1,2,3



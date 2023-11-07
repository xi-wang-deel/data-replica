{{
    config(
        materialized = 'table',
        unique_key = 'zd_support_ticket_id',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        tags = ['alerting_system', 'daily'],
        enabled = false
    )
}}

with

filtered_zd_tickets as (
    select *
    from {{ ref('zendesk_support_deel__tickets') }}
    where form_name != 'Support Internal requests'
    and via_channel != 'side_conversation'
    and last_chat_load_root_cause not in
        ('other__internal_email',
         'other__duplicate_conversation__duplicate_conversation',
         'other__random/spam__random/spam')
),

zd_groups as (
    select *
    from {{ ref('stg_zendesk_support_deel__groups') }}
),

zd_support_tickets as (
    select
        tickets.ticket_id as zd_support_ticket_id,
        tickets.created_at,

        tickets.last_chat_load_root_cause,
        tickets.root_cause_team,
        tickets.all_tags_aggregated as tags,
        tickets.last_root_cause_date
    from filtered_zd_tickets as tickets
    join zd_groups as groups
        on tickets.group_id = groups.group_id
    where (groups.name in ('Norah', 'Support L1')
    or tickets.first_group_ever in ('Norah', 'Support L1'))
)

select * from zd_support_tickets

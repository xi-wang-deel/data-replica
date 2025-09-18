-- int_front_deel__conversation_tag_history.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['front'],
    enabled = false
) }}

with conversation_tag_history as (
    select *
    from {{ ref('stg_front_deel__conversation_tag_history') }}
),

tags as (
    select *
    from {{ ref('stg_front_deel__tag') }}
),

rules as (
    select *
    from {{ ref('stg_front_deel__rule') }}
),

teammates as (
    select *
    from {{ ref('stg_front_deel__teammate') }}
),

final as (
    select
        -- IDs
        c.conversation_id,
        c.tag_id,
        c.source_teammate_id,
        c.source_rule_id,
        {{ dbt_utils.generate_surrogate_key(['c.conversation_id', 'c.tag_id', 'c.tag_event_type', 'c.tag_updated_at']) }} as unique_key,

        -- Strings
        c.tag_source_type,
        c.tag_event_type,
        t.tag_name,
        r.rule_name,
        tm.teammate_email,

        -- Timestamps
        c.tag_updated_at,
        lead(case when c.tag_event_type = 'untag' then date_trunc('second', c.tag_updated_at) end)
            over (partition by c.conversation_id, c.tag_id order by c.tag_updated_at)
            as tag_removed_at
    from
        conversation_tag_history as c
        left join tags as t
            on c.tag_id = t.tag_id
        left join rules as r
            on c.source_rule_id = r.rule_id
        left join teammates as tm
            on c.source_teammate_id = tm.teammate_id
)

select *
from final

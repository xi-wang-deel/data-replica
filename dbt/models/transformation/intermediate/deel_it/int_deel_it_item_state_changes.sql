-- int_deel_it_item_state_changes

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with item_log_events as (

    select
        cast(created_at as date) as apply_from,
        item_id,
        grade
    from {{ ref('int_deel_it_item_logs') }}

),

item_logs_with_end as (

    select
        apply_from,
        item_id,
        grade,
        lead(apply_from) over (
            partition by item_id
            order by apply_from
        ) as apply_to
    from item_log_events

),

final as (

    select
        item_id,
        grade,
        apply_from,
        apply_to
    from item_logs_with_end
    where
        apply_to is null
        or apply_from != apply_to

)

select * from final

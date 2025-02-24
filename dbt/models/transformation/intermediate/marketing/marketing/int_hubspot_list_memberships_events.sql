-- int_hubspot_list_memberships_events

{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with lists as (
    select * from {{ ref('stg_hubspot_deel__lists') }}
),

list_memberships as (
    select * from {{ ref('stg_hubspot_deel__list_memberships') }}
    -- Filter out dirty events from the future, so that they don't throw off max(event_at) in the next step
    where added_at::date <= current_date
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['lm.hubspot_id', 'lm.list_id']) }} as unique_key,
        lm.hubspot_id,
        lm.list_id,

        -- Strings
        l.list_name as event_label,
         -- These lists are newly created and have not been backfilled yet; currently, contains no data.
        case
          when l.list_name = 'lead buy list uploaded'
            then 'list_uploaded'
          when l.list_name = 'content syndication engaged'
            then 'content_syndication_engaged'
        end as event_action,
        iff(l.list_name = 'lead buy list uploaded', 'leadbuy', null) as event_category,

        -- Timestamps
        lm.added_at as event_at
    from lists as l
        inner join list_memberships as lm
            on l.list_id = lm.list_id
)

select * from final

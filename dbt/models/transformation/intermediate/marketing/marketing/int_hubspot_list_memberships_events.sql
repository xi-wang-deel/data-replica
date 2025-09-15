-- int_hubspot_list_memberships_events

{{
  config(
    materialized = 'incremental',
    transient = false,
    unique_key = 'unique_key',
    on_schema_change = 'sync_all_columns',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with lists as (
    select * -- noqa
    from {{ ref('stg_hubspot_deel__lists') }}
    -- For lead scoring we are only looking at two specific lists which are relatively small, narrowing down to just these
    -- to avoid pulling in the whole object (100m rows)
    where list_id in (27727, 27726)
),

list_memberships as (
    select *
    from {{ ref('stg_hubspot_deel__list_memberships') }}
    -- Filter out dirty events from the future, so that they don't throw off max(event_at) in the next step
    where
        added_at::date <= current_date
        and list_id in (27727, 27726)
    {% if is_incremental() %}
        and added_at >= (select max(a.event_at) from {{ this }} as a) -- noqa
    {% endif %}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['lm.hubspot_id', 'lm.list_id']) }} as unique_key,
        lm.hubspot_id,
        lm.list_id,

        -- Strings
        l.list_name as event_label,
        'list_uploaded' as event_action,
        case
            when l.list_name = 'lead buy list uploaded for lead scoring'
                then 'lead_purchase'
            when l.list_name = 'content syndication engaged'
                then 'content_syndication'
        end as event_category,
        null as event_override_attribute,
        l.list_name as event_asset,

        -- Dates
        lm.added_at::date as event_date,

        -- Timestamps
        lm.added_at as event_at
    from lists as l
        inner join list_memberships as lm
            on l.list_id = lm.list_id
)

select * from final

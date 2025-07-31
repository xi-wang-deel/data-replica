-- int_deel_it_item_inventory_daily

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with calendar as (

    select
        date_day,
        is_last_day_of_week,
        is_last_day_of_month
    from {{ ref('int_deel_it_calender') }}
    where
        date_day >= date('2023-09-18')  -- First date raw data exists
        and date_day < current_date()

),

item_events as (

    select
        item_id,
        assigned_user_id,
        created_at,
        hofy_subsidiary_id,
        location,
        item_status,
        ownership,
        assigned_warehouse_id,
        status,
        item_event_type,
        initial_cost_currency,
        initial_cost_amount,
        current_value_currency,
        current_value_amount
    from {{ ref('stg_deel_it_public__item_events') }}

),

daily_events_cross as (

    select
        calendar.date_day,
        calendar.is_last_day_of_week,
        calendar.is_last_day_of_month,
        item_events.item_id,
        item_events.assigned_user_id,
        item_events.created_at,
        item_events.hofy_subsidiary_id,
        item_events.location,
        item_events.item_status,
        item_events.ownership,
        item_events.assigned_warehouse_id,
        item_events.status,
        item_events.item_event_type,
        item_events.initial_cost_currency,
        item_events.initial_cost_amount,
        item_events.current_value_currency,
        item_events.current_value_amount,
        row_number() over (
            partition by item_events.item_id, calendar.date_day
            order by item_events.created_at desc
        ) as idx_event_seq
    from calendar
        cross join item_events
    where cast(item_events.created_at as date) <= calendar.date_day

),

user_to_organization as (

    select
        id as user_id,
        organization_id
    from {{ ref('stg_deel_it_public__users') }}

),

item_to_product_category as (

    select
        items.id as item_id,
        items.variant_id,
        items.public_id,
        variants.product_id,
        variants.parent_product_category
    from {{ ref('stg_deel_it_public__items') }} as items
        left join {{ ref('int_deel_it_variants') }} as variants
            on items.variant_id = variants.id

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['daily_events_cross.date_day', 'daily_events_cross.item_id']) }} as unique_key,
        daily_events_cross.date_day,
        daily_events_cross.is_last_day_of_week,
        daily_events_cross.is_last_day_of_month,
        daily_events_cross.item_id,
        item_to_product_category.variant_id,
        item_to_product_category.public_id,
        item_to_product_category.parent_product_category,
        daily_events_cross.assigned_user_id,
        user_to_organization.organization_id,
        daily_events_cross.created_at,
        daily_events_cross.hofy_subsidiary_id,
        daily_events_cross.location,
        daily_events_cross.item_status,
        daily_events_cross.ownership,
        daily_events_cross.assigned_warehouse_id,
        daily_events_cross.status,
        daily_events_cross.item_event_type,
        daily_events_cross.initial_cost_currency,
        daily_events_cross.initial_cost_amount,
        daily_events_cross.current_value_currency,
        daily_events_cross.current_value_amount
    from daily_events_cross
        left join user_to_organization
            on daily_events_cross.assigned_user_id = user_to_organization.user_id
        left join item_to_product_category
            on daily_events_cross.item_id = item_to_product_category.item_id
    where daily_events_cross.idx_event_seq = 1

)

select * from final

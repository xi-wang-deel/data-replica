-- fact_deel_it_fixed_assets_daily.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
) }}

with calendar as (

    select
        date_day,
        is_last_day_of_month
    from {{ ref('int_deel_it_calender') }}
    where
        date_day >= date('2023-09-18')  -- First date raw data exists
        and date_day < current_date()

),

item_depreciations as (

    select
        id,
        item_id,
        fixed_asset_id,
        hofy_subsidiary_id,
        created_at,
        calculated_at,
        net_book_value_amount,
        net_book_value_currency
    from {{ ref('stg_deel_it_public__item_depreciations') }}

),

daily_depreciations_cross as (

    select
        date_day,
        is_last_day_of_month,
        id,
        item_id,
        fixed_asset_id,
        hofy_subsidiary_id,
        created_at,
        calculated_at,
        net_book_value_amount,
        net_book_value_currency,
        row_number() over (
            partition by item_id, date_day
            order by calculated_at desc
        ) as idx_depreciation_seq
    from calendar
        cross join item_depreciations
    where cast(item_depreciations.calculated_at as date) < calendar.date_day

),

raw_daily_depreciations as (

    select
        date_day,
        is_last_day_of_month,
        id,
        item_id,
        fixed_asset_id,
        hofy_subsidiary_id,
        created_at,
        calculated_at,
        net_book_value_amount,
        net_book_value_currency
    from daily_depreciations_cross
    where idx_depreciation_seq = 1

),

fixed_assets as (

    select
        id,
        fixed_asset_type,
        disposed_at,
        value_at_activation_amount,
        value_at_activation_currency
    from {{ ref('stg_deel_it_public__fixed_assets') }}

),

daily_item_initial_costs as (

    select
        date_day,
        item_id,
        initial_cost_currency,
        initial_cost_amount
    from {{ ref('int_deel_it_item_inventory_daily') }}

),

daily_fixed_assets as (

    select
        raw_daily_depreciations.date_day,
        raw_daily_depreciations.is_last_day_of_month,
        raw_daily_depreciations.id,
        raw_daily_depreciations.item_id,
        raw_daily_depreciations.fixed_asset_id,
        raw_daily_depreciations.hofy_subsidiary_id,
        raw_daily_depreciations.created_at,
        raw_daily_depreciations.calculated_at,
        raw_daily_depreciations.net_book_value_amount,
        raw_daily_depreciations.net_book_value_currency,
        fixed_assets.fixed_asset_type,
        fixed_assets.disposed_at,
        fixed_assets.value_at_activation_amount,
        fixed_assets.value_at_activation_currency,
        daily_item_initial_costs.initial_cost_amount,
        daily_item_initial_costs.initial_cost_currency
    from raw_daily_depreciations
        left join fixed_assets
            on raw_daily_depreciations.fixed_asset_id = fixed_assets.id
        left join daily_item_initial_costs
            on
                raw_daily_depreciations.date_day = daily_item_initial_costs.date_day
                and raw_daily_depreciations.item_id = daily_item_initial_costs.item_id
    where
        fixed_assets.disposed_at is null
        or fixed_assets.disposed_at > raw_daily_depreciations.date_day

),

items as (

    select
        id,
        is_item_currently_with_user,
        assigned_user_id,
        last_delivered_to_country_code,
        last_delivered_to_country_state,
        last_delivered_on,
        product_brand_top_20,
        parent_product_category
    from {{ ref('int_deel_it_items') }}

),

users as (

    select
        user_id,
        country_code,
        state
    from {{ ref('int_deel_it_users') }}

),

hofy_subsidiaries as (

    select
        id,
        hofy_subsidiary_name,
        located_in
    from {{ ref('stg_deel_it_public__hofy_subsidiaries') }}

),

fx_rates as (

    select
        apply_on,
        from_currency,
        to_currency,
        rate as fx_rate
    from {{ ref('int_deel_it_fx_spine') }}

),

enriched_fixed_assets as (

    select
        {{ dbt_utils.generate_surrogate_key(
            ['daily_fixed_assets.id', 'daily_fixed_assets.date_day']
        ) }} as unique_key,
        daily_fixed_assets.date_day,
        daily_fixed_assets.is_last_day_of_month,
        daily_fixed_assets.id,
        daily_fixed_assets.item_id,
        daily_fixed_assets.fixed_asset_id,
        daily_fixed_assets.hofy_subsidiary_id,
        daily_fixed_assets.created_at,
        daily_fixed_assets.calculated_at,
        daily_fixed_assets.fixed_asset_type,
        daily_fixed_assets.disposed_at,
        daily_fixed_assets.initial_cost_amount,
        daily_fixed_assets.initial_cost_currency,
        round(
            daily_fixed_assets.initial_cost_amount
            * fx_rates_to_gbp.fx_rate,
            2
        ) as initial_cost_amount_gbp,
        daily_fixed_assets.value_at_activation_amount,
        daily_fixed_assets.value_at_activation_currency,
        round(
            daily_fixed_assets.value_at_activation_amount
            * fx_rates_to_gbp.fx_rate,
            2
        ) as value_at_activation_amount_gbp,
        daily_fixed_assets.net_book_value_amount,
        daily_fixed_assets.net_book_value_currency,
        round(
            daily_fixed_assets.net_book_value_amount
            * fx_rates_to_gbp.fx_rate,
            2
        ) as net_book_value_amount_gbp,
        items.is_item_currently_with_user,
        case
            when items.is_item_currently_with_user = true
                then coalesce(users.state, items.last_delivered_to_country_state)
        end as item_current_location_state_name,
        case
            when items.is_item_currently_with_user = true
                then coalesce(users.country_code, items.last_delivered_to_country_code)
        end as item_current_location_country_code,
        items.last_delivered_on,
        items.product_brand_top_20,
        items.parent_product_category,
        hofy_subsidiaries.hofy_subsidiary_name
    from daily_fixed_assets
        left join items
            on daily_fixed_assets.item_id = items.id
        left join users
            on items.assigned_user_id = users.user_id
        left join hofy_subsidiaries
            on daily_fixed_assets.hofy_subsidiary_id = hofy_subsidiaries.id
        left join fx_rates as fx_rates_to_gbp
            on
                daily_fixed_assets.date_day = fx_rates_to_gbp.apply_on
                and daily_fixed_assets.initial_cost_currency = fx_rates_to_gbp.from_currency
                and fx_rates_to_gbp.to_currency = 'GBP'

),

final as (

    select
        -- ids
        unique_key,
        fixed_asset_id,
        hofy_subsidiary_id,
        id,
        item_id,

        -- strings
        fixed_asset_type,
        hofy_subsidiary_name,
        initial_cost_currency,
        item_current_location_country_code,
        item_current_location_state_name,
        net_book_value_currency,
        parent_product_category,
        product_brand_top_20,
        value_at_activation_currency,

        -- numerics
        initial_cost_amount,
        initial_cost_amount_gbp,
        net_book_value_amount,
        net_book_value_amount_gbp,
        value_at_activation_amount,
        value_at_activation_amount_gbp,

        -- booleans
        is_item_currently_with_user,
        is_last_day_of_month,

        -- dates
        date_day,
        disposed_at,
        last_delivered_on,

        -- timestamps
        calculated_at,
        created_at

    from enriched_fixed_assets

)

select * from final

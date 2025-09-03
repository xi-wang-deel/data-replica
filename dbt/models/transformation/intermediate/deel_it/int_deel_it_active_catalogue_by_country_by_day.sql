-- int_deel_it_active_catalogue_by_country_by_day

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with calendar as (

    select date_day
    from {{ ref('int_deel_it_calender') }}
    where date_day < current_date()

),

core_non_core_countries as (

    select
        country_code,
        country_region,
        is_hofy_core_country
    from {{ ref('stg_seeds__core_countries_deel_it') }}

),

variant_events as (

    select
        created_at,
        variant_id,
        is_active,
        availability,
        sku
    from {{ ref('int_deel_it_variants_log_events') }}
    where
        internal_in_organization_id is null
        and availability is not null

),

daily_variant_event_cross as (

    select
        calendar.date_day,
        variant_events.variant_id,
        variant_events.sku,
        variant_events.availability,
        variant_events.is_active,
        row_number() over (
            partition by
                variant_events.variant_id,
                calendar.date_day
            order by variant_events.created_at desc
        ) as idx_event_seq
    from calendar
        cross join variant_events
    where cast(variant_events.created_at as date) <= calendar.date_day

),

daily_variant_events_cross_by_country as (

    select
        daily_variant_event_cross.date_day,
        daily_variant_event_cross.variant_id,
        daily_variant_event_cross.is_active,
        daily_variant_event_cross.sku,
        f.value as country
    from daily_variant_event_cross
        cross join lateral flatten(input => daily_variant_event_cross.availability) as f
    where daily_variant_event_cross.idx_event_seq = 1

),

daily_variant_events_cross_by_country_with_core as (

    select
        daily_variant_events_cross_by_country.date_day,
        daily_variant_events_cross_by_country.variant_id,
        daily_variant_events_cross_by_country.is_active,
        daily_variant_events_cross_by_country.sku,
        daily_variant_events_cross_by_country.country,
        core_non_core_countries.country_region,
        core_non_core_countries.is_hofy_core_country as is_core_country
    from daily_variant_events_cross_by_country
        left join core_non_core_countries
            on daily_variant_events_cross_by_country.country = core_non_core_countries.country_code

),

variant_to_product as (

    select
        id as variant_id,
        sku,
        product_id,
        product_name,
        product_brand,
        product_category,
        product_tier
    from {{ ref('int_deel_it_variants') }}

),

final as (

    select
        -- ids
        {{ dbt_utils.generate_surrogate_key(
            ['daily_variant_events_cross_by_country_with_core.variant_id', 'daily_variant_events_cross_by_country_with_core.country', 'daily_variant_events_cross_by_country_with_core.date_day']
        ) }} as unique_key,
        daily_variant_events_cross_by_country_with_core.variant_id,
        variant_to_product.product_id,

        -- strings
        daily_variant_events_cross_by_country_with_core.sku,
        variant_to_product.product_name,
        variant_to_product.product_brand,
        variant_to_product.product_category,
        variant_to_product.product_tier,
        daily_variant_events_cross_by_country_with_core.country,
        daily_variant_events_cross_by_country_with_core.country_region,

        -- booleans
        daily_variant_events_cross_by_country_with_core.is_active,
        daily_variant_events_cross_by_country_with_core.is_core_country,

        -- dates
        daily_variant_events_cross_by_country_with_core.date_day

    from daily_variant_events_cross_by_country_with_core
        left join variant_to_product
            on
                daily_variant_events_cross_by_country_with_core.variant_id = variant_to_product.variant_id
                and daily_variant_events_cross_by_country_with_core.sku = variant_to_product.sku -- 2nd layer check, each SKU is unique to a variant

)

select * from final

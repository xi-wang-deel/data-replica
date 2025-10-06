-- int_deel_it_organization_asset_counts_by_month

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with calendar as (

    select distinct date_month
    from {{ ref('int_deel_it_calender') }}

),

organizations as (

    select id
    from {{ ref('stg_deel_it_public__organizations') }}

),

daily_items as (

    select
        date_trunc(month, date_day) as date_month,
        item_id,
        assigned_user_id,
        organization_id,
        parent_product_category
    from {{ ref('int_deel_it_item_inventory_daily') }}
    where
        item_status = 'active'
        and is_last_day_of_month

),

asset_counts as (

    select
        date_month,
        organization_id,
        count(distinct item_id) as number_of_assets,
        count(
            distinct
            case
                when parent_product_category = 'devices'
                    then item_id
            end
        ) as number_of_devices
    from daily_items
    group by
        date_month,
        organization_id

),

variant_events as (

    select
        created_at,
        variant_id,
        product_id,
        internal_in_organization_id
    from {{ ref('int_deel_it_variants_log_events') }}

),

variant_to_product_category as (

    select
        id as variant_id,
        parent_product_category
    from {{ ref('int_deel_it_variants') }}

),

org_uploaded_devices as (

    select
        calendar.date_month,
        variant_events.internal_in_organization_id as organization_id,
        count(distinct variant_events.variant_id) as number_of_assets_uploaded,
        count(
            distinct
            case
                when variant_to_product_category.parent_product_category = 'devices' then variant_events.variant_id
            end
        ) as number_of_devices_uploaded
    from calendar
        left join variant_events
            on date_trunc('month', variant_events.created_at) <= calendar.date_month
        left join variant_to_product_category
            on variant_events.variant_id = variant_to_product_category.variant_id
    where
        variant_events.internal_in_organization_id is not null
    group by calendar.date_month, variant_events.internal_in_organization_id

),

organization_counts as (

    select
        calendar.date_month,
        organizations.id as organization_id,
        coalesce(
            asset_counts.number_of_assets,
            0
        ) as number_of_assets,
        coalesce(
            asset_counts.number_of_devices,
            0
        ) as number_of_devices,
        coalesce(
            org_uploaded_devices.number_of_assets_uploaded,
            0
        ) as number_of_assets_uploaded,
        coalesce(
            org_uploaded_devices.number_of_devices_uploaded,
            0
        ) as number_of_devices_uploaded
    from calendar
        cross join organizations
        left join asset_counts
            on
                organizations.id = asset_counts.organization_id
                and calendar.date_month = asset_counts.date_month
        left join org_uploaded_devices
            on
                organizations.id = org_uploaded_devices.organization_id
                and calendar.date_month = org_uploaded_devices.date_month

),

organization_deltas as (

    select
        organization_counts.date_month,
        organization_counts.organization_id,
        (
            organization_counts.number_of_devices
            - coalesce(
                lag(organization_counts.number_of_devices) over (
                    partition by organization_counts.organization_id
                    order by organization_counts.date_month asc
                ),
                0
            )
        ) as number_of_devices_added
    from organization_counts

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['organization_counts.date_month', 'organization_counts.organization_id']) }} as unique_key,
        organization_counts.date_month,
        organization_counts.organization_id,
        organization_counts.number_of_assets,
        organization_counts.number_of_devices,
        organization_counts.number_of_assets_uploaded,
        organization_counts.number_of_devices_uploaded,
        organization_deltas.number_of_devices_added
    from organization_counts
        left join organization_deltas
            on
                organization_counts.date_month = organization_deltas.date_month
                and organization_counts.organization_id = organization_deltas.organization_id

)

select *
from final

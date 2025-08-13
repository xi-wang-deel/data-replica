-- int_deel_it_organization_asset_counts

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with organizations as (

    select id as organization_id
    from {{ ref('stg_deel_it_public__organizations') }}

),

user_to_organization as (

    select
        id as user_id,
        organization_id
    from {{ ref('stg_deel_it_public__users') }}

),

asset_counts as (

    select
        user_to_organization.organization_id,
        count(distinct items.id) as number_of_assets,
        count(
            case
                when items.parent_product_category = 'devices'
                    then items.id
            end
        ) as number_of_devices
    from {{ ref('int_deel_it_items') }} as items
        left join user_to_organization
            on items.assigned_user_id = user_to_organization.user_id
    where items.status = 'active'
    group by user_to_organization.organization_id

),

org_uploaded_devices as (

    select
        internal_in_organization_id as organization_id,
        count(distinct id) as number_of_assets_uploaded,
        count(
            distinct
            case
                when parent_product_category = 'devices' then id
            end
        ) as number_of_devices_uploaded
    from {{ ref('int_deel_it_variants') }}
    where internal_in_organization_id is not null
    group by internal_in_organization_id

),

final as (

    select
        organizations.organization_id,
        coalesce(asset_counts.number_of_assets, 0) as number_of_assets,
        coalesce(asset_counts.number_of_devices, 0) as number_of_devices,
        coalesce(org_uploaded_devices.number_of_assets_uploaded, 0) as number_of_assets_uploaded,
        coalesce(org_uploaded_devices.number_of_devices_uploaded, 0) as number_of_devices_uploaded
    from organizations
        left join asset_counts
            on organizations.organization_id = asset_counts.organization_id
        left join org_uploaded_devices
            on organizations.organization_id = org_uploaded_devices.organization_id

)

select *
from final

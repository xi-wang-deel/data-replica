-- int_deel_it_repairs

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_repairs as (

    select
        repair_id,
        public_id,
        user_id,
        warehouse_id,
        item_id,
        replacement_item_id,
        contract_id,
        assigned_user_id,
        repair_status,
        status_updated_date,
        cancelled_at,
        created_at,
        updated_at,
        created_by,
        updated_by
    from {{ ref('stg_deel_it_public__repairs') }}

),

repair_status_updates as (

    select
        repair_id,
        created_at as status_updated_at,
        row_number() over (
            partition by repair_id
            order by created_at desc
        ) as status_update_rank /* Rank status updates to get latest per repair */
    from {{ ref('stg_deel_it_public__repair_status_updates') }}

),

latest_status_updates as (

    select
        repair_id,
        status_updated_at
    from repair_status_updates
    where status_update_rank = 1

),

-- TODO: Add fulfilment_bills for additional billing context when needed

users as (

    select
        id,
        organization_id
    from {{ ref('stg_deel_it_public__users') }}

),

items as (

    select
        id,
        public_id as item_public_id,
        variant_id,
        serial_number,
        status as item_status
    from {{ ref('stg_deel_it_public__items') }}

),

warehouses as (

    select
        id,
        name as warehouse_name
    from {{ ref('stg_deel_it_public__warehouses') }}

),

contracts as (

    select
        id,
        organization_id as contract_organization_id,
        contract_type
    from {{ ref('stg_deel_it_public__contracts') }}

),

final as (

    select
        -- IDs
        raw_repairs.repair_id,
        raw_repairs.public_id,
        raw_repairs.user_id,
        users.organization_id,
        raw_repairs.warehouse_id,
        warehouses.warehouse_name,
        raw_repairs.item_id,
        items.item_public_id,
        items.variant_id,
        items.serial_number,
        items.item_status,
        raw_repairs.replacement_item_id,
        raw_repairs.contract_id,
        contracts.contract_organization_id,
        contracts.contract_type,
        raw_repairs.assigned_user_id,

        -- Strings
        raw_repairs.repair_status,

        -- Booleans
        raw_repairs.cancelled_at is not null as is_cancelled,
        raw_repairs.replacement_item_id is not null as has_replacement_item, /* Indicates if repair has replacement item */

        -- Dates
        raw_repairs.status_updated_date,
        cast(raw_repairs.created_at as date) as created_date,

        -- Timestamps
        raw_repairs.cancelled_at,
        raw_repairs.created_at,
        raw_repairs.updated_at,
        latest_status_updates.status_updated_at,
        raw_repairs.created_by,
        raw_repairs.updated_by,

        -- Repair metrics (duration from creation to status update, or current time if still open)
        datediff('day', raw_repairs.created_at, coalesce(latest_status_updates.status_updated_at, current_timestamp)) as repair_duration_days,
        datediff('hour', raw_repairs.created_at, coalesce(latest_status_updates.status_updated_at, current_timestamp)) as repair_duration_hours



    from raw_repairs
        left join users
            on raw_repairs.user_id = users.id
        left join items
            on raw_repairs.item_id = items.id
        left join warehouses
            on raw_repairs.warehouse_id = warehouses.id
        left join contracts
            on raw_repairs.contract_id = contracts.id
        left join latest_status_updates
            on raw_repairs.repair_id = latest_status_updates.repair_id


)

select *
from final

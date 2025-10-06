-- fact_deel_it_storage_assignments.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily']
) }}

with raw_storage_assignments as (
    /* Base storage assignments data with sequence indexing */
    select
        storage_assignment_id,
        status,
        item_id,
        management_contract_id,
        organization_id,
        warehouse_id,
        collection_assignment_id,
        delivery_assignment_id,
        collection_pending_at,
        collection_cancelled_at,
        collection_with_courier_on,
        at_warehouse_on,
        delivery_pending_at,
        delivery_with_courier_on,
        delivered_on,
        idx_item_storage_assignment as storage_assignment_sequence
    from {{ ref('int_deel_it_storage_assignments') }}

),

management_contracts as (
    /* Management contract details for billing and subsidiary info */
    select
        id,
        created_date,
        contract_id,
        billing_entity_id,
        hofy_subsidiary_id
    from {{ ref('stg_deel_it_public__management_contracts') }}

),

store_and_reuse_contract_details as (
    /* Store and reuse contract pricing details */
    select
        management_contract_id,
        country,
        activation_fee_amount,
        activation_fee_currency,
        storage_monthly_fee_amount,
        storage_monthly_fee_currency
    from {{ ref('stg_deel_it_public__store_and_reuse_contract_details') }}
    where is_main

),

contracts as (
    /* Contract type information */
    select
        id,
        contract_type
    from {{ ref('int_deel_it_contracts') }}

),

assignments as (
    /* Assignment details for address lookups */
    select
        id,
        delivery_address_id
    from {{ ref('int_deel_it_assignments') }}

),

organizations as (
    /* Organization names */
    select
        id,
        name as organization_name
    from {{ ref('stg_deel_it_public__organizations') }}

),

warehouses as (
    /* Warehouse information */
    select
        id,
        hofy_warehouse_id,
        name as warehouse_name
    from {{ ref('stg_deel_it_public__warehouses') }}

),

billing_entities as (
    /* Billing entity names */
    select
        id,
        billing_entity_name
    from {{ ref('stg_deel_it_public__billing_entities') }}

),

hofy_subsidiaries as (
    /* Hofy subsidiary information */
    select
        id,
        hofy_subsidiary_name
    from {{ ref('stg_deel_it_public__hofy_subsidiaries') }}

),

addresses as (
    /* Address country information */
    select
        id,
        country
    from {{ ref('stg_deel_it_public__addresses') }}

),

items as (
    /* Item details including product and ownership info */
    select
        id,
        variant_id,
        product_name,
        product_brand,
        ownership
    from {{ ref('int_deel_it_items') }}

),

fx_rates as (
    /* FX rates for currency conversion to GBP */
    select
        apply_on,
        from_currency,
        rate as fx_rate
    from {{ ref('int_deel_it_fx_spine') }}
    where to_currency = 'GBP'

),

storage_assignments as (
    /* Enriched storage assignments with all related data */
    select
        raw_storage_assignments.storage_assignment_id as id,
        raw_storage_assignments.status,
        raw_storage_assignments.item_id,
        items.product_name,
        items.product_brand,
        items.ownership,
        contracts.contract_type,
        raw_storage_assignments.management_contract_id,
        store_and_reuse_contract_details.country as management_contract_country,
        store_and_reuse_contract_details.activation_fee_amount,
        store_and_reuse_contract_details.activation_fee_currency,
        store_and_reuse_contract_details.activation_fee_amount * fx_rates_activation.fx_rate as activation_fee_gbp,
        store_and_reuse_contract_details.storage_monthly_fee_amount,
        store_and_reuse_contract_details.storage_monthly_fee_currency,
        store_and_reuse_contract_details.storage_monthly_fee_amount * fx_rates_storage.fx_rate as storage_monthly_fee_gbp,
        billing_entities.billing_entity_name,
        hofy_subsidiaries.hofy_subsidiary_name,
        raw_storage_assignments.organization_id,
        organizations.organization_name,
        warehouses.warehouse_name,
        collection_addresses.country as collection_country,
        delivery_addresses.country as delivery_country,
        raw_storage_assignments.collection_pending_at,
        raw_storage_assignments.collection_cancelled_at,
        raw_storage_assignments.collection_with_courier_on,
        raw_storage_assignments.at_warehouse_on,
        raw_storage_assignments.delivery_pending_at,
        raw_storage_assignments.delivery_with_courier_on,
        raw_storage_assignments.delivered_on,
        raw_storage_assignments.storage_assignment_sequence
    from raw_storage_assignments
        left join management_contracts
            on raw_storage_assignments.management_contract_id = management_contracts.id
        left join items
            on raw_storage_assignments.item_id = items.id
        left join billing_entities
            on management_contracts.billing_entity_id = billing_entities.id
        left join hofy_subsidiaries
            on management_contracts.hofy_subsidiary_id = hofy_subsidiaries.id
        left join organizations
            on raw_storage_assignments.organization_id = organizations.id
        left join warehouses
            on raw_storage_assignments.warehouse_id = warehouses.id
        left join assignments as collections
            on raw_storage_assignments.collection_assignment_id = collections.id
        left join addresses as collection_addresses
            on collections.delivery_address_id = collection_addresses.id
        left join assignments as delivery_assignments
            on raw_storage_assignments.delivery_assignment_id = delivery_assignments.id
        left join addresses as delivery_addresses
            on delivery_assignments.delivery_address_id = delivery_addresses.id
        left join contracts
            on management_contracts.contract_id = contracts.id
        left join store_and_reuse_contract_details
            on
                raw_storage_assignments.management_contract_id
                = store_and_reuse_contract_details.management_contract_id
        left join fx_rates as fx_rates_activation
            on
                store_and_reuse_contract_details.activation_fee_currency = fx_rates_activation.from_currency
                and management_contracts.created_date = fx_rates_activation.apply_on
        left join fx_rates as fx_rates_storage
            on
                store_and_reuse_contract_details.storage_monthly_fee_currency = fx_rates_storage.from_currency
                and management_contracts.created_date = fx_rates_storage.apply_on
    where
        raw_storage_assignments.status != 'collection_cancelled'
        and warehouses.hofy_warehouse_id is not null

),

final as (
    /* Final output with proper column organization */
    select
        -- IDs
        id,
        item_id,
        management_contract_id,
        organization_id,

        -- Strings
        status,
        product_name,
        product_brand,
        ownership,
        contract_type,
        organization_name,
        warehouse_name,
        billing_entity_name,
        hofy_subsidiary_name,
        management_contract_country,
        collection_country,
        delivery_country,
        activation_fee_currency,
        storage_monthly_fee_currency,

        -- Numerics
        activation_fee_amount,
        activation_fee_gbp,
        storage_monthly_fee_amount,
        storage_monthly_fee_gbp,
        storage_assignment_sequence,

        -- Dates
        collection_pending_at,
        collection_cancelled_at,
        collection_with_courier_on,
        at_warehouse_on,
        delivery_pending_at,
        delivery_with_courier_on,
        delivered_on

    from storage_assignments
)

select * from final

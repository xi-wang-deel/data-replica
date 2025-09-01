-- fact_deel_it_contracts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}
with raw_contracts as (

    select *
    from {{ ref('int_deel_it_contracts') }}

),

rentals as (

    select
        id as rental_contract_id,
        *
    from {{ ref('int_deel_it_rental_contracts') }}
    where is_main = true

),

purchases as (

    select
        id as purchase_contract_id,
        contract_id,
        price_amount,
        price_currency,
        purchase_price_gbp as price_gbp,
        hofy_subsidiary_id,
        was_ever_assigned,
        was_ever_delivered,
        variant_id,
        storefront_fee,
        country_multiplier,
        base_price_amount,
        pending_on,
        purchased_on
    from {{ ref('int_deel_it_purchase_contracts') }}

),

contract_statuses as (

    select
        contract_id,
        contract_status
    from {{ ref('int_deel_it_contract_statuses') }}

),

-- create unified mapping purchase and rental addons to allow for simpler, more performant join to contract_id below instead of joining on an OR condition 
addon_contract_mapping as (

    select
        contract_id,
        rental_contract_id,
        null as purchase_contract_id
    from rentals

    union all

    select
        contract_id,
        null as rental_contract_id,
        purchase_contract_id
    from purchases

),

-- get latest addons in a single CTE 
-- this will be the source of truth CTE for all latest addons 
latest_addons as (

    select
        mapping.contract_id,
        addons.id,
        addons.rental_contract_id,
        addons.purchase_contract_id,
        addons.addon_type,
        addons.addon_name,
        addons.is_premium,
        addons.duration,
        addons.billing_end_date,
        addons.total_contract_initial_value_amount,
        addons.total_contract_initial_value_gbp,
        addons.total_contract_current_value_amount,
        addons.total_contract_current_value_gbp
    from {{ ref('int_deel_it_contract_addons') }} as addons
        inner join addon_contract_mapping as mapping -- map it in and 'prefilter' the addons. 
            on
                addons.rental_contract_id = mapping.rental_contract_id
                or addons.purchase_contract_id = mapping.purchase_contract_id
    where addons.is_latest_addon_type_entry = true  -- get only latest addons 
),

contract_addons as (

    select
        contract_id,
        sum(
            case
                when addon_type = 'service' then total_contract_initial_value_amount
            end
        ) as service_contract_initial_value_amount,
        sum(
            case
                when addon_type = 'warranty' then total_contract_initial_value_amount
            end
        ) as warranty_contract_initial_value_amount,
        sum(
            case
                when addon_type = 'service' then total_contract_initial_value_gbp
            end
        ) as service_contract_initial_value_gbp,
        sum(
            case
                when addon_type = 'warranty' then total_contract_initial_value_gbp
            end
        ) as warranty_contract_initial_value_gbp,
        sum(
            case
                when addon_type = 'service' then total_contract_current_value_amount
            end
        ) as service_contract_current_value_amount,
        sum(
            case
                when addon_type = 'warranty' then total_contract_current_value_amount
            end
        ) as warranty_contract_current_value_amount,
        sum(
            case
                when addon_type = 'service' then total_contract_current_value_gbp
            end
        ) as service_contract_current_value_gbp,
        sum(
            case
                when addon_type = 'warranty' then total_contract_current_value_gbp
            end
        ) as warranty_contract_current_value_gbp,
        sum(
            case
                when addon_type = 'service' then duration
            end
        ) as service_contract_duration,
        sum(
            case
                when addon_type = 'warranty' then duration
            end
        ) as warranty_contract_duration
    from latest_addons -- takes from above and runs on the aggregations on less rows than before 
    group by contract_id
),

items as (

    select
        id as item_id,
        variant_id,
        supplier_name,
        supplier_name_top_20
    from {{ ref('fact_deel_it_items') }}

),

organizations as (

    select
        id,
        name as organization_name
    from {{ ref('stg_deel_it_public__organizations') }}

),

salesforce_accounts as (

    select
        organization_id,
        account_owner_name as hofy_account_owner,
        onboarding_specialist_owner,
        customer_success_owner,
        account_executive_owner,
        idx_org_linked_reverse_seq,
        onboarding_status
    from {{ ref('int_deel_it_accounts') }}
    where is_customer and not is_deleted

),

billing_entities as (

    select
        id,
        billing_entity_name,
        billing_entity_region,
        billing_entity_country_name,
        billing_entity_default_country_name,
        billing_entity_default_country_region
    from {{ ref('int_deel_it_billing_entities') }}

),

hofy_subsidiaries as (

    select
        id,
        hofy_subsidiary_name,
        located_in
    from {{ ref('stg_deel_it_public__hofy_subsidiaries') }}

),

contract_to_country as (

    select
        contract_id,
        contract_location_country_code as country_code,
        contract_location_country_name as country_name,
        contract_location_region as region,
        contract_location_is_core as is_core
    from {{ ref('int_deel_it_contract_to_user_location') }}

),

contract_to_user as (

    select
        contract_id,
        user_id
    from {{ ref('int_deel_it_contracts_to_users') }}

),

users as (

    select
        users.user_id,
        users.user_name,
        contract_to_user.contract_id
    from {{ ref('int_deel_it_users') }} as users
        inner join contract_to_user
            on users.user_id = contract_to_user.user_id

),

contract_status_flags as (

    select
        raw_contracts.id as contract_id,
        max(
            coalesce(
                rentals.was_ever_assigned,
                purchases.was_ever_assigned
            )
        ) as was_ever_assigned,
        max(
            coalesce(
                rentals.was_ever_delivered,
                purchases.was_ever_delivered
            )
        ) as was_ever_delivered
    from raw_contracts
        left join rentals
            on raw_contracts.id = rentals.contract_id
        left join purchases
            on raw_contracts.id = purchases.contract_id
    group by
        raw_contracts.id

),

contract_to_shipment as (

    select
        contract_id,
        first_shipment_id
    from {{ ref('int_deel_it_contract_to_shipment') }}

),

shipments as (

    select
        contract_to_shipment.contract_id,
        shipments.id,
        shipments.shipment_type,
        shipments.warehouse_name as shipment_warehouse_name,
        shipments.warehouse_country_name as shipment_warehouse_country_name,
        shipments.warehouse_country_region as shipment_warehouse_country_region,
        shipments.is_warehouse_in_core_country as is_shipment_warehouse_in_core_country,
        shipments.is_hofy_warehouse as is_shipment_from_hofy_warehouse,
        shipments.is_main_hofy_warehouse as is_shipment_from_main_hofy_warehouse,
        shipments.shipment_warehouse_type
    from {{ ref('int_deel_it_shipments') }} as shipments
        inner join contract_to_shipment
            on shipments.id = contract_to_shipment.first_shipment_id
    where shipments.shipment_type in ('delivery', 'dropshipping')

),

terms as (

    select
        id,
        name
    from {{ ref('stg_deel_it_public__term_and_conditions') }}

),

first_invoice_entry_per_contract as (
    select
        id as first_invoice_entry_id,
        invoice_reference as first_invoice_reference,
        invoice_date as first_invoice_date,
        contract_id,
        revenue_date
    from {{ ref('int_deel_it_invoice_entries') }}
    where invoice_entry_type in ('rental', 'purchase')
    qualify row_number() over (partition by contract_id order by revenue_date asc, id asc) = 1 -- takes the first invoice_entry_id for each contract, dedupe based on revenue_date
),


latest_assignments as (

    select
        contract_id,
        public_id as latest_assignment_public_id,
        id as latest_assignment_id,
        item_id,
        serial_number,
        item_ownership,
        user_id,
        status,
        is_loaner,
        is_replacement
    from {{ ref('int_deel_it_assignments') }}
    where
        contract_assignment_sequence_reversed = 1
        and contract_id is not null

),

contracts as (

    select
        raw_contracts.id,
        raw_contracts.public_id,
        raw_contracts.organization_id,
        organizations.organization_name,
        salesforce_accounts.hofy_account_owner,
        salesforce_accounts.onboarding_specialist_owner,
        salesforce_accounts.customer_success_owner,
        salesforce_accounts.account_executive_owner,
        latest_assignments.latest_assignment_public_id,
        billing_entities.id as billing_entity_id,
        billing_entities.billing_entity_name,
        billing_entities.billing_entity_region,
        billing_entities.billing_entity_country_name,
        billing_entities.billing_entity_default_country_name,
        billing_entities.billing_entity_default_country_region,
        hofy_subsidiaries.id as hofy_subsidiary_id,
        hofy_subsidiaries.hofy_subsidiary_name,
        users.user_id,
        users.user_name,
        contract_to_country.country_code as user_country_code,
        contract_to_country.country_name as user_country_name,
        contract_to_country.region as user_region,
        contract_to_country.is_core as is_user_country_in_core,
        raw_contracts.created_at,
        raw_contracts.created_date,
        coalesce(rentals.pending_on, purchases.pending_on) as pending_on,
        coalesce(raw_contracts.rental_contract_active_on, purchases.purchased_on) as active_on,
        raw_contracts.contract_type,
        raw_contracts.main_item_id,
        raw_contracts.sku,
        raw_contracts.manufacturer_part_code,
        raw_contracts.product_name,
        raw_contracts.product_brand,
        raw_contracts.product_category,
        raw_contracts.parent_product_category,
        raw_contracts.parent_product_category_group,
        raw_contracts.product_operating_system,
        raw_contracts.variant_style,
        raw_contracts.product_tier,
        raw_contracts.is_refurbished,
        raw_contracts.variant_price_rrp_amount,
        raw_contracts.variant_price_rrp_currency,
        raw_contracts.variant_price_rrp_gbp,
        raw_contracts.variant_price_rrp_usd,
        raw_contracts.variant_price_rrp_eur,
        items.supplier_name,
        items.supplier_name_top_20,
        shipments.shipment_type,
        shipments.shipment_warehouse_name,
        shipments.shipment_warehouse_country_name,
        shipments.shipment_warehouse_country_region,
        shipments.is_shipment_warehouse_in_core_country,
        shipments.is_shipment_from_hofy_warehouse,
        shipments.is_shipment_from_main_hofy_warehouse,
        shipments.shipment_warehouse_type,
        raw_contracts.term_and_condition_id,
        terms.name as term_and_condition_name,
        coalesce(rentals.payment_schema, 'upfront') as payment_schema,
        raw_contracts.bundle_type,
        raw_contracts.customer_acquisition_channel_l1,
        coalesce(
            rentals.total_contract_initial_value_amount,
            purchases.price_amount
        ) as total_equipment_initial_tcv_amount,
        coalesce(
            rentals.total_contract_current_value_amount,
            purchases.price_amount
        ) as total_equipment_current_tcv_amount,
        coalesce(
            rentals.total_contract_initial_value_currency,
            purchases.price_currency
        ) as total_equipment_initial_tcv_currency,
        coalesce(
            rentals.total_contract_current_value_currency,
            purchases.price_currency
        ) as total_equipment_current_tcv_currency,
        contract_addons.service_contract_initial_value_amount as service_contract_addons_initial_tcv_amount,
        contract_addons.warranty_contract_initial_value_amount as warranty_contract_addons_initial_tcv_amount,
        contract_addons.service_contract_current_value_amount as service_contract_addons_current_tcv_amount,
        contract_addons.warranty_contract_current_value_amount as warranty_contract_addons_current_tcv_amount,
        rentals.total_contract_initial_value_currency as contract_addons_tcv_currency,
        (
            coalesce(contract_addons.service_contract_initial_value_amount, 0)
            + coalesce(contract_addons.warranty_contract_initial_value_amount, 0)
            + coalesce(
                rentals.total_contract_initial_value_amount,
                purchases.price_amount
            )
        ) as total_contract_initial_tcv_amount,
        (
            coalesce(contract_addons.service_contract_initial_value_gbp, 0)
            + coalesce(contract_addons.warranty_contract_initial_value_gbp, 0)
            + coalesce(
                rentals.total_contract_initial_value_gbp,
                purchases.price_gbp
            )
        ) as total_contract_initial_tcv_gbp,
        (
            coalesce(contract_addons.service_contract_current_value_amount, 0)
            + coalesce(contract_addons.warranty_contract_current_value_amount, 0)
            + coalesce(
                rentals.total_contract_current_value_amount,
                purchases.price_amount
            )
        ) as total_contract_current_tcv_amount,
        (
            coalesce(contract_addons.service_contract_current_value_gbp, 0)
            + coalesce(contract_addons.warranty_contract_current_value_gbp, 0)
            + coalesce(
                rentals.total_contract_current_value_gbp,
                purchases.price_gbp
            )
        ) as total_contract_current_tcv_gbp,
        coalesce(
            rentals.total_contract_initial_value_currency,
            purchases.price_currency
        ) as total_contract_tcv_currency,
        raw_contracts.initial_rental_term,
        raw_contracts.initial_term,
        rentals.rental_contract_id as main_rental_contract_id,
        raw_contracts.rental_contract_started_on,
        raw_contracts.rental_contract_ended_on,
        raw_contracts.rental_contract_length,
        raw_contracts.rental_lost_months,
        raw_contracts.rental_price_amount,
        raw_contracts.rental_price_currency,
        rentals.was_ended_early,
        rentals.expected_end_of_contract_purchase_price,
        rentals.expected_early_cancellation_fee,
        rentals.billing_start_date as rental_billing_start_date,
        rentals.billing_end_date as rental_billing_end_date,
        rentals.remaining_months,
        contract_statuses.contract_status,
        coalesce(rentals.base_price_amount, purchases.base_price_amount) as base_price_amount,
        coalesce(rentals.storefront_fee, purchases.storefront_fee) as storefront_fee,
        coalesce(rentals.country_multiplier, purchases.country_multiplier) as country_multiplier,
        coalesce(rentals.price_currency, purchases.price_currency) as price_currency,
        contract_status_flags.was_ever_assigned,
        contract_status_flags.was_ever_delivered,
        first_invoice_entry_per_contract.first_invoice_date,
        first_invoice_entry_per_contract.first_invoice_reference,
        raw_contracts.budget_amount,
        raw_contracts.budget_currency,
        raw_contracts.budget_exchange_rate,
        raw_contracts.budget_used,
        raw_contracts.budget_from_currency,
        raw_contracts.rollover_price,
        raw_contracts.rollover_price_currency,
        raw_contracts.contract_end_option,
        raw_contracts.contract_extend_option,
        raw_contracts.end_of_contract_purchase_fee_amount,
        raw_contracts.end_of_contract_purchase_fee_currency,
        raw_contracts.end_of_contract_cancellation_fee_amount,
        raw_contracts.end_of_contract_cancellation_fee_currency,
        raw_contracts.executed_contract_end_option,
        latest_assignments.latest_assignment_id,
        latest_assignments.item_id as latest_assignment_item_id,
        latest_assignments.serial_number as latest_assignment_item_serial_number,
        latest_assignments.item_ownership as latest_assignment_item_ownership,
        latest_assignments.user_id as latest_assignment_user_id,
        latest_assignments.status as latest_assignment_status,
        latest_assignments.is_loaner as latest_assignment_is_loaner,
        latest_assignments.is_replacement as latest_assignment_is_replacement,
        service_addons.addon_name as service_addon_name,
        service_addons.is_premium as service_is_premium,
        contract_addons.service_contract_duration,
        service_addons.billing_end_date as service_billing_end_date,
        warranty_addons.addon_name as warranty_addon_name,
        warranty_addons.is_premium as warranty_is_premium,
        contract_addons.warranty_contract_duration,
        warranty_addons.billing_end_date as warranty_billing_end_date,
        salesforce_accounts.onboarding_status,
        (
            coalesce(
                service_addons.id,
                warranty_addons.id
            ) is not null
        ) as has_addon
    from raw_contracts
        left join organizations
            on raw_contracts.organization_id = organizations.id
        left join rentals
            on raw_contracts.id = rentals.contract_id
        left join purchases
            on raw_contracts.id = purchases.contract_id
        left join contract_addons
            on raw_contracts.id = contract_addons.contract_id
        left join users
            on raw_contracts.id = users.contract_id
        left join items
            on raw_contracts.main_item_id = items.item_id
        left join billing_entities
            on raw_contracts.billing_entity_id = billing_entities.id
        left join hofy_subsidiaries
            on hofy_subsidiaries.id = coalesce(
                rentals.hofy_subsidiary_id,
                purchases.hofy_subsidiary_id
            )
        left join contract_to_country
            on raw_contracts.id = contract_to_country.contract_id
        left join contract_status_flags
            on raw_contracts.id = contract_status_flags.contract_id
        left join shipments
            on raw_contracts.id = shipments.contract_id
        left join terms
            on raw_contracts.term_and_condition_id = terms.id
        left join first_invoice_entry_per_contract
            on raw_contracts.id = first_invoice_entry_per_contract.contract_id
        left join latest_assignments
            on raw_contracts.id = latest_assignments.contract_id
        left join contract_statuses
            on raw_contracts.id = contract_statuses.contract_id
        left join salesforce_accounts
            on
                organizations.id = salesforce_accounts.organization_id
                and salesforce_accounts.idx_org_linked_reverse_seq = 1
        -- replaces the old joins. No more OR conditions in join, one for service and one from warranty. Joins from the 'addons' SOT
        left join latest_addons as service_addons
            on
                raw_contracts.id = service_addons.contract_id
                and service_addons.addon_type = 'service'
        left join latest_addons as warranty_addons
            on
                raw_contracts.id = warranty_addons.contract_id
                and warranty_addons.addon_type = 'warranty'

),

final as (

    select

        -- ids
        billing_entity_id,
        hofy_subsidiary_id,
        id,
        latest_assignment_id,
        latest_assignment_item_id,
        latest_assignment_public_id,
        latest_assignment_user_id,
        main_item_id,
        main_rental_contract_id,
        organization_id,
        public_id,
        user_id,
        term_and_condition_id,

        -- strings
        account_executive_owner,
        billing_entity_country_name,
        billing_entity_default_country_name,
        billing_entity_default_country_region,
        billing_entity_name,
        billing_entity_region,
        budget_currency,
        budget_from_currency,
        bundle_type,
        contract_addons_tcv_currency,
        contract_end_option,
        contract_extend_option,
        contract_status,
        contract_type,
        customer_acquisition_channel_l1,
        customer_success_owner,
        end_of_contract_cancellation_fee_currency,
        end_of_contract_purchase_fee_currency,
        executed_contract_end_option,
        first_invoice_reference,
        hofy_account_owner,
        hofy_subsidiary_name,
        latest_assignment_item_ownership,
        latest_assignment_item_serial_number,
        latest_assignment_status,
        manufacturer_part_code,
        onboarding_specialist_owner,
        onboarding_status,
        organization_name,
        parent_product_category,
        parent_product_category_group,
        payment_schema,
        price_currency,
        product_brand,
        product_category,
        product_name,
        product_operating_system,
        product_tier,
        rental_price_currency,
        rollover_price_currency,
        service_addon_name,
        shipment_type,
        shipment_warehouse_country_name,
        shipment_warehouse_country_region,
        shipment_warehouse_name,
        shipment_warehouse_type,
        sku,
        supplier_name,
        supplier_name_top_20,
        term_and_condition_name,
        total_contract_tcv_currency,
        total_equipment_current_tcv_currency as total_equipment_currenct_tcv_currency,
        total_equipment_initial_tcv_currency,
        user_country_code,
        user_country_name,
        user_region,
        variant_price_rrp_currency,
        variant_style,
        warranty_addon_name,

        -- numerics
        base_price_amount,
        budget_amount,
        budget_exchange_rate,
        budget_used,
        country_multiplier,
        end_of_contract_cancellation_fee_amount,
        end_of_contract_purchase_fee_amount,
        expected_early_cancellation_fee,
        expected_end_of_contract_purchase_price,
        initial_rental_term,
        initial_term,
        remaining_months,
        rental_contract_length,
        rental_lost_months,
        rental_price_amount,
        rollover_price,
        service_contract_addons_current_tcv_amount,
        service_contract_addons_initial_tcv_amount,
        service_contract_duration,
        storefront_fee,
        total_contract_current_tcv_amount,
        total_contract_current_tcv_gbp,
        total_contract_initial_tcv_amount,
        total_contract_initial_tcv_gbp,
        total_equipment_current_tcv_amount,
        total_equipment_initial_tcv_amount,
        variant_price_rrp_amount,
        variant_price_rrp_eur,
        variant_price_rrp_gbp,
        variant_price_rrp_usd,
        warranty_contract_addons_current_tcv_amount,
        warranty_contract_addons_initial_tcv_amount,
        warranty_contract_duration,

        -- booleans
        has_addon,
        is_refurbished,
        is_shipment_from_hofy_warehouse,
        is_shipment_from_main_hofy_warehouse,
        is_shipment_warehouse_in_core_country,
        is_user_country_in_core,
        latest_assignment_is_loaner,
        latest_assignment_is_replacement,
        service_is_premium,
        warranty_is_premium,
        was_ended_early,
        was_ever_assigned,
        was_ever_delivered,

        -- dates
        active_on,
        created_at,
        created_date,
        first_invoice_date,
        pending_on,
        rental_billing_end_date,
        rental_billing_start_date,
        rental_contract_ended_on,
        rental_contract_started_on,
        service_billing_end_date,
        warranty_billing_end_date

    from contracts

)

select * from final

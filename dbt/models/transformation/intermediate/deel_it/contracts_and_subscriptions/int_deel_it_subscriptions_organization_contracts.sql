-- int_deel_it_subscriptions_organization_contracts

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with subscriptions as (
    /* Core subscription data */
    select
        subscription_id,
        organization_id,
        billing_frequency,
        billing_type,
        price_currency,
        unit_price_currency,
        billed_amount,
        price_amount,
        quantity,
        unit_price_amount,
        start_date,
        end_date,
        version,
        created_at,
        updated_at
    from {{ ref('stg_deel_it_public__subscriptions') }}
),

organizations as (
    /* Organization context */
    select
        id as organization_id,
        name as organization_name,
        status as organization_status,
        size as organization_size
    from {{ ref('stg_deel_it_public__organizations') }}
),

deel_organizations as (
    /* Deel organization mapping */
    select
        hofy_organization_id as organization_id,
        organization_id as deel_organization_id
    from {{ ref('int_deel_it_hofy_deel_org_mappings') }}
),

subscription_options as (
    /* Subscription options details */
    select
        subscription_option_id,
        subscription_id,
        billing_entity_id,
        organization_contract_id,
        do_not_renew,
        created_at as subscription_option_created_at,
        updated_at as subscription_option_updated_at
    from {{ ref('stg_deel_it_public__subscription_options') }}
),

/* Subscriptions without organization contracts - these are standalone subscriptions like it_service_desk */
/* Business Logic: 
   - Users are assigned to it_seat subscriptions (which have organization_contracts)
   - One it_seat contract can have multiple subscriptions (MDM, Service Bundle, IT Service Desk)
   - Total assigned users cannot exceed paid seats of the it_seat contract
   - Users assigned to it_seat get access to ALL subscriptions under that contract
   - DLM is an addon to organizational_contracts with separate paid seats from it_seat
*/
subscriptions_without_organization_contracts as (
    select
        subscriptions.organization_id,
        array_unique_agg(subscriptions.billing_type) as billing_types
    from subscriptions
    left join subscription_options as so
        on subscriptions.subscription_id = so.subscription_id
    where so.organization_contract_id is null
    group by 1
),


organization_contracts as (
    /* Organization contract details */
    select
        contract_id as organization_contract_id,
        organization_id as organization_contract_organization_id,
        addon_id,
        contract_status as organization_contract_status,
        contract_type as organization_contract_type,
        start_on,
        end_on,
        contract_term as organization_contract_term,
        paid_seats,
        monthly_seat_price_currency,
        monthly_seat_price_amount,
        created_at as organization_contract_created_at,
        updated_at as organization_contract_updated_at
    from {{ ref('stg_deel_it_public__organization_contracts') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['oc.organization_contract_organization_id', 's.subscription_id', 'so.subscription_option_id']) }} as unique_key,
        oc.organization_contract_organization_id as organization_id,
        d.deel_organization_id,
        s.subscription_id,
        oc.organization_contract_id,
        so.subscription_option_id,
        so.billing_entity_id,

        -- Organization context
        o.organization_name,
        o.organization_status,
        o.organization_size,

        -- Subscription details
        s.billing_frequency,
        s.billing_type,
        s.price_currency as subscription_price_currency,
        s.unit_price_currency as subscription_unit_price_currency,
        s.billed_amount as subscription_billed_amount,
        s.price_amount as subscription_price_amount,
        s.quantity as subscription_quantity,
        s.unit_price_amount as subscription_unit_price_amount,
        s.start_date as subscription_start_date,
        s.end_date as subscription_end_date,
        s.version as subscription_version,

        -- Organization contract details
        oc.addon_id,
        oc.organization_contract_status,
        oc.organization_contract_type,
        oc.start_on as organization_contract_start_on,
        oc.end_on as organization_contract_end_on,
        oc.organization_contract_term,
        oc.paid_seats,
        oc.monthly_seat_price_currency,
        oc.monthly_seat_price_amount,

        -- Subscription options
        so.do_not_renew,
        iff(oc.organization_contract_type = 'it_seat', s_wo_oc.billing_types, null) as subscription_without_organization_contract_billing_types,
        iff(oc.organization_contract_type = 'it_seat' and array_contains('it_service_desk'::variant, s_wo_oc.billing_types), true, false) as is_it_service_desk_with_contract,



        -- Timestamps
        s.created_at as subscription_created_at,
        s.updated_at as subscription_updated_at,
        so.subscription_option_created_at,
        so.subscription_option_updated_at,
        oc.organization_contract_created_at,
        oc.organization_contract_updated_at

    from organization_contracts as oc
        left join subscription_options as so
            on oc.organization_contract_id = so.organization_contract_id
        left join subscriptions as s
            on so.subscription_id = s.subscription_id
        left join organizations as o
            on oc.organization_contract_organization_id = o.organization_id
        left join deel_organizations as d
            on o.organization_id = d.organization_id
        left join subscriptions_without_organization_contracts as s_wo_oc
            on oc.organization_contract_organization_id = s_wo_oc.organization_id
)

select * from final
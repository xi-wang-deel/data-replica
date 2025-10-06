-- int_deel_it_organization_adoption

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

/* This model identifies organizations with Deel IT integration and tracks their adoption journey
   from free tier to paid tier, including order history and tier transitions */

with org_tiers as (

    /* Get organization tier information, filtering for most recent contract per day
    This is needed when there is a switch from free to paid tier.
    */
    select
        unique_key,
        organization_id,
        deel_organization_id,
        deel_it_activated_date,
        daily_date,
        organization_created_date,
        contract_id,
        contract_start_date,
        contract_end_date,
        organization_tier,
        is_deel_it_enabled
    from {{ ref('int_deel_it_organizations_tiers') }}
    where
        daily_contract_rank = 1

),

orders as (

    /* Get order information with user-organization mapping */
    select
        user_org.organization_id,
        orders.ordered_at::date as order_date,
        count(distinct orders.order_id) as total_orders
    from {{ ref('int_deel_it_orders') }} as orders
        inner join {{ ref('int_deel_it_users') }} as user_org
            on orders.user_id = user_org.user_id
    group by all

),

org_orders as (

    /* Get free tier organizations with their order information */
    select
        tiers.unique_key,
        tiers.organization_id,
        tiers.deel_organization_id,
        tiers.deel_it_activated_date,
        tiers.daily_date,
        tiers.organization_tier,
        tiers.contract_id,
        tiers.contract_start_date,
        tiers.contract_end_date,
        orders.order_date,
        tiers.is_deel_it_enabled,
        iff(orders.order_date is not null and tiers.organization_tier = 'Free', true, null) as has_order
    from org_tiers as tiers
        left join orders
            on
                tiers.organization_id = orders.organization_id
                and tiers.daily_date = orders.order_date

),

order_logic as (

    select
        *,
        coalesce(
            lag(has_order) ignore nulls over (
                partition by organization_id, organization_tier
                order by daily_date
            ),
            lead(has_order) ignore nulls over (
                partition by organization_id, organization_tier
                order by daily_date
            )
        ) as has_free_tier_order
    from org_orders

),

aggregate_last_values as (

    select
        organization_id,
        organization_tier,
        deel_organization_id,
        /* Date where the org_status was transitioned in */
        max(is_deel_it_enabled) as is_deel_it_enabled,
        min(deel_it_activated_date) as deel_it_activated_date,
        min(daily_date) as tier_transition_date,
        min(order_date) as first_order_date,
        --max to pick true records
        max(has_free_tier_order) as has_ever_ordered_free_tier
    from order_logic
    group by all

),

scd2_logic as (

    select
        *,
        coalesce(first_order_date, tier_transition_date) as adoption_date,
        -- SCD2 valid date range (subtract 1 day to avoid overlapping ranges)
        dateadd(day, -1, lead(coalesce(first_order_date, tier_transition_date)) over (
            partition by organization_id
            order by coalesce(first_order_date, tier_transition_date)
        )) as valid_to_date
    from aggregate_last_values

),

final as (

    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'organization_tier']) }} as unique_key,
        organization_id,
        deel_organization_id,
        deel_it_activated_date,
        is_deel_it_enabled,
        -- Organization tier information
        organization_tier,

        -- Dates
        tier_transition_date,
        first_order_date,
        adoption_date,
        valid_to_date,

        -- Boolean flags
        has_ever_ordered_free_tier

    from scd2_logic
)

select *
from final

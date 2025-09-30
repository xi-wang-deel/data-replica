-- int_deel_it_revenue_forecast

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}


/*
Combines previous months' deferrals, with revenue that has yet-to-be-invoiced. Revenues that has yet-to-be-invoiced within a current month are:
(1) current month purchases based on contracts
(2) current month rentals (1st month — i.e. yet to be invoiced) based on contracts
(3) forecasted invoices for Deel IT Platform Subscription, and partial amounts of MDM and IT Service Desk invoiced on Hofy based on the subscription record. This means when we get the Hofy invoices, we need to exclude mdm and it_service_desk revenues for the current month and use the subscriptions forecast.
(4) and invoices that have already been issued, and are recognised as deferred revenue in the month. We use a partial exclusion logic to prevent overlaps with (1) - (3) above.
 */

-- revenue from invoice entries (Hofy source)
-- mdm and it_service_desk and removed from here, for the current month, as they are forecasted and added via int_deel_it_subscriptions_forecast
-- we do so as Hofy does invoice some of mdm and it_service_desk over the month, and we want to prevent an overlap 
-- once the month elapses, it reverts to the actual revenue. 
with deel_it_hofy_inv as (

    select
        date_trunc('month', hofy_rev.revenue_date) as revenue_month,
        hofy_rev.revenue_date,
        hofy_rev.revenue_stream_id,
        sum(hofy_rev.revenue_in_usd) as revenue_in_usd
    from {{ ref('rev_deel_it_s3') }} as hofy_rev
    where
        -- For all months PRIOR to the current month, we include all data.
        date_trunc('month', hofy_rev.revenue_date) < date_trunc('month', current_date())
        -- For the CURRENT month, we exclude specific entry types. This prevents double-counting with the subscriptions_forecast bwlow.
        or (
            date_trunc('month', hofy_rev.revenue_date) = date_trunc('month', current_date())
            and hofy_rev.type not in ('mdm', 'it_service_desk')
        )
    group by 1, 2, 3
),

-- revenue from internal invoice line items (deel source)
-- we take all revenue from Deel, as Deel does not invoice for anything in the current month until the end of the month. 
deel_source as (

    select
        date_trunc('month', rb.revenue_date) as revenue_month,
        rb.revenue_date,
        rb.revenue_stream_id,
        sum(rb.revenue_in_usd) as revenue_in_usd
    from {{ ref('int_rev_deel_it') }} as rb
    where
        rb.revenue_date >= '2025-01-01'
        and revenue_in_usd != 0
    group by 1, 2, 3
),

-- union first the revenue together: combine deel source CTE and hofy s3 CTE
-- this is the same as what int_revenue_union does in our revenue model
-- the only reason we do this here is so I can exclude mdm and it_service_desk revenues for the current month from the Hofy source
unioned_model as (

    select
        revenue_month,
        revenue_date,
        revenue_stream_id,
        revenue_in_usd
    from deel_source

    union all

    select
        revenue_month,
        revenue_date,
        revenue_stream_id,
        revenue_in_usd
    from deel_it_hofy_inv
),

-- to prevent overlaps make sure then, regardless of source, that purchases, rentals and platform subscription are excluded from this calculation. 
-- this then forms the 'base' from which we add 'forecasted' purchases, rentals and platform subscriptions for the month 
-- once the month elapses, it reverts to the actual revenue. 
main_revenue as (
    select
        date_trunc('month', u.revenue_date) as revenue_month,
        u.revenue_date,
        rs.new_revenue_stream as revenue_stream,
        u.revenue_in_usd
    from unioned_model as u
        left join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on u.revenue_stream_id = rs.revenue_stream_id
    where
        date_trunc('month', u.revenue_date) <= date_trunc('month', current_date())
        and (
            date_trunc('month', u.revenue_date) < date_trunc('month', current_date())
            or (
                date_trunc('month', u.revenue_date) = date_trunc('month', current_date())
                and rs.new_revenue_stream not in ('Equipment Purchase', 'Equipment Rental', 'Deel IT Platform Subscription')
            )
        )
),

-- Calculate revenue specifically from purchased equipment for the current month only
equipment_purchase_revenue as (
    select
        date_trunc('month', purchased_on) as revenue_month,
        purchased_on as revenue_date,
        'Equipment Purchase' as revenue_stream,
        sum(purchase_price_usd) as revenue_in_usd
    from
        {{ ref('int_deel_it_purchase_contracts') }}
    where
        status = 'purchased'
        and date_trunc('month', purchased_on) = date_trunc('month', current_date())
    group by
        1, 2
),

-- Calculate expected revenue from equipment rentals via contracts for the current month only
equipment_rentals_revenue_current_month as (
    select
        date_trunc('month', contract_created_at) as revenue_month,
        date_trunc('day', contract_created_at) as revenue_date,
        'Equipment Rental' as revenue_stream,
        sum(equipment_monthly_price_usd) as revenue_in_usd
    from
        {{ ref('int_deel_it_rental_contracts') }}
    where
        -- Filters for records created in the current calendar month
        date_trunc('month', contract_created_at) = date_trunc('month', current_date())
    group by
        1, 2
),

-- We should still take revenues that were already invoiced, and have revenue amounts deferred 
deferred_from_union as (
    select
        date_trunc('month', u.revenue_date) as revenue_month,
        u.revenue_date,
        i.new_revenue_stream as revenue_stream,
        sum(u.revenue_in_usd) as revenue_in_usd
    from
        {{ ref('fact_revenues_base') }} as u
        left join
            {{ ref('stg_deel_revenue__revenue_streams') }} as i
            on u.revenue_stream_id = i.revenue_stream_id
    where
        i.business_unit = 'deel_it'
        and date_trunc('month', u.revenue_date) = date_trunc('month', current_date())
        and i.new_revenue_stream = 'Equipment Rental'
    group by
        1, 2, 3
),

-- deferred rental revenue + rentals starting in the current month 
equipment_rentals_union as (
    select * from deferred_from_union
    union all
    select * from equipment_rentals_revenue_current_month
),

equipment_rentals_revenue as (
    -- Aggregate the unioned rentals to avoid double-counting any overlapping rows
    select
        revenue_month,
        revenue_date,
        revenue_stream,
        sum(revenue_in_usd) as revenue_in_usd
    from equipment_rentals_union
    group by
        1, 2, 3
),

-- The subscription forecast is called here
subscriptions_forecast as (
    select
        date_trunc('month', revenue_date) as revenue_month,
        revenue_date,
        revenue_stream,
        revenue_in_usd
    from {{ ref('int_deel_it_subscriptions_forecast') }}
    where date_trunc('month', revenue_date) = date_trunc('month', current_date())

),

-- Combine all three revenue sources
revenue_unioned as (
    select
        revenue_month,
        revenue_date,
        revenue_stream,
        revenue_in_usd
    from
        main_revenue

    union all

    select
        revenue_month,
        revenue_date,
        revenue_stream,
        revenue_in_usd
    from
        equipment_purchase_revenue

    union all

    select
        revenue_month,
        revenue_date,
        revenue_stream,
        revenue_in_usd
    from
        equipment_rentals_revenue

    union all

    select
        revenue_month,
        revenue_date,
        revenue_stream,
        revenue_in_usd
    from
        subscriptions_forecast
),

aggregate_on_revenue_stream as (
    select
        revenue_month,
        revenue_date,
        revenue_stream,
        sum(revenue_in_usd) as revenue_in_usd
    from revenue_unioned
    group by 1, 2, 3
    order by 1 desc, 2 desc
),

final as (
    select
    {{ dbt_utils.generate_surrogate_key([
      'revenue_month',
      'revenue_date',
      'revenue_stream',
      'revenue_in_usd'
    ]) }} as unique_key,
        *
    from aggregate_on_revenue_stream
)

select * from final

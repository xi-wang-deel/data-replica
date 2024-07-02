-- rpt_sales_crediting_bookings

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ["hourly"]
) }}

/*=========================================================================================================
  OF BOOKINGS CREDITING MODEL OVERHAUL
  AUTHOR: JULIANO GARCIA
=========================================================================================================*/

-- Importing CTEs Section
with
rpt_sales_crediting_bookings_original as (select * from {{ ref('rpt_sales_crediting_bookings_original') }}),

rpt_sales_crediting_bookings_original_daily as (select * from {{ ref('rpt_sales_crediting_bookings_original_daily') }}),

sales_crediting_bookings_frozen as ( -- Get the snapshot of each month on the 3 business day of the following month
    select
        * exclude (partition_date),
        partition_date as snapshot_date,
        false as is_live
    from rpt_sales_crediting_bookings_original_daily
    where
        dayofweekiso(partition_date) not in (6, 7) -- Remove weekend snapshots
        and date_trunc(month, credit_at) = date_trunc(month, partition_date) - interval '1 month' -- Take only prior month to the snapshot date
    qualify dense_rank() over (partition by date_trunc(month, partition_date) order by partition_date) = 3 -- Takes 3rd business day
),

sales_crediting_bookings as ( -- Fallback for all months where we don't have a frozen month
    select *
    from sales_crediting_bookings_frozen

    union all

    select
        *,
        current_date as snapshot_date,
        true as is_live
    from rpt_sales_crediting_bookings_original
    where crediting_month not in (select distinct crediting_month from sales_crediting_bookings_frozen)
),

pre_audit as (
    select
        *,
        false as is_window_exception,
        null as requested_exception_days,
        false as is_audit_override,
        null as audit_file_row
    from sales_crediting_bookings
),

final as (
    select
        row_number() over (order by contract_created_at, prepaid_contract, product, crediting_owner_type, amount_source) as id,
        *
    from pre_audit
    where credit_at >= '2024-05-01' -- Show only May forward
)

select * from final

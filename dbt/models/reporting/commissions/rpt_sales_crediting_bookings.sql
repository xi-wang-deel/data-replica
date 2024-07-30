-- rpt_sales_crediting_bookings

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'commissions',
    tags = ['hourly']
) }}

/*=========================================================================================================
  OF BOOKINGS CREDITING MODEL OVERHAUL
  AUTHOR: JULIANO GARCIA
=========================================================================================================*/

-- Importing CTEs Section
with
rpt_sales_crediting_bookings_original as (select * from {{ ref('rpt_sales_crediting_bookings_original') }}),

rpt_sales_crediting_bookings_original_daily as (select * from {{ ref('rpt_sales_crediting_bookings_original_daily') }}),

rpt_credit_owner_meta as (select * from {{ ref('rpt_credit_owner_meta_daily') }}),

override_mapped_audit_log_bookings as (select * from {{ source('google_sheets','override_mapped_audit_log_bookings') }}),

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

audit_overrides as (
    select
        {{ dbt_utils.generate_surrogate_key(['la.organization_id', 'la.prepaid_contract', 'la.product', 'la._row']) }} as uid,
        la.crediting_month,
        la.account_id,
        la.company_name,
        la.crediting_owner_type,
        la.credited_owner_id,
        la.organization_id,
        la.prepaid_contract,
        la.opportunity_id,
        la.contract_status,
        la.billing_frequency,
        la.product,
        la.amount_source,
        null as crediting_window_start,
        null as crediting_window_end,
        la.contract_start_date,
        la.contract_end_date,
        la.signed_date,
        la.contract_created_at,
        la.first_payment_at,
        la.credit_at,
        la.year_1,
        la.year_2,
        la.year_3,
        la.year_4,
        la.year_5,
        om.segment,
        om.region,
        om.sub_region,
        om.owner_team as credited_owner_team,
        om.owner_name as credited_owner_name,
        om.owner_email as credited_owner_email,
        om.owner_manager_sfdc as credited_owner_manager,
        om.owner_current_manager_email_deelhr as credited_owner_current_manager_email_deelhr,
        om.credited_owner_job_title,
        null as credit_status,
        current_date as snapshot_date,
        true as is_live,
        false as is_window_exception,
        null as requested_exception_days,
        true as is_audit_override,
        la._row as audit_file_row
    from override_mapped_audit_log_bookings as la
        left join rpt_credit_owner_meta as om
            on
                la.credited_owner_id = om.user_id
                and om.partition_date = la.first_payment_at::date

),

unified as (
    select * from pre_audit
    union all
    select * from audit_overrides
),

final as (
    select
        row_number() over (order by contract_created_at, prepaid_contract, product, crediting_owner_type, amount_source, audit_file_row) as id,
        *
    from unified
    where credit_at >= '2024-05-01' -- Show only May forward
)

select * from final

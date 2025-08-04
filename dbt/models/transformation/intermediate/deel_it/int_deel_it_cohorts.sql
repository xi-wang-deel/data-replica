-- int_deel_it_cohorts

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with bookings as (

    select
        invoice_time as reporting_date,
        organization_id,
        invoice_entry_type not in ('saas', 'mdm') as was_initiated_by_user -- SaaS and MDM invoicing can start before an org has started placing orders, so we ignore earlier dates for these unless the org ONLY have saas and mdm services
    from {{ ref('int_deel_it_invoice_entries') }}
    union all
    select
        reporting_date,
        organization_id,
        true as was_initiated_by_user
    from {{ ref('int_deel_it_original_rental_contracts_tcv') }}
    union all
    select
        reporting_date,
        organization_id,
        true as was_initiated_by_user
    from {{ ref('int_deel_it_purchase_contracts_tcv') }}

),

quarters as (

    select distinct
        date_day,
        hofy_quarter_start_date,
        hofy_quarter_name
    from {{ ref('int_deel_it_calender') }}

),

months as (

    select distinct
        date_day,
        date_month,
        hofy_month_name
    from {{ ref('int_deel_it_calender') }}

),

cohort_starts as (

    select
        bookings.organization_id,
        coalesce(
            min(case when bookings.was_initiated_by_user then quarters.hofy_quarter_start_date end),
            min(quarters.hofy_quarter_start_date)
        ) as cohort_start_date,
        coalesce(
            min(case when bookings.was_initiated_by_user then quarters.hofy_quarter_start_date end),
            min(quarters.hofy_quarter_start_date)
        ) as quarterly_cohort_start_date,
        coalesce(
            min(case when bookings.was_initiated_by_user then months.date_month end),
            min(months.date_month)
        ) as monthly_cohort_start_date
    from bookings
        inner join quarters
            on bookings.reporting_date = quarters.date_day
        left join months
            on bookings.reporting_date = months.date_day
    group by bookings.organization_id

),

final as (

    select distinct
        cohort_starts.organization_id,
        quarters.hofy_quarter_name as cohort_name,
        quarters.hofy_quarter_name as quarterly_cohort_name,
        months.hofy_month_name as monthly_cohort_name,
        cohort_starts.cohort_start_date,
        cohort_starts.quarterly_cohort_start_date,
        cohort_starts.monthly_cohort_start_date,
        cohort_starts.organization_id = 'b157266e-9909-4a81-b890-49580129f3e3' as is_deel
    from cohort_starts
        inner join quarters
            on cohort_starts.quarterly_cohort_start_date = quarters.hofy_quarter_start_date
        inner join months
            on cohort_starts.monthly_cohort_start_date = months.date_month
    -- Filter out null organization_ids to prevent random value selection in DISTINCT operations
    -- Null org IDs cause issues in downstream joins and are unnecessary for cohort analysis
    where cohort_starts.organization_id is not null

)

select *
from final

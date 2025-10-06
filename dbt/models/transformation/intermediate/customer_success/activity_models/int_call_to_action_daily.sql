-- int_call_to_action_daily.sql

{{
  config(
    materialized = 'view',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with date_base as ( -- import date values for date spine
    select
        date,
        is_month_last_day_or_now
    from {{ ref('int_date') }}
    where date <= current_date
),

gainsight_call_to_action as ( -- import call to action data with start and end dates to build activity model over time
    select
        cta_id,
        organization_id,
        sf_owner_id,
        owner_email,
        created_date,
        original_due_date,
        due_date,
        closed_date,
        coalesce(closed_date, dateadd(day, 1, current_date)) as closed_date_offset,
        days_to_close,
        is_same_month_created_closed
    from {{ ref('int_gainsight_call_to_action') }}
),

final as ( -- use spine to build table with a day for every day between when a CTA was created and closed - this can be used to see a CTA funnel over time
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'cta.cta_id']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        cta.cta_id,
        cta.organization_id,
        cta.sf_owner_id,
        cta.owner_email,
        iff(d.date = cta.created_date, cta.days_to_close, null) as days_to_close,
        iff(d.date = cta.created_date, cta.is_same_month_created_closed, null) as is_same_month_created_closed,
        d.date = cta.created_date as is_created,
        d.date < cta.closed_date_offset as is_open,
        d.date = cta.due_date and d.date != cta.closed_date_offset as is_due,
        d.date > cta.due_date and d.date != cta.closed_date_offset as is_overdue,
        coalesce(d.date = cta.closed_date, false) as is_closed,
        d.date < cta.closed_date_offset and d.date > cta.due_date as is_open_overdue,
        d.date < cta.closed_date_offset and d.date <= cta.due_date as is_open_non_overdue,
        coalesce(d.date > cta.due_date and d.date = cta.closed_date, false) as is_closed_overdue,
        coalesce(d.date <= cta.due_date and d.date = cta.closed_date, false) as is_closed_non_overdue,
        date_trunc(month, d.date) = date_trunc(month, cta.due_date) as is_due_month,
        cta.created_date,
        cta.original_due_date,
        cta.due_date,
        cta.closed_date
    from
        date_base as d
        inner join gainsight_call_to_action as cta
            on d.date between cta.created_date and coalesce(cta.closed_date, current_date) -- for CTAs incomplete, we need to coalesce
)

select *
from final

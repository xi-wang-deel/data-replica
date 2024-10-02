-- int_success_plan_daily.sql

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

gainsight_success_plan as ( -- import success plan data with start and end dates to build activity model over time
    select
        success_plan_id,
        organization_id,
        entity_id,
        sf_owner_id,
        owner_email,
        success_plan_type,
        created_date,
        cancelled_date,
        due_date,
        closed_date,
        coalesce(closed_date, dateadd(day, 1, current_date)) as closed_date_offset
    from {{ ref('int_gainsight_success_plan') }}
),

final as ( -- use spine to build table with a day for every day between when a Success Plan was created and closed - this can be used to see a Success Plan funnel over time
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'sp.success_plan_id']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        sp.success_plan_id,
        sp.organization_id,
        sp.entity_id,
        sp.sf_owner_id,
        sp.owner_email,
        sp.success_plan_type,
        d.date = sp.created_date as is_created,
        d.date < sp.closed_date_offset as is_open,
        d.date = sp.due_date and d.date != sp.closed_date_offset as is_due,
        d.date > sp.due_date and d.date != sp.closed_date_offset as is_overdue,
        d.date = sp.cancelled_date as is_cancelled,
        d.date = sp.closed_date as is_closed,
        sp.created_date,
        sp.due_date,
        sp.cancelled_date,
        sp.closed_date
    from
        date_base as d
        inner join gainsight_success_plan as sp
            on d.date between sp.created_date and coalesce(sp.closed_date, current_date)
)

select *
from final

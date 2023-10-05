-- running_30d_active_contractors.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['daily']
  )
}}

with contractor_invoices_paid_at as (
    select
        date_trunc('day', paid_at) as date,
        contractor_profile_id,
        count(*) as count_total_invoices_paid_at
    from {{ ref('base_invoices') }}
    where
        is_paid = true
        and contractor_profile_id is not null
        and type not in ('REFUND_STATEMENT', 'CREDIT_NOTE')
    group by 1,2
    order by 1,2
),


daily_contractors as (
select
    aca.date as day,
    aca.contractor_profile_id
from {{ ref('all_contracts_activity') }} aca
    inner join contractor_invoices_paid_at i
        on aca.contractor_profile_id = i.contractor_profile_id and aca.date = i.date
where i.count_total_invoices_paid_at > 0
),


final as (
    select
        dateadd('day', -29, dd.date) as window_start_date,
        dd.date as window_end_date,
        count(distinct dc.contractor_profile_id) as running_30d_active_contractors
    from
        {{ ref('dim_date') }} as dd
        inner join daily_contractors as dc
            on dc.day between window_start_date and window_end_date
    where
        true
        and dd.date <= current_date
    group by 1, 2
)

select *
from final

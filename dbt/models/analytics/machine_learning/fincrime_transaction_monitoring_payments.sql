-- fincrime_transaction_monitoring_payments.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['daily']
) }}

with client_for_contractor_pay_ins as (
    select
        map.profile_id as client_id,
        tr.profile_id as contractor_id,
        tr.contract_id,
        map.organization_id,
        tr.invoice_id,
        tr.amount_usd,
        tr.created_at
    from
        {{ ref('fact_transactions') }} as tr
        left join {{ ref('base_profile_organization_contract_mapping') }} as map
            on tr.contract_id = map.contract_id
        left join {{ ref('dim_profile') }} as prof
            on tr.profile_id = prof.profile_id
    where
        tr.transaction_type = 'pay_in'
        and map.profile_type = 'client'
        and prof.profile_type = 'contractor'
),

client_for_contractor_pay_ins_last_month as (
    select *
    from
        client_for_contractor_pay_ins
    where
        created_at >= dateadd(day, -30, current_timestamp())
),

amount_per_invoice as (
    select
        invoice_id,
        sum(amount_usd) as total_invoice_amount_usd
    from
        client_for_contractor_pay_ins_last_month
    group by
        invoice_id
),

pair_aggregation as (
    select
        client_id,
        contractor_id,
        sum(amount_usd) as total_pair_amount_usd,
        count(*) as pair_count
    from
        client_for_contractor_pay_ins_last_month
    group by
        client_id,
        contractor_id
),

timelined_medians as (
    select
        client_id,
        contractor_id,
        date_trunc('week', created_at) as week_of_year,
        date_trunc('month', created_at) as month_of_year,
        date_trunc('quarter', created_at) as quarter_of_year,
        percentile_cont(0.5) within group (order by amount_usd)
            over (partition by client_id, contractor_id, date_trunc('week', created_at))
            as weekly_median,
        percentile_cont(0.5) within group (order by amount_usd)
            over (partition by client_id, contractor_id, date_trunc('month', created_at))
            as monthly_median,
        percentile_cont(0.5) within group (order by amount_usd)
            over (partition by client_id, contractor_id, date_trunc('quarter', created_at))
            as quarterly_median,
        percentile_cont(0.5) within group (order by amount_usd) over (partition by client_id, contractor_id) as lifetime_median
    from
        client_for_contractor_pay_ins
    where
        created_at < dateadd(day, -30, current_timestamp())
        and created_at >= dateadd(year, -1, current_timestamp())
),

-- first cte: removes duplicates caused by withfrawals being in the same week/month etc.
-- second cte: group by profile id and calculate median of medians
weekly_values as (
    select distinct
        client_id,
        contractor_id,
        week_of_year,
        weekly_median
    from
        timelined_medians
),

weekly_medians as (
    select
        client_id,
        contractor_id,
        median(weekly_median) as weekly_median
    from
        weekly_values
    group by
        client_id,
        contractor_id
),

monthly_values as (
    select distinct
        client_id,
        contractor_id,
        week_of_year,
        monthly_median
    from
        timelined_medians
),

monthly_medians as (
    select
        client_id,
        contractor_id,
        median(monthly_median) as monthly_median
    from
        monthly_values
    group by
        client_id,
        contractor_id
),

quarterly_values as (
    select distinct
        client_id,
        contractor_id,
        week_of_year,
        quarterly_median
    from
        timelined_medians
),

quarterly_medians as (
    select
        client_id,
        contractor_id,
        median(quarterly_median) as quarterly_median
    from
        quarterly_values
    group by
        client_id,
        contractor_id
),

lifetime_medians as (
    select distinct
        client_id,
        contractor_id,
        lifetime_median
    from
        timelined_medians
)

select
    mai.*,
    api.total_invoice_amount_usd,
    pag.total_pair_amount_usd,
    pag.pair_count,
    round((mai.amount_usd - wm.weekly_median) / wm.weekly_median, 2) as amount_percentage_increase_from_weekly_median,
    round((mai.amount_usd - mm.monthly_median) / mm.monthly_median, 2) as amount_percentage_increase_from_monthly_median,
    round((mai.amount_usd - qm.quarterly_median) / qm.quarterly_median, 2) as amount_percentage_increase_from_quarterly_median,
    round((mai.amount_usd - lm.lifetime_median) / lm.lifetime_median, 2) as amount_percentage_increase_from_lifetime_median,
    current_timestamp() as saved_at
from client_for_contractor_pay_ins_last_month as mai
    left join amount_per_invoice as api
        on mai.invoice_id = api.invoice_id
    left join pair_aggregation as pag
        on
            mai.client_id = pag.client_id
            and mai.contractor_id = pag.contractor_id
    left join
        weekly_medians as wm
        on
            mai.client_id = wm.client_id
            and mai.contractor_id = wm.contractor_id
    left join
        monthly_medians as mm
        on
            mai.client_id = mm.client_id
            and mai.contractor_id = mm.contractor_id
    left join
        quarterly_medians as qm
        on
            mai.client_id = qm.client_id
            and mai.contractor_id = qm.contractor_id
    left join
        lifetime_medians as lm
        on
            mai.client_id = lm.client_id
            and mai.contractor_id = lm.contractor_id

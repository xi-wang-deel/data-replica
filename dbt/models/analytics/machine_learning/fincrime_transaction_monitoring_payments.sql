-- fincrime_transaction_monitoring_payments.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['hourly']
) }}

with client_for_contractor_pay_ins as (
    select
        tr.transaction_id,
        cont.client_profile_id as client_id,
        cont.worker_profile_id as contractor_id,
        cont.contract_oid,
        cont.organization_id,
        cont.client_email,
        tr.invoice_id,
        tr.amount_usd,
        tr.created_at,
        dorg.company_size_segment,
        dorg.cs_customer_tier
    from
        {{ ref('int_transactions') }} as tr
        left join {{ ref('int_contracts') }} as cont
            on tr.contract_id = cont.contract_id
        left join {{ ref('int_profile') }} as profco
            on tr.profile_id = profco.profile_id
        left join {{ ref('base_organization') }} as dorg
            on cont.organization_id = dorg.organization_id
    where
        tr.transaction_type = 'pay_in'
        and profco.profile_type = 'contractor'
        and profco.domain not in ('deel', 'letsdeel')
        and cont.client_domain not in ('deel', 'letsdeel')
),

one_off_invoice as (
    select
        invoice_id,
        due,
        type
    from {{ ref('stg_deel_public__off_cycles') }}
),

client_for_contractor_pay_ins_last_month as (
    select
        pins.*,
        finv.type = 'NORMAL' as is_one_off
    from
        client_for_contractor_pay_ins as pins
        left join one_off_invoice as finv
            on pins.invoice_id = finv.invoice_id
    where
        pins.created_at >= dateadd(day, -30, current_timestamp())
),

amount_per_invoice as (
    select
        invoice_id,
        sum(amount_usd) as total_invoice_amount_usd_last_30_days
    from
        client_for_contractor_pay_ins_last_month
    group by
        invoice_id
),

pair_aggregation as (
    select
        client_id,
        contractor_id,
        sum(amount_usd) as total_pair_amount_usd_last_30_days,
        count(*) as total_pair_count_last_30_days
    from
        client_for_contractor_pay_ins_last_month
    group by
        client_id,
        contractor_id
),

company_size_medians as (
    select
        organization_id,
        median(amount_usd) as company_size_median
    from
        client_for_contractor_pay_ins
    group by
        organization_id,
        company_size_segment
),

company_tier_medians as (
    select
        organization_id,
        median(amount_usd) as company_tier_median
    from
        client_for_contractor_pay_ins
    group by
        organization_id,
        cs_customer_tier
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
),

admin_tags as (
    select
        profile_id,
        max(coalesce(lower(tag_name) = 'tm-safe', false)) as is_safe,
        max(coalesce(lower(tag_name) = 'tm-monitor', false)) as is_monitor,
        max(coalesce(lower(tag_name) = 'deeler', false)) as is_deeler
    from
        {{ ref('product_admin_tags') }}
    where profile_id is not null
    group by profile_id
)

select
    mai.transaction_id,
    mai.client_id,
    mai.contractor_id,
    mai.contract_oid,
    mai.organization_id,
    mai.invoice_id,
    mai.amount_usd,
    mai.company_size_segment,
    mai.cs_customer_tier,
    mai.is_one_off,
    mai.client_email,
    coalesce(adtco.is_safe, false) as is_contractor_safe,
    coalesce(adtco.is_monitor, false) as is_contractor_monitor,
    coalesce(adtcl.is_safe, false) as is_client_safe,
    coalesce(adtcl.is_monitor, false) as is_client_monitor,
    api.total_invoice_amount_usd_last_30_days,
    pag.total_pair_amount_usd_last_30_days,
    pag.total_pair_count_last_30_days,
    round((mai.amount_usd - wm.weekly_median) / nullifzero(wm.weekly_median), 2) as increase_rate_from_weekly_median,
    round((mai.amount_usd - mm.monthly_median) / nullifzero(mm.monthly_median), 2) as increase_rate_from_monthly_median,
    round((mai.amount_usd - qm.quarterly_median) / nullifzero(qm.quarterly_median), 2) as increase_rate_from_quarterly_median,
    round((mai.amount_usd - lm.lifetime_median) / nullifzero(lm.lifetime_median), 2) as increase_rate_from_lifetime_median,
    round((mai.amount_usd - csm.company_size_median) / nullifzero(csm.company_size_median), 2) as increase_rate_from_company_size_median,
    round((mai.amount_usd - ctm.company_tier_median) / nullifzero(ctm.company_tier_median), 2) as increase_rate_from_company_tier_median,
    mai.created_at,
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
    left join company_size_medians as csm
        on mai.organization_id = csm.organization_id
    left join company_tier_medians as ctm
        on mai.organization_id = ctm.organization_id
    left join admin_tags as adtco
        on mai.contractor_id = adtco.profile_id
    left join admin_tags as adtcl
        on mai.client_id = adtcl.profile_id
where
    coalesce(adtcl.is_deeler, false) = false

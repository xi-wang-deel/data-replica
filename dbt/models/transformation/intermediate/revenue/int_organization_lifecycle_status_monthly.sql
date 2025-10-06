--int_organization_lifecycle_status_monthly.sql
{{
  config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['daily']
  )
}}

with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('int_date') }}
    where date <= current_date()
),

saas_rev_prod as (--bring saas revenues by product, org and month
    select
        date_trunc('month', r.revenue_date) as rev_month,
        rs.business_unit,
        rs.primary_product_code,
        r.organization_id,
        sum(r.revenue_in_usd) as total_saas_rev_usd
    from {{ ref('int_revenue_union') }} as r
        left join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on r.revenue_stream_id = rs.revenue_stream_id
    where
        rs.is_saas = true
        and r.revenue_in_usd > 0
        and r.is_refund = false
    group by all
),

saas_periods_prod as (--create the start and end date of saas rev generation
    select
        organization_id,
        business_unit,
        primary_product_code,
        min(rev_month) as start_date,
        max(rev_month) as end_date
    from saas_rev_prod
    group by 1, 2, 3
),

saas_periods_org as (--create the start and end date of saas rev generation
    select
        organization_id,
        min(rev_month) as start_date,
        max(rev_month) as end_date
    from saas_rev_prod
    group by 1
),

date_spine_prod as (--date spine with revenue periods at product level, distinct date spines is needed once
    --we are gonna make flags at product and org level to create the proper categorization
    select
        d.date,
        ror.organization_id,
        ror.primary_product_code,
        ror.business_unit,
        ror.start_date,
        ror.end_date
    from date_base as d
        inner join saas_periods_prod as ror
            on d.date::date between ror.start_date::date and ror.end_date::date
),

date_spine_org as (--date spine with revenue periods at org level
    select
        d.date,
        ror.organization_id,
        ror.start_date,
        ror.end_date
    from date_base as d
        inner join saas_periods_org as ror
            on d.date::date between ror.start_date::date and ror.end_date::date
),

flags_prod as (--adding revenue and date spine together and also creating flags of periods where we don't have
    --saas for 6 months and 6 months without saas for a given product
    select
        dr.date as reporting_month,
        dr.organization_id,
        dr.primary_product_code,
        dr.business_unit,
        rcm.total_saas_rev_usd,
        coalesce(coalesce(
            lag(rcm.total_saas_rev_usd, 1) over (partition by dr.organization_id, dr.primary_product_code, dr.business_unit order by dr.date),
            lag(rcm.total_saas_rev_usd, 2) over (partition by dr.organization_id, dr.primary_product_code, dr.business_unit order by dr.date),
            lag(rcm.total_saas_rev_usd, 3) over (partition by dr.organization_id, dr.primary_product_code, dr.business_unit order by dr.date),
            lag(rcm.total_saas_rev_usd, 4) over (partition by dr.organization_id, dr.primary_product_code, dr.business_unit order by dr.date),
            lag(rcm.total_saas_rev_usd, 5) over (partition by dr.organization_id, dr.primary_product_code, dr.business_unit order by dr.date),
            lag(rcm.total_saas_rev_usd, 6) over (partition by dr.organization_id, dr.primary_product_code, dr.business_unit order by dr.date)
        ) is null, false) as six_months_no_saas_on_product
    from date_spine_prod as dr
        left join saas_rev_prod as rcm
            on
                dr.primary_product_code = rcm.primary_product_code
                and dr.date = rcm.rev_month
                and dr.organization_id = rcm.organization_id
                and dr.business_unit = rcm.business_unit
),

flags_org as (
    select
        dr.date as reporting_month,
        dr.organization_id,
        dr.start_date as org_first_month,
        coalesce(coalesce(
            lag(sum(rcm.total_saas_rev_usd), 1) over (partition by dr.organization_id order by dr.date),
            lag(sum(rcm.total_saas_rev_usd), 2) over (partition by dr.organization_id order by dr.date),
            lag(sum(rcm.total_saas_rev_usd), 3) over (partition by dr.organization_id order by dr.date),
            lag(sum(rcm.total_saas_rev_usd), 4) over (partition by dr.organization_id order by dr.date),
            lag(sum(rcm.total_saas_rev_usd), 5) over (partition by dr.organization_id order by dr.date),
            lag(sum(rcm.total_saas_rev_usd), 6) over (partition by dr.organization_id order by dr.date)
        ) is null, false) as six_months_no_saas
    from date_spine_org as dr
        left join saas_rev_prod as rcm
            on
                dr.date = rcm.rev_month
                and dr.organization_id = rcm.organization_id
    group by 1, 2, 3
),

final as (--final CTE adding the classification
    select
        {{ dbt_utils.generate_surrogate_key(['fp.reporting_month', 'fp.organization_id', 'fp.business_unit', 'fp.primary_product_code']) }}
            as unique_key,
        fp.reporting_month,
        coalesce(fp.organization_id::int::text, 'no_organization_attributed') as organization_id,
        fp.primary_product_code,
        fp.business_unit,
        fp.total_saas_rev_usd,
        fo.six_months_no_saas,
        fp.six_months_no_saas_on_product,
        case
            when --first month of revenue generation will be classified as new logo
                fo.org_first_month <= fp.reporting_month
                and fp.total_saas_rev_usd > 0
                and fo.six_months_no_saas = true
                and fp.six_months_no_saas_on_product = true then 'new_logo'

            when --first month of revenue generation when we have multiple products, both will be classified as new logo
                fo.org_first_month = fp.reporting_month
                and fp.total_saas_rev_usd > 0
                and fo.six_months_no_saas = false
                and fp.six_months_no_saas_on_product = true then 'new_logo'

            when --when we have revenue being generated and we don't have 6 months without revenue, it's expansion
                fo.org_first_month < fp.reporting_month
                and fp.total_saas_rev_usd > 0
                and fo.six_months_no_saas = false
                and fp.six_months_no_saas_on_product = false
                then 'existing_business'

            when --when we have a new product code generating revenue, it will be a cross sell
                fo.org_first_month < fp.reporting_month
                and fp.total_saas_rev_usd > 0
                and fo.six_months_no_saas = false
                and fp.six_months_no_saas_on_product = true then 'cross_sell'
        end as org_product_lifecycle_status

    from flags_prod as fp
        left join flags_org as fo
            on
                fp.organization_id = fo.organization_id
                and fp.reporting_month = fo.reporting_month
)

select * from final

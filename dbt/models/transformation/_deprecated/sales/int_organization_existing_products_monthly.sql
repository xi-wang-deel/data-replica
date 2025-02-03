-- int_organization_existing_products_monthly
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['daily'],
    enabled = false
) }}

with fact_invoices as (
    {{ dbt_utils.union_relations([
        ref('int_child_invoices'),
        ref('int_payment_statements')
    ]) }}
),

fact_revenues as (
    select *
    from {{ ref('fact_revenues_base') }}
),

salesforce_product as (
    select *
    from {{ ref('stg_salesforce_deel__product_info') }}
),

existing_product_fees as ( -- Gets the monthly past payments for all product categories
    select
        fr.organization_id,
        fr.account_id,
        case
            when fr.revenue_stream_id = 115 then 'ENGAGE'
            when fr.revenue_stream_id = 111 then 'ENTITY_SETUP'
            when fr.revenue_stream_id = 9 then 'EOR'
            when fr.revenue_stream_id = 42 then 'EQUITY'
            when fr.revenue_stream_id in (36, 45, 46, 50, 51, 54, 78, 79, 80) then 'GP'
            when fr.revenue_stream_id = 28 then 'CONTRACTOR'
            when fr.revenue_stream_id = 73 then 'PEO'
            when fr.revenue_stream_id = 34 then 'PREMIUM'
            when fr.revenue_stream_id = 5 then 'SHIELD'
            when fr.revenue_stream_id in (63, 64) then 'US_PAYROLL'
        end as product_category_comp,
        date_trunc(month, fi.paid_at::date) as paid_month,
        max(fi.paid_at::date) as latest_paid_at
    from fact_revenues as fr
        left join fact_invoices as fi
            on fr.invoice_id = fi.invoice_id
    where
        fi.paid_at is not null
        and fi.status not in ('failed', 'refunded')
        and product_category_comp is not null
    group by all
),

existing_product_spine as ( -- Creates a monthly spine per org and existing product category
    select
        products.organization_id,
        products.account_id,
        dd.date as interval_month,
        products.product_category_comp
    from {{ ref('int_date') }} as dd,
        lateral (select distinct
            organization_id,
            account_id,
            product_category_comp
        from existing_product_fees) as products
    where
        dd.day = 1
        and dd.date between '2022-06-01' and current_date
),

existing_products as ( -- Defines if a product category should be classified as existing (<= 6 months since last payment)
    select
        sp.organization_id,
        sp.account_id,
        sp.interval_month,
        sp.product_category_comp,
        max(pf.latest_paid_at)
            over (
                partition by sp.organization_id, sp.product_category_comp order by sp.interval_month rows between unbounded preceding and 1 preceding
            )
            as last_paid_date,
        datediff('month', date_trunc('month', last_paid_date), sp.interval_month) as months_since_last_fee_payment,
        coalesce(months_since_last_fee_payment, 100) <= 6 as is_existing_product
    from existing_product_spine as sp
        left join existing_product_fees as pf
            on
                sp.interval_month = pf.paid_month
                and sp.product_category_comp = pf.product_category_comp
                and sp.organization_id = pf.organization_id
    qualify sp.interval_month >= '2023-01-01'
),

products as (
    select distinct
        product_name_id,
        product_code,
        case
            when product_code in ('EOR', 'MOB-EOR')
                then 'EOR'
            when product_code = 'IC'
                then 'CONTRACTOR'
            when product_code in ('SHD', 'SHD-A', 'SHA_A')
                then 'SHIELD'
            when product_code in ('ESU', 'ESU-L')
                then 'ENTITY_SETUP'
            when product_code in ('Parallel Payroll Fee', 'PAY-SU', 'PAY-SU-PC', 'PAY-OB', 'GP', 'Managed HR', 'PRC', 'PTF', 'UK Payroll')
                then 'GP'
            when product_code in ('PEO-T1', 'PEO-T2')
                then 'PEO'
            when product_code = 'IC-P'
                then 'PREMIUM'
            when product_code = 'USP'
                then 'US_PAYROLL'
            when product_code = 'ENG'
                then 'ENGAGE'
            when product_code = 'EAS'
                then 'EQUITY'
        end as product_category_comp
    from salesforce_product
    where
        product_category_comp is not null
        and is_active
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ep.interval_month', 'ep.organization_id', 'pr.product_code']) }} as unique_key,
        ep.organization_id,
        ep.account_id,
        ep.product_category_comp,
        pr.product_code,
        pr.product_name_id,
        ep.is_existing_product,
        ep.interval_month,
        ep.last_paid_date

    from existing_products as ep

        left join products as pr
            on ep.product_category_comp = pr.product_category_comp
    where ep.organization_id is not null
)

select * from final

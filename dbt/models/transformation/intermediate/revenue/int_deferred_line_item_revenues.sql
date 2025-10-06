--int_deferred_line_item_revenues.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly']
) }}

{% set annual = ('travel_insurance_annual', 'global_hr_consulting_annual_fee', 'equity_annual_fee', 'travel_insurance_annual', 'dpo_as_a_service_annual_subscription')
    %}

with reports as (
    select * from {{ ref('int_revenue_reports') }}
),

line_item_revenue_mapping as (
    select * from {{ ref('line_item_revenue_mapping') }} where line_item_revenue_source in ('deferred')
),

line_item as (
    select *,
    date_trunc('month', date_service_start)::date as start_service_month,
    date_trunc('month', date_service_start)::date + interval '11 month' as annual_service_end_month
    from {{ ref('stg_deel_public__invoice_line_item') }}
    where deleted_at is null
),

child_invoices as (
    select
        *,
        date_trunc('month', issued_at)::date as start_month,
        date_trunc('month', issued_at)::date + interval '5 month' as semi_annual_end_month,
        date_trunc('month', issued_at)::date + interval '11 month' as annual_end_month
    from {{ ref('int_child_invoices') }}
),

line_items_child_invoices as (
    select
        li.line_item_id,
        li.invoice_id,
        ci.organization_id,
        li.type as line_item_type,
        li.description,
        li.report_id,
        ci.currency,
        ci.status as invoice_status,
        ci.status,
        ci.conversion_rate,
        ci.type,
        li.total,
        coalesce(li.start_service_month, ci.start_month) as start_month,
        ci.semi_annual_end_month,
        coalesce(li.annual_service_end_month, ci.annual_end_month) as annual_end_month,
    from line_item as li
        left join child_invoices as ci
            on li.invoice_id = ci.invoice_id
),

dates as (
    select distinct date_trunc('month', date) as date_month
    from {{ ref('int_date') }}
),

final as (
    select
    -- IDs
        lic.line_item_id,
        lic.invoice_id,
        rp.contract_id,
        lic.organization_id,
        mp.revenue_stream_id,

        -- Strings
        lic.line_item_type,
        lic.description,
        lic.currency,
        lic.invoice_status,

        -- Dates
        --Determining the different recognition dates
        dd.date_month as revenue_date,
        null as revenue_date_ts,
        dd.date_month as sales_revenue_date,

        --Booleans
        --Determining the different recognition types separating them by blocks
        coalesce(lic.status in ('open', 'pending', 'processing', 'paid', 'credited', 'refunded'), false) as is_revenue_recognizable,

        --Numbers
        lic.conversion_rate,
        div0null(lic.total, 6) as amount_in_local_currency,
        div0null(div0null(lic.total, 6), lic.conversion_rate) as revenue_in_usd

    from line_items_child_invoices as lic
        left join line_item_revenue_mapping as mp
            on lic.line_item_type = mp.line_item_type
        left join reports as rp
            on lic.report_id = rp.public_id
        inner join dates as dd
            on dd.date_month between lic.start_month and lic.semi_annual_end_month
    where
        is_revenue_recognizable = true
        and (
            lic.type not in ('CREDIT_NOTE')
            or lic.type ilike '%deposit%'
        )
        and revenue_date < current_date()
        and mp.revenue_stream_code in ('equipment_rental_six_months_upfront')
    group by all

    union all

    select
    -- IDs
        lic.line_item_id,
        lic.invoice_id,
        rp.contract_id,
        lic.organization_id,
        mp.revenue_stream_id,

        -- Strings
        lic.line_item_type,
        lic.description,
        lic.currency,
        lic.invoice_status,

        -- Dates
        --Determining the different recognition dates
        dd.date_month as revenue_date,
        null as revenue_date_ts,
        dd.date_month as sales_revenue_date,

        --Booleans
        --Determining the different recognition types separating them by blocks
        coalesce (lic.status in ('open', 'pending', 'processing', 'paid'), false) as is_revenue_recognizable,

        --Numbers
        lic.conversion_rate,
        div0null(lic.total, 12) as amount_in_local_currency,
        div0null(div0null(lic.total, 12), lic.conversion_rate) as revenue_in_usd

    from line_items_child_invoices as lic
        left join line_item_revenue_mapping as mp
            on lic.line_item_type = mp.line_item_type
        left join reports as rp
            on lic.report_id = rp.public_id
        inner join dates as dd
            on dd.date_month between lic.start_month and lic.annual_end_month
    where
        is_revenue_recognizable = true
        and (
            lic.type not in ('CREDIT_NOTE')
            or lic.type ilike '%deposit%'
        )
        and revenue_date < current_date()
        and mp.revenue_stream_code in {{ annual }}
    group by all
)

select
    {{ dbt_utils.generate_surrogate_key(['line_item_id', 'invoice_id', 'revenue_stream_id', 'revenue_date']) }} as unique_key,
    *
from final

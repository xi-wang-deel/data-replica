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
    select * from {{ ref('stg_deel_public__invoice_line_item') }} where deleted_at is null
),

child_invoices as (
    select
        *,
        date_trunc('month', issued_at)::date as start_month,
        date_trunc('month', issued_at)::date + interval '5 month' as semi_annual_end_month,
        date_trunc('month', issued_at)::date + interval '11 month' as annual_end_month
    from {{ ref('int_child_invoices') }}
),

dates as (
    select distinct date_trunc('month', date) as date_month
    from {{ ref('int_date') }}
),

final as (
    select
    -- IDs
        li.line_item_id,
        li.invoice_id,
        rp.contract_id,
        ci.organization_id,
        mp.revenue_stream_id,

        -- Strings
        li.type as line_item_type,
        li.description,
        ci.currency,
        ci.status as invoice_status,

        -- Dates
        --Determining the different recognition dates
        dd.date_month as revenue_date,
        dd.date_month as sales_revenue_date,

        --Booleans
        --Determining the different recognition types separating them by blocks
        coalesce (ci.status in ('open', 'pending', 'processing', 'paid'), false) as is_revenue_recognizable,

        --Numbers
        ci.conversion_rate,
        div0null(li.total, 6) as amount_in_local_currency,
        div0null(div0null(li.total, 6), ci.conversion_rate) as revenue_in_usd

    from line_item as li
        left join child_invoices as ci
            on li.invoice_id = ci.invoice_id
        left join line_item_revenue_mapping as mp
            on li.type = mp.line_item_type
        left join reports as rp
            on li.report_id = rp.public_id
        inner join dates as dd
            on dd.date_month between ci.start_month and ci.semi_annual_end_month
    where
        is_revenue_recognizable = true
        and (
            ci.type not in ('CREDIT_NOTE')
            or ci.type ilike '%deposit%'
        )
        and revenue_date < current_date()
        and mp.revenue_stream_code in ('equipment_rental_six_months_upfront')
    group by all

    union all

    select
    -- IDs
        li.line_item_id,
        li.invoice_id,
        rp.contract_id,
        ci.organization_id,
        mp.revenue_stream_id,

        -- Strings
        li.type as line_item_type,
        li.description,
        ci.currency,
        ci.status as invoice_status,

        -- Dates
        --Determining the different recognition dates
        dd.date_month as revenue_date,
        dd.date_month as sales_revenue_date,

        --Booleans
        --Determining the different recognition types separating them by blocks
        coalesce (ci.status in ('open', 'pending', 'processing', 'paid'), false) as is_revenue_recognizable,

        --Numbers
        ci.conversion_rate,
        div0null(li.total, 12) as amount_in_local_currency,
        div0null(div0null(li.total, 12), ci.conversion_rate) as revenue_in_usd

    from line_item as li
        left join child_invoices as ci
            on li.invoice_id = ci.invoice_id
        left join line_item_revenue_mapping as mp
            on li.type = mp.line_item_type

        left join reports as rp
            on li.report_id = rp.public_id
        inner join dates as dd
            on dd.date_month between ci.start_month and ci.annual_end_month
    where
        is_revenue_recognizable = true
        and (
            ci.type not in ('CREDIT_NOTE')
            or ci.type ilike '%deposit%'
        )
        and revenue_date < current_date()
        and mp.revenue_stream_code in {{ annual }}
    group by all
)

select
    {{ dbt_utils.generate_surrogate_key(['line_item_id', 'invoice_id', 'revenue_stream_id', 'revenue_date']) }} as unique_key,
    *
from final

--rev_benefits_contributions.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

{% set contribution_benefits_types = ('health_allowance', 'health_benefit', 'health_allowance_plan_cost',
    'mental_health_plan_cost', 'life_insurance_plan_cost' , 'mental_health', 'life_insurance', 'accident_and_disability')
    %}

with dates as (
    select distinct date_trunc('month', date) as date_month
    from {{ ref('int_date') }}
),

partial_refunds as (
    select
        report_id,
        amount_refunded
    from {{ ref('stg_deel_public__invoice_line_item') }}
    where amount_refunded > 0
),

benefits_amounts as (
    --monthly invoice recognition
    select
        r.hourly_report_id as report_id,
        i.issued_at::date as issued_date,
        i.issued_at,
        r.contract_id,
        r.invoice_id,
        r.total,
        r.total_usd,
        coalesce(r.currency, i.currency) as currency,
        r.fx_rate,
        i.profile_id,
        i.team_id,
        r.type,
        c.country as contract_country,
        li.markup_percentage,
        --the formula used on the markup benefits is 1 + markup percentage. If there is no markup, the contribution stays the same
        iff(li.markup_percentage is not null, li.markup_percentage + 1, 1) as markup_benefits_percentage,
        i.transaction_id,
        i.organization_id,
        i.status as invoice_status,
        i.payment_method,
        coalesce (c.country = 'AE' and r.type = 'health_allowance', false) as is_deferred,
        date_trunc('month', issued_at) as start_month,
        date_trunc('month', issued_at) + interval '11 month' as end_month,
        i.issued_at::date as revenue_date,
        coalesce(pr.amount_refunded, 0) as line_item_amount_refunded,
        div0null(coalesce(pr.amount_refunded, 0), r.fx_rate) as line_item_amount_refunded_usd,
        --total charged divided by markup_benefits_percentage (charged / 1 + markup percentage) = contribution
        (r.total - line_item_amount_refunded) / markup_benefits_percentage as contribution_total,
        (r.total_usd - line_item_amount_refunded_usd) / markup_benefits_percentage as contribution_total_usd,
        --total charged - contribution total (charged / 1 + markup percentage). If there is no markup, the amount will be zero
        (r.total - line_item_amount_refunded) - ((r.total - line_item_amount_refunded) / markup_benefits_percentage) as markup_total,
        (r.total_usd - line_item_amount_refunded_usd)
        - ((r.total_usd - line_item_amount_refunded_usd) / markup_benefits_percentage) as markup_total_usd

    from {{ ref('int_hourly_report') }} as r
        left join {{ ref('stg_deel_public__invoice_line_item') }} as li
            on
                r.hourly_report_uuid = li.report_id
                and li.total > 0
        --line items needs to be above zero because the refunds already counts on the positive charges, otherwise
        --we can bring duplicates and the refunds is deducted above
        left join partial_refunds as pr
            on r.hourly_report_uuid = pr.report_id
        left join {{ ref('int_child_invoices') }} as i
            on r.invoice_id = i.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on i.contract_id = c.contract_id
    where
        r.type in {{ contribution_benefits_types }}
        and c.contract_type = 'eor' --this avoid the automatic recognition in case we start to charge for other products
        and i.status in ('pending', 'processing', 'paid') --standard revenue invoice recognition
        and i.type not in ('EOR_DEPOSIT') --exclude deposit invoices: same hourly_report.type, but not revenue
        and is_deferred = false

    group by all

    union all

    --deferred invoice recognition
    select
        r.hourly_report_id as report_id,
        i.issued_at::date as issued_date,
        i.issued_at,
        r.contract_id,
        r.invoice_id,
        r.total,
        r.total_usd,
        coalesce(r.currency, i.currency) as currency,
        r.fx_rate,
        i.profile_id,
        i.team_id,
        r.type,
        c.country as contract_country,
        li.markup_percentage,
        --the formula used on the markup benefits is 1 + markup percentage. If there is no markup, the contribution stays the same
        iff(li.markup_percentage is not null, li.markup_percentage + 1, 1) as markup_benefits_percentage,
        i.transaction_id,
        i.organization_id,
        i.status as invoice_status,
        i.payment_method,
        coalesce (c.country = 'AE' and r.type = 'health_allowance', false) as is_deferred,
        date_trunc('month', issued_at) as start_month,
        date_trunc('month', issued_at) + interval '11 month' as end_month,
        dd.date_month as revenue_date,
        coalesce(pr.amount_refunded, 0) as line_item_amount_refunded,
        div0null(coalesce(pr.amount_refunded, 0), r.fx_rate) as line_item_amount_refunded_usd,
        --total charged divided by markup_benefits_percentage (charged / 1 + markup percentage) = contribution
        div0null((r.total - line_item_amount_refunded) / markup_benefits_percentage, 12) as contribution_total,
        div0null((r.total_usd - line_item_amount_refunded_usd) / markup_benefits_percentage, 12) as contribution_total_usd,
        --total charged - contribution total (charged / 1 + markup percentage). If there is no markup, the amount will be zero
        div0null((r.total - line_item_amount_refunded) - ((r.total - line_item_amount_refunded) / markup_benefits_percentage), 12) as markup_total,
        div0null(
            (r.total_usd - line_item_amount_refunded_usd)
            - ((r.total_usd - line_item_amount_refunded_usd) / markup_benefits_percentage), 12
        ) as markup_total_usd

    from {{ ref('int_hourly_report') }} as r
        left join {{ ref('stg_deel_public__invoice_line_item') }} as li
            on
                r.hourly_report_uuid = li.report_id
                and li.total > 0
        --line items needs to be above zero because the refunds already counts on the positive charges, otherwise
        --we can bring duplicates and the refunds is deducted above
        left join partial_refunds as pr
            on r.hourly_report_uuid = pr.report_id
        left join {{ ref('int_child_invoices') }} as i
            on r.invoice_id = i.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on i.contract_id = c.contract_id
        inner join dates as dd
            on dd.date_month between start_month and end_month
    where
        r.type in {{ contribution_benefits_types }}
        and c.contract_type = 'eor' --this avoid the automatic recognition in case we start to charge for other products
        and i.status in ('pending', 'processing', 'paid') --standard revenue invoice recognition
        and i.type not in ('EOR_DEPOSIT') --exclude deposit invoices: same hourly_report.type, but not revenue
        and is_deferred = true

    group by all
),

final as (
    select
        -- IDs
        null as line_item_id,
        transaction_id,
        invoice_id,
        contract_id,
        organization_id,
        147 as revenue_stream_id,

        profile_id,
        team_id,
        report_id,

        -- Strings
        currency,
        null as line_item_type,
        invoice_status,
        payment_method,
        contract_country,
        type,

        -- Numbers
        fx_rate,
        markup_percentage,
        markup_total_usd as revenue_in_usd,
        markup_total as amount_in_local_currency,

        -- Timestamps
        revenue_date,
        revenue_date as sales_revenue_date

    from
        benefits_amounts
    where markup_total_usd > 0

    union all

    select
        -- IDs
        null as line_item_id,
        transaction_id,
        invoice_id,
        contract_id,
        organization_id,
        148 as revenue_stream_id,

        profile_id,
        team_id,
        report_id,

        -- Strings
        currency,
        null as line_item_type,
        invoice_status,
        payment_method,
        contract_country,
        type,

        -- Numbers
        fx_rate,
        markup_percentage,
        contribution_total_usd as revenue_in_usd,
        contribution_total as amount_in_local_currency,

        -- Timestamps
        revenue_date,
        revenue_date as sales_revenue_date

    from
        benefits_amounts
    where
        contribution_total_usd > 0
)

select
    {{ dbt_utils.generate_surrogate_key(['invoice_id', 'report_id', 'contract_id', 'revenue_date', 'revenue_stream_id']) }} as unique_key,
    *
from final

--int_rev_benefits.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

{% set contribution_benefits_types = ('EOR_LIFE_INSURANCE_PLAN_COST', 'EOR_MENTAL_HEALTH_PLAN_COST',
    'EOR_HEALTH_ALLOWANCE_PLAN_COST', 'EOR_HEALTH_BENEFIT', 'EOR_MENTAL_HEALTH', 'EOR_ACCIDENT_AND_DISABILITY',
    'EOR_HEALTH_ALLOWANCE', 'EOR_LIFE_INSURANCE', 'EOR_VISA_MANAGEMENT_FEE', 'EOR_HEALTH_BENEFIT_PLAN_COST')
    %}

{% set deferred_countries = ('AE') %}

with child_invoices as (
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

partial_refunds as (
    select
        report_id,
        amount_refunded
    from {{ ref('stg_deel_public__invoice_line_item') }}
    where amount_refunded > 0
),

benefits_amounts as (
    select
        li.line_item_id,
        i.issued_at::date as issued_date,
        c.contract_id,
        i.invoice_id,
        i.currency,
        i.profile_id,
        i.team_id,
        c.country as contract_country,
        li.markup_percentage,
        --the formula used on the markup benefits is 1 + markup percentage. If there is no markup, the contribution stays the same
        iff(li.markup_percentage is not null, li.markup_percentage + 1, 1) as markup_benefits_percentage,
        i.transaction_id,
        i.organization_id,
        i.status as invoice_status,
        i.payment_method,
        li.type as line_item_type,
        li.description,
        i.conversion_rate,
        i.start_month,
        i.semi_annual_end_month,
        i.annual_end_month,
        coalesce(c.country in ('{{ deferred_countries }}') and li.type = 'EOR_HEALTH_ALLOWANCE', false) as is_deferred,
        coalesce(pr.amount_refunded, 0) as line_item_amount_refunded,
        --total charged divided by markup_benefits_percentage (charged / 1 + markup percentage) = contribution
        (li.total - line_item_amount_refunded) / markup_benefits_percentage as contribution_total,
        ((li.total - line_item_amount_refunded) / i.conversion_rate) / markup_benefits_percentage as contribution_total_usd,
        --total charged - contribution total (charged / 1 + markup percentage). If there is no markup, the amount will be zero
        (li.total - line_item_amount_refunded) - ((li.total - line_item_amount_refunded) / markup_benefits_percentage) as markup_total,
        div0null(markup_total, i.conversion_rate) as markup_total_usd

    from {{ ref('stg_deel_public__invoice_line_item') }} as li
    --line items needs to be above zero because the refunds already counts on the positive charges, otherwise
        --we can bring duplicates and the refunds is deducted above
        left join child_invoices as i
            on li.invoice_id = i.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on i.contract_id = c.contract_id
        left join partial_refunds as pr
            on li.report_id = pr.report_id
    where
        li.type in {{ contribution_benefits_types }}
        and c.contract_type = 'eor' --this avoid the automatic recognition in case we start to charge for other products
        and i.status in ('pending', 'processing', 'paid', 'credited', 'refunded') --standard revenue invoice recognition
        and i.type not in ('EOR_DEPOSIT') --exclude deposit invoices: same hourly_report.type, but not revenue
        and li.total > 0
        and li.deleted_at is null

    group by all
),

final as (
    select
        -- IDs
        ba.line_item_id,
        ba.invoice_id,
        ba.contract_id,
        ba.organization_id,
        147 as revenue_stream_id,

        -- Strings
        ba.line_item_type,
        ba.description,
        ba.currency,
        ba.invoice_status,

        -- Dates
        dd.date_month as revenue_date,
        null as revenue_date_ts,
        dd.date_month as sales_revenue_date,

        --Booleans
        --Determining the different recognition types separating them by blocks
        true as is_revenue_recognizable,

        --Numbers
        ba.conversion_rate,
        div0null(ba.markup_total, 12) as amount_in_local_currency,
        div0null(ba.markup_total_usd, 12) as revenue_in_usd

    from benefits_amounts as ba
        inner join dates as dd
            on
                dd.date_month between ba.start_month
                and ba.annual_end_month
    where
        ba.markup_total_usd > 0
        and ba.is_deferred = true

    union all

    select
        -- IDs
        line_item_id,
        invoice_id,
        contract_id,
        organization_id,
        147 as revenue_stream_id,

        -- Strings
        line_item_type,
        description,
        currency,
        invoice_status,

        -- Dates
        issued_date as revenue_date,
        null as revenue_date_ts,
        issued_date as sales_revenue_date,

        --Booleans
        --Determining the different recognition types separating them by blocks
        true as is_revenue_recognizable,

        --Numbers
        conversion_rate,
        markup_total as amount_in_local_currency,
        markup_total_usd as revenue_in_usd

    from benefits_amounts
    where
        markup_total_usd > 0
        and is_deferred = false

    union all

    select
        -- IDs
        line_item_id,
        invoice_id,
        contract_id,
        organization_id,
        148 as revenue_stream_id,

        -- Strings
        line_item_type,
        description,
        currency,
        invoice_status,

        -- Dates
        issued_date as revenue_date,
        null as revenue_date_ts,
        issued_date as sales_revenue_date,

        --Booleans
        --Determining the different recognition types separating them by blocks
        true as is_revenue_recognizable,

        --Numbers
        conversion_rate,
        contribution_total as amount_in_local_currency,
        contribution_total_usd as revenue_in_usd

    from benefits_amounts
    where
        contribution_total_usd > 0
        and is_deferred = false

    union all

    select
        -- IDs
        ba.line_item_id,
        ba.invoice_id,
        ba.contract_id,
        ba.organization_id,
        148 as revenue_stream_id,

        -- Strings
        ba.line_item_type,
        ba.description,
        ba.currency,
        ba.invoice_status,

        -- Dates
        dd.date_month as revenue_date,
        null as revenue_date_ts,
        dd.date_month as sales_revenue_date,

        --Booleans
        --Determining the different recognition types separating them by blocks
        true as is_revenue_recognizable,

        --Numbers
        ba.conversion_rate,
        div0null(ba.contribution_total, 12) as amount_in_local_currency,
        div0null(ba.contribution_total_usd, 12) as revenue_in_usd
    from benefits_amounts as ba
        inner join dates as dd
            on
                dd.date_month between ba.start_month
                and ba.annual_end_month
    where
        ba.contribution_total_usd > 0
        and ba.is_deferred = true
)

select
    {{ dbt_utils.generate_surrogate_key(['invoice_id', 'line_item_id', 'contract_id', 'revenue_stream_id', 'revenue_date']) }} as unique_key,
    *
from final

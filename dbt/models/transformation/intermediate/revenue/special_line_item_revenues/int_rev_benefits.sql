--int_rev_benefits.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}

{% set contribution_benefits_types = ('EOR_LIFE_INSURANCE_PLAN_COST', 'EOR_MENTAL_HEALTH_PLAN_COST',
    'EOR_HEALTH_ALLOWANCE_PLAN_COST', 'EOR_HEALTH_BENEFIT', 'EOR_MENTAL_HEALTH', 'EOR_ACCIDENT_AND_DISABILITY',
    'EOR_HEALTH_ALLOWANCE', 'EOR_LIFE_INSURANCE', 'EOR_VISA_MANAGEMENT_FEE')
    %}


with benefits_amounts as (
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
        --total charged divided by markup_benefits_percentage (charged / 1 + markup percentage) = contribution
        (li.total) / markup_benefits_percentage as contribution_total,
        (li.total / i.conversion_rate) / markup_benefits_percentage as contribution_total_usd,
        --total charged - contribution total (charged / 1 + markup percentage). If there is no markup, the amount will be zero
        (li.total) - (li.total / markup_benefits_percentage) as markup_total,
        (li.total / i.conversion_rate)
        - ((li.total / i.conversion_rate) / markup_benefits_percentage) as markup_total_usd

    from {{ ref('stg_deel_public__invoice_line_item') }} as li
    --line items needs to be above zero because the refunds already counts on the positive charges, otherwise
        --we can bring duplicates and the refunds is deducted above
        left join {{ ref('int_child_invoices') }} as i
            on li.invoice_id = i.invoice_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on i.contract_id = c.contract_id
    where
        li.type in {{ contribution_benefits_types }}
        and c.contract_type = 'eor' --this avoid the automatic recognition in case we start to charge for other products
        and i.status in ('pending', 'processing', 'paid') --standard revenue invoice recognition
        and li.total > 0
        and li.deleted_at is null

    group by all
),

final as (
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
        issued_date as sales_revenue_date,

        --Booleans
        --Determining the different recognition types separating them by blocks
        true as is_revenue_recognizable,

        --Numbers
        conversion_rate,
        markup_total as amount_in_local_currency,
        markup_total_usd as revenue_in_usd

    from benefits_amounts
    where markup_total_usd > 0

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
)

select
    {{ dbt_utils.generate_surrogate_key(['invoice_id', 'line_item_id', 'contract_id', 'revenue_stream_id']) }} as unique_key,
    *
from final

-- int_pdh_product_sales_deel_us_payroll.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub'],
    incremental_strategy='delete+insert',
    on_schema_change = 'fail',
    transient = false,
    cluster_by=['reporting_date'],
) }}

with spine as (
    select *
    from {{ ref('int_pdh_daily_organization_spine') }}
    {% if is_incremental() %} --noqa
        where reporting_date >= (select coalesce(max(reporting_date), '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),


-- CTE with Order Form details, we care whether there is active, prepaid OF for a given product code
order_forms as (
    select
        organization_id::int as organization_id,
        max(order_form_end_date) as order_form_end_date,
        min(first_payment_date) as purchase_date
    from {{ ref('int_order_form_line_items') }}
    where
        order_form_end_date >= current_date
        and product_code = 'USP'
    group by all
),

-- CTE with revenue details, each product code will have one or many revenue streams assigned and we check whethe there is/was revenue in the reporting month or month preceding
revenue as (
    select
        spine.reporting_date,
        revenue.organization_id::int as organization_id,
        max(revenue.revenue_date) as last_revenue_date
    from spine
        left join {{ ref('fact_revenues_base') }} as revenue
            on
                revenue.organization_id::int = spine.organization_id::int
                and revenue.revenue_stream_id = 63
                and revenue.status = 'paid'
                and revenue.revenue_in_usd > 0
                and revenue.revenue_date between date_trunc('month', spine.reporting_date)
                - interval '6 month' and spine.reporting_date
    group by all
),

-- CTE with organization product eligibility, we check whether the product is available for the given organization
organization_product_eligibility as (
    select organization_id::int as organization_id
    from {{ ref('int_legal_entity') }}
    where
        count_eor_contracts_active >= 6 -- GP is available only if there are 6 or more EOR contracts in one country
        and country_code = 'US'
    group by all
),

-- In the final query we first check orderforms whether there is prepayment, if yes we consider product as purchased (on a given date).
-- If there is no OF or OF is not prepaid, we take the linked revenue stream and check whether there is/was revenue in the reporting month or month preceding; if yes we consider product as purchased.
joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        'sales_deel_payroll' as feature_category,
        'sales_deel_us_payroll' as feature_name,
        'purchase' as metric_category,
        'is_deel_us_payroll_purchased' as metric_name,
        case
            when order_forms.purchase_date is null and order_forms.order_form_end_date >= spine.reporting_date then 'purchased_of_signed'
            when order_forms.purchase_date is not null and order_forms.order_form_end_date >= spine.reporting_date then 'purchased_of_paid'
            when
                revenue.last_revenue_date between date_trunc('month', spine.reporting_date) - interval '2 month' and spine.reporting_date
                then 'purchased_2m'
            when
                revenue.last_revenue_date between date_trunc('month', spine.reporting_date) - interval '6 month' and spine.reporting_date
                then 'purchased_6m'
            else 'not_purchased'
        end as feature_metric_status,
        case
            when feature_metric_status in ('purchased_of_signed', 'purchased_of_paid', 'purchased_2m', 'purchased_6m') then 1
            else 0
        end as metric_value,
        feature_metric_status in ('purchased_of_signed', 'purchased_of_paid', 'purchased_2m', 'purchased_6m') as is_observed
    from spine
        left join order_forms as order_forms
            on
                spine.organization_id = order_forms.organization_id
                and spine.reporting_date >= order_forms.purchase_date
        left join revenue
            on
                spine.organization_id = revenue.organization_id
                and spine.reporting_date = revenue.reporting_date
        left join organization_product_eligibility as product_eligibility
            on
                spine.organization_id = product_eligibility.organization_id

    where metric_value = 1 or product_eligibility.organization_id is not null
),


final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id',
        'feature_name', 'metric_category']) }} as unique_key,
        *
    from joined
)

select *
from final

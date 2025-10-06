-- rpt_order_form_opportunity_product_country_monthly.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'order_forms',
    tags = ['daily']
) }}

-- ci

with of_line_items as (
    select * from {{ ref('rpt_order_form_line_items') }}
),

month_array as (
    select date as reporting_month
    from {{ ref('dim_date') }}
    where day = 1
),

monthly_spine as (
    select
        ma.reporting_month,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id',
            'opportunity_id', 'primary_product_code', 'product_code', 'product_name', 'country_name']) }}
            as unique_key,
        li.source,
        li.sync_status,
        li.organization_id,
        li.organization_name,
        li.opportunity_id,
        -- admin-only OFs will have multiple signed dates
        min(li.signed_at) as signed_at,
        li.primary_product_code,
        li.product_code,
        li.product_name,
        li.country_name,
        -- this will be at the line item level; next CTE will calculate at the grain (excluding reporting_month)
        min(li.committed_revenue_start_month) as committed_revenue_start_month,
        max(li.committed_revenue_end_month) as committed_revenue_end_month,
        li.quantity_type,
        li.is_recurring,
        -- extra month for max month will be used for aggregating net decrease, but does not have any committed revenue
        -- committed_revenue (recurring + one-time) will be calculated downstream
        {% for column in ["committed_monthly_recurring_revenue", "committed_one_time_revenue",
                        "committed_primary_recurring_quantity", "committed_quantity"] %}
            sum(
                case
                    when
                        li.committed_revenue_start_month <= ma.reporting_month
                        and li.committed_revenue_end_month >= ma.reporting_month then {{ column }}
                end
            ) as {{ column }}{% if not loop.last %},{% endif %}
        {% endfor %}
    from of_line_items as li
        left join month_array as ma
            on
                li.committed_revenue_start_month <= ma.reporting_month
                and li.committed_revenue_end_month + interval '1 month' >= ma.reporting_month
    where li.committed_revenue_start_month is not null
    group by all

    union all

    -- include the line items without committed_revenue_start_month so that the total committed revenue is matches the line items grain
    select
        null as reporting_month,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id',
            'opportunity_id', 'primary_product_code', 'product_code', 'product_name', 'country_name']) }}
            as unique_key,
        source,
        sync_status,
        organization_id,
        organization_name,
        opportunity_id,
        min(li.signed_at) as signed_at,
        primary_product_code,
        product_code,
        product_name,
        country_name,
        null as committed_revenue_start_month,
        null as committed_revenue_end_month,
        quantity_type,
        is_recurring,
        sum(committed_monthly_recurring_revenue) as committed_monthly_recurring_revenue,
        sum(committed_one_time_revenue) as committed_one_time_revenue,
        sum(committed_primary_recurring_quantity) as committed_primary_recurring_quantity,
        sum(committed_quantity) as committed_quantity
    from of_line_items as li
    where committed_revenue_start_month is null
    group by all
),

monthly_spine_calcs as (
    select
        * exclude (committed_monthly_recurring_revenue, committed_revenue_start_month, committed_revenue_end_month),
        committed_monthly_recurring_revenue as committed_recurring_revenue, -- alias to simplify naming, since it is already a monthly grain
        coalesce(committed_recurring_revenue, 0) + coalesce(committed_one_time_revenue, 0) as committed_revenue,

        -- for recurring products, the start/end month should based on the grain (excluding reporting_month)
        case
            when is_recurring
                then
                    min(committed_revenue_start_month)
                        over (partition by organization_id, opportunity_id, primary_product_code, product_code, country_name)
            else committed_revenue_start_month
        end as committed_revenue_start_month,

        case
            when is_recurring
                then
                    max(committed_revenue_end_month)
                        over
                        (partition by organization_id, opportunity_id, primary_product_code, product_code, country_name)
            else committed_revenue_end_month
        end as committed_revenue_end_month

    from monthly_spine
),

monthly_change as (
    -- calculate net change between current and previous month
    -- will be joined back into the spine; separated because this only applies to entries with a reporting_month
    select
        unique_key,
        {% for column in ["committed_recurring_revenue", "committed_one_time_revenue", "committed_revenue",
                        "committed_primary_recurring_quantity", "committed_quantity"] %}
            coalesce({{ column }}, 0)
            - coalesce(
                lag({{ column }}, 1)
                    over (
                        partition by organization_id, opportunity_id, primary_product_code, product_code, product_name, country_name
                        order by reporting_month asc
                    ),
                0
            )
                as net_change_in_{{ column }}{% if not loop.last %},{% endif %}
        {% endfor %}
    from monthly_spine_calcs
    where reporting_month is not null
),

final as (
    select
        s.*,
        c.* exclude (unique_key)
    from monthly_spine_calcs as s
        left join monthly_change as c
            on s.unique_key = c.unique_key
)

select *
from final

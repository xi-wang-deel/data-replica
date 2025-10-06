-- int_order_form_line_items.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = 'salesforce'
) }}

with opportunity_line_items as (
    select * from {{ ref('stg_salesforce_deel__opportunity_line_items' ) }}
),

product_details as (
    select
        {{ dbt_utils.generate_surrogate_key(['o.opportunity_id', 'ol.line_item_id']) }} as unique_key,
        o.*, -- at the moment this is at opp level but for reporting we can look at split on org level downstream
        ol.line_item_id,
        pr.product_code,
        pr.product_name as product_name_sfdc,
        coalesce(pcm.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        coalesce(pcm.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(pcm.is_recurring, false) as is_recurring,
        coalesce(pcm.is_primary_recurring, false) as is_primary_recurring,
        pcm.product_category_comp,
        pcm.is_product_sor,
        pcm.is_product_credit_eligible,
        pr.product_code in ('GP End of the Year Report') as is_annual_product,
        ol.cross_sell_eligibility as product_cross_sell_eligibility,
        case
            when lower(ol.cross_sell_eligibility) = 'existing'
                then 'existing_product'
            when pcm.product_category_comp = 'OTHER'
                then 'na'
            when lower(ol.cross_sell_eligibility) = 'cross-sell'
                then 'cross_sell'
        end as product_credit_type,

        ol.order_form_start_date as product_start_date,
        ol.order_form_end_date as product_end_date,
        coalesce(ol.order_form_duration, datediff(month, ol.order_form_start_date, ol.order_form_end_date) + 1) as product_duration, -- the +1 is needed due to the manual input of product start and end for renewals
        date_trunc(
            month,
            case
                when is_annual_product then date_from_parts(year(ol.order_form_start_date), 12, 1)
                else coalesce(ol.order_form_start_date, o.order_form_start_date)
            end
        ) as line_item_start_month,
        date_trunc(
            month, -- nulls here are a salesforce cleanliness issue - future state can we clean SF up to avoid this logic block?
            case
                when is_annual_product then line_item_start_month
                when ol.order_form_end_date is not null then dateadd('month', product_duration - 1, line_item_start_month)
                when ol.order_form_end_date is null and ol.order_form_start_date is not null then ol.order_form_start_date
                else o.order_form_start_date
            end
        ) as line_item_end_month,
        datediff(month, line_item_start_month, line_item_end_month) + 1 as calculated_duration,
        max(line_item_end_month) over (partition by o.opportunity_id, pr.product_code) as final_product_month, -- used for renewal calculations
        max(line_item_end_month) over (partition by o.opportunity_id) as final_line_item_month, -- used for run rate calculation

        ol.total_price as committed_revenue_usd,
        ol.line_item_quantity as committed_quantity

    from {{ ref('int_order_forms') }} as o

        left join opportunity_line_items as ol
            on o.opportunity_id = ol.opportunity_id

        left join {{ ref('stg_salesforce_deel__product_info' ) }} as pr
            on ol.product_id = pr.product_name_id

        left join {{ ref('stg_seeds_business_units_product_code_mapping') }} as pcm
            on pr.product_code = pcm.domain_product_name
),

final as (
    select
        *,

        -- committed revenue usd
        iff(is_recurring, committed_revenue_usd, 0) as committed_recurring_revenue_usd,
        iff(is_recurring, 0, committed_revenue_usd) as committed_one_time_revenue_usd,
        div0(committed_revenue_usd, calculated_duration) as committed_monthly_revenue_usd,
        iff(is_recurring, div0(committed_revenue_usd, calculated_duration), 0) as committed_monthly_recurring_revenue_usd,
        committed_monthly_recurring_revenue_usd * 12 as committed_annual_recurring_revenue_usd,

        -- run rate calculation
        case
            when is_annual_product = false and line_item_end_month = final_line_item_month then committed_monthly_revenue_usd
            when is_annual_product and datediff(month, line_item_start_month, final_line_item_month) < 12
                then committed_monthly_revenue_usd / 12
            else 0
        end as committed_monthly_run_rate_usd,
        committed_monthly_run_rate_usd * 12 as committed_annual_run_rate_usd,

        case
            when is_primary_recurring = true then 'primary_recurring'
            when is_recurring = true then 'secondary_recurring'
            else 'one-time'
        end as quantity_type,
        case when quantity_type = 'primary_recurring' then committed_quantity
        end as committed_primary_recurring_quantity

    from product_details
)

select * from final

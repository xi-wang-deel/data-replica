-- int_order_form_line_items.sql
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = 'salesforce'
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['o.opportunity_id', 'ol.line_item_id']) }} as unique_key,
        o.*, -- at the moment this is at opp level but for reporting we can look at split on org level downstream
        pr.product_code,
        pr.product_name as product_name_sfdc,
        pcm.primary_product_code,
        pcm.business_unit,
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
        ol.total_price,
        ol.order_form_start_date as product_start_date,
        ol.order_form_end_date as product_end_date,
        coalesce(ol.order_form_duration, datediff(month, ol.order_form_start_date, ol.order_form_end_date) + 1) as product_duration, -- the +1 is needed due to the manual input of product start and end for renewals  
        date_trunc(
            month,
            case
                when is_annual_product then date_from_parts(year(ol.order_form_start_date), 12, 1)
                else coalesce(ol.order_form_start_date, o.quote_start_date)
            end
        ) as line_item_start_month,
        date_trunc(
            month, -- nulls here are a salesforce cleanliness issue - future state can we clean SF up to avoid this logic block?
            case
                when is_annual_product then line_item_start_month
                when ol.order_form_end_date is not null then dateadd('month', product_duration - 1, line_item_start_month)
                when ol.order_form_end_date is null and ol.order_form_start_date is not null then ol.order_form_start_date
                else o.quote_start_date
            end
        ) as line_item_end_month,
        datediff(month, line_item_start_month, line_item_end_month) + 1 as calculated_duration,
        ol.total_price / nullifzero(ceil(calculated_duration)) as committed_usd,
        last_value(line_item_end_month) over (partition by o.opportunity_id, pr.product_code order by line_item_end_month desc) as final_month -- used for renewal calculations


    from {{ ref('int_order_forms') }} as o

        left join {{ ref('stg_salesforce_deel__opportunity_line_items' ) }} as ol
            on o.opportunity_id = ol.opportunity_id

        left join {{ ref('stg_salesforce_deel__product_info' ) }} as pr
            on ol.product_id = pr.product_name_id

        left join {{ ref('business_units_product_code_mapping') }} as pcm
            on pr.product_code = pcm.domain_product_name
)

select * from final

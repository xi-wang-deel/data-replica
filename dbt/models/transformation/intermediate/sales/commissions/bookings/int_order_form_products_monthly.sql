-- int_order_form_products_monthly
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = 'salesforce'
) }}

with dates as (select distinct date_trunc('month', date) as reporting_month from {{ ref('int_date') }}),

order_form_line_items as (select * from {{ ref('int_order_form_line_items') }}),

renewal_run_rate_working as (
    select
        opportunity_id,
        line_item_end_month,
        product_code,
        sum(committed_usd) as run_rate_revenue
    from order_form_line_items
    where
        is_renewed
        and line_item_end_month = final_month
    group by all
),

order_form_lines as (
    select
        ol.unique_key as line_unique_key,
        ol.opportunity_id,
        ol.account_id,
        ol.organization_ids_array,
        ol.organization_ids,
        ol.organization_id,
        ol.is_superseding,
        ol.is_sales_led_renewal,
        ol.original_opportunity_id,
        ol.prepaid_contract_ids,
        ol.quote_start_date,
        ol.product_credit_type,
        ol.product_start_date,
        ol.product_code,
        ol.product_name_sfdc,
        ol.primary_product_code,
        ol.business_unit,
        ol.committed_usd as current_committed_usd,
        null as past_committed_usd,
        rrw.run_rate_revenue,
        ol.calculated_duration,
        ol.line_item_start_month,
        ol.line_item_end_month
    from order_form_line_items as ol

        left join renewal_run_rate_working as rrw
            on
                ol.original_opportunity_id = rrw.opportunity_id
                and ol.product_code = rrw.product_code
),

aggregated_products as ( -- as we do a disinct in the superseded calcualtions, we need to aggregate the revenue here
    select
        opportunity_id,
        account_id,
        organization_ids_array,
        organization_ids,
        organization_id,
        is_superseding,
        is_superseded,
        is_sales_led_renewal,
        is_paid,
        original_opportunity_id,
        prepaid_contract_ids,
        quote_start_date,
        product_start_date,
        product_code,
        product_name_sfdc,
        primary_product_code,
        business_unit,
        calculated_duration,
        line_item_start_month,
        line_item_end_month,
        sum(committed_usd) as committed_usd_total
    from order_form_line_items
    group by all
),

supserseded as (
    select distinct
        null as line_unique_key,
        n.opportunity_id,
        n.account_id,
        n.organization_ids_array,
        n.organization_ids,
        n.organization_id,
        n.is_superseding,
        n.is_sales_led_renewal,
        n.original_opportunity_id,
        n.prepaid_contract_ids,
        o.quote_start_date,
        null as product_credit_type, -- making null here to avoid duplicating rows between 2 different credit types in the new data
        o.product_start_date,
        o.product_code,
        o.product_name_sfdc,
        o.primary_product_code,
        o.business_unit,
        0 as current_committed_usd,
        o.committed_usd_total as past_committed_usd,
        0 as run_rate_revenue,
        o.calculated_duration,
        o.line_item_start_month,
        o.line_item_end_month
    from aggregated_products as n

        inner join aggregated_products as o
            on
                n.original_opportunity_id = o.opportunity_id
                and n.is_superseding
                and o.is_paid
                and n.opportunity_id != n.original_opportunity_id
),

unioned as (
    select * from order_form_lines

    union all

    select * from supserseded
),

monthly_products as (
    select
        d.reporting_month,
        u.opportunity_id,
        u.account_id,
        u.organization_ids_array,
        u.organization_ids,
        u.organization_id,
        u.is_superseding,
        u.is_sales_led_renewal,
        u.original_opportunity_id,
        u.prepaid_contract_ids,
        u.quote_start_date,
        u.product_credit_type,
        u.product_code,
        u.product_name_sfdc,
        u.primary_product_code,
        u.business_unit,
        min(u.product_start_date) over (partition by u.opportunity_id, u.product_name_sfdc) as product_first_start_date,
        date_trunc(
            month,
            case
                when not u.is_superseding then least_ignore_nulls(u.quote_start_date, product_first_start_date)
                when u.product_credit_type = 'cross_sell' then product_first_start_date
                else least_ignore_nulls(u.quote_start_date, product_first_start_date)
            end
        ) as starting_rollup_month,
        datediff(month, starting_rollup_month, d.reporting_month) + 1 as product_month,
        ceil(product_month / 12) as product_year,
        coalesce(u.past_committed_usd, 0) as past_usd,
        coalesce(u.current_committed_usd, 0) as current_usd,
        coalesce(iff(product_year = 1, u.run_rate_revenue, 0), 0) as run_rate_usd -- run rate only used for year 1 

    from dates as d

        left join unioned as u
            on
                d.reporting_month >= u.line_item_start_month
                and d.reporting_month <= u.line_item_end_month
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'reporting_month', 'opportunity_id', 'prepaid_contract_ids','product_name_sfdc', 'starting_rollup_month', 'product_code']) }}
            as unique_key,
        reporting_month,
        opportunity_id,
        account_id,
        organization_ids_array,
        organization_ids,
        organization_id,
        is_superseding,
        is_sales_led_renewal,
        original_opportunity_id,
        prepaid_contract_ids,
        product_code,
        product_name_sfdc,
        primary_product_code,
        business_unit,
        starting_rollup_month,
        product_month,
        product_year,
        min(product_first_start_date) as product_first_start_date,
        max(product_credit_type) as product_credit_type,
        sum(past_usd) as total_past_usd,
        sum(current_usd) as total_current_usd,
        max(run_rate_usd) as total_run_rate_usd,
        total_current_usd
        - total_past_usd
        -- In the case of a renewal, the Run Rate discount should not exceed the total_current_usd
        - iff(total_run_rate_usd is not null, least_ignore_nulls(total_run_rate_usd, total_current_usd), 0)
            as total_incremental_usd
    from monthly_products
    group by all
)


select * from final

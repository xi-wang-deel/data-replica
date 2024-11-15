-- rpt_order_form_revenue_comparison_monthly

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'order_forms',
    unique_key = 'unique_key',
    tags = ['hourly']
) }}

with of_line_items_monthly as (
    select * exclude (unique_key)
    from {{ ref('rpt_order_form_opportunity_product_country_monthly') }}
),

of_primary_products_rollup as (
    -- granularity switched to primary product code
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id', 'primary_product_code']) }} as unique_key,
        reporting_month,
        organization_id,
        organization_name,
        primary_product_code,

        -- for loop for summations
        -- each column has two version (with different prefix): no prefix and net_change_in_
        {% for column in ["committed_recurring_revenue", "committed_one_time_revenue", "committed_revenue",
                        "committed_primary_recurring_quantity", "committed_quantity"] %}
            {% set columnloop = loop %}
        {% for prefix in ["", "net_change_in_"] %}
            sum({{ prefix ~ column }}) as {{ prefix ~ column }}{% if not (columnloop.last and loop.last) %},{% endif %}
        {% endfor %}
        {% endfor %}
    from of_line_items_monthly
    group by all
),

of_primary_products_monthly as (
    select
        *,

        -- window function on number of other primary product line items this month
        -- will be used downstream
        count(*) over (partition by reporting_month, organization_id) as count_primary_products_this_month
    from of_primary_products_rollup
),

/*=============================================REVENUE COMPARISON============================================*/
revenues_primary_products_monthly as (
    -- revenues per org and primary product
    select
        date_trunc(month, fr.revenue_date) as revenue_month,
        fr.organization_id,
        rs.primary_product_code,
        sum(fr.revenue_in_usd) as total_revenue,
        sum(case when rs.is_recurring then fr.revenue_in_usd end) as total_recurring_revenue
    from {{ ref('fact_revenues') }} as fr
        left join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on fr.revenue_stream_id = rs.revenue_stream_id
    where rs.primary_product_code is not null
    group by all
),

revenues_monthly as (
    -- revenues from primary product, but without the product grain
    -- used for OFs with missing revenues
    select
        revenue_month,
        organization_id,
        sum(total_revenue) as total_revenue,
        sum(total_recurring_revenue) as total_recurring_revenue
    from revenues_primary_products_monthly
    group by all
),

add_realized_metrics as (
    select
        ppm.*,
        ppm.primary_product_code != 'other' or (
            ppm.primary_product_code = 'missing_product'
            and ppm.count_primary_products_this_month = 1
        ) as has_revenue_comparison,

        -- two versions: committed revenue and committed recurring revenue
        -- failing lint; manual compiled below
        {# /*
        {% for prefix in ["", "recurring_"] %}
            case
                when has_revenue_comparison
                    then coalesce(rppm.total_{{ prefix }}revenue, missing_rm.total_{{ prefix }}revenue, 0)
            end as net_realized_{{ prefix }}commitment,
            least(ppm.committed_{{ prefix }}revenue, net_realized_{{ prefix }}commitment)
                as gross_realized_{{ prefix }}commitment,
            greatest(ppm.committed_{{ prefix }}revenue - net_realized_{{ prefix }}commitment, 0)
                as under_realized_{{ prefix }}commitment,
            greatest(net_realized_{{ prefix }}commitment - ppm.committed_{{ prefix }}revenue, 0)
                as over_realized_{{ prefix }}commitment,
            case when net_realized_{{ prefix }}commitment is null then ppm.committed_{{ prefix }}revenue end
                as {{ prefix }}committed_no_comparison
            {% if not loop.last %},{% endif %}
        {% endfor %}
        */ #}

        case when has_revenue_comparison then coalesce(rppm.total_revenue, missing_rm.total_revenue, 0) end as net_realized_commitment,
        least(ppm.committed_revenue, net_realized_commitment) as gross_realized_commitment,
        greatest(ppm.committed_revenue - net_realized_commitment, 0) as under_realized_commitment,
        greatest(net_realized_commitment - ppm.committed_revenue, 0) as over_realized_commitment,
        case when net_realized_commitment is null then ppm.committed_revenue end as committed_no_comparison,

        case when has_revenue_comparison then coalesce(rppm.total_recurring_revenue, missing_rm.total_recurring_revenue, 0) end
            as net_realized_recurring_commitment,
        least(ppm.committed_recurring_revenue, net_realized_recurring_commitment) as gross_realized_recurring_commitment,
        greatest(ppm.committed_recurring_revenue - net_realized_recurring_commitment, 0) as under_realized_recurring_commitment,
        greatest(net_realized_recurring_commitment - ppm.committed_recurring_revenue, 0) as over_realized_recurring_commitment,
        case when net_realized_recurring_commitment is null then ppm.committed_recurring_revenue end as recurring_committed_no_comparison

    from of_primary_products_monthly as ppm
        left join revenues_primary_products_monthly as rppm
            on
                ppm.reporting_month = rppm.revenue_month
                and ppm.organization_id = rppm.organization_id
                and ppm.primary_product_code = rppm.primary_product_code
        left join revenues_monthly as missing_rm
            on
                -- only join to missing_product if the org has no other primary products that month
                ppm.reporting_month = missing_rm.revenue_month
                and ppm.organization_id = missing_rm.organization_id
                and ppm.primary_product_code = 'missing_product'
                and ppm.count_primary_products_this_month = 1
    group by all
),

/*============================ ASSIGNING OPPORTUNITY ID AND TIME TO REALIZED METRICS ============================*/

add_opportunity_id as (
    -- logic for picking singular Opportunity ID for each month:
    --   from the Opportunities with 1 or more active line items in that month for that specific primary product,
    --   choose the Opportunity with the maximum signed_at.
    select
        rm.*,
        count(distinct lim.opportunity_id) as number_opportunities,
        number_opportunities > 1 as has_multiple_opportunities,
        max_by(lim.opportunity_id, concat(lim.signed_at::string, lim.opportunity_id)) as opportunity_id,
        listagg(distinct lim.opportunity_id, ',') as list_opportunity_ids
    from add_realized_metrics as rm
        left join of_line_items_monthly as lim
            on
                rm.organization_id = lim.organization_id
                and rm.primary_product_code = lim.primary_product_code
                and rm.reporting_month = lim.reporting_month
    group by all
),

cte_start_month as (
    -- for each opportunity id and primary product, calculate it's committed start month
    -- this is not always the first month the opportunity_id appears
    -- only calculate when opportunity_id is not null, and exclude certain product codes
    select
        aoi.reporting_month,
        aoi.organization_id,
        aoi.primary_product_code,
        aoi.opportunity_id,
        aoi.net_realized_commitment,

        min(lim.reporting_month) as opportunity_product_committed_start_month,
        aoi.opportunity_id is not null
        and aoi.reporting_month = opportunity_product_committed_start_month as is_opportunity_product_committed_start_month

    from add_opportunity_id as aoi
        left join of_line_items_monthly as lim
            on
                aoi.opportunity_id = lim.opportunity_id
                and aoi.primary_product_code = lim.primary_product_code
    where
        aoi.opportunity_id is not null
        and aoi.primary_product_code not in ('dhr', 'other')
    group by all
),

cte_first_realized_month as (
    -- helper column for calculating first realized month in next cte
    -- gets the min realized_commitment on/after this reporting month for the organization and product
    select
        *,
        min(case when net_realized_commitment > 0 then reporting_month end)
            over (partition by organization_id, primary_product_code order by reporting_month rows between current row and unbounded following)
            as min_realized_month
    from cte_start_month
),

cte_first_realized_metrics as (
    select
        *,

        -- need the min_realized_month for the opportunity and product
        min(min_realized_month)
            over (partition by opportunity_id, primary_product_code order by reporting_month)
            as first_realized_month,
        opportunity_id is not null and first_realized_month is not null as had_first_realized_month,

        datediff(month, opportunity_product_committed_start_month, first_realized_month) as months_to_realized,
        months_to_realized = 0 as is_realized_in_committed_start_month,
        months_to_realized <= 1 as is_realized_in_committed_start_month_or_next_month,

        case when reporting_month <= current_date then datediff(month, opportunity_product_committed_start_month, current_date) end
            as months_since_committed_start_month
    from cte_first_realized_month
),

add_opportunity_metrics as (
    select
        aoi.*,
        frm.opportunity_product_committed_start_month,
        frm.is_opportunity_product_committed_start_month,
        frm.first_realized_month,
        frm.had_first_realized_month,
        frm.months_to_realized,
        frm.is_realized_in_committed_start_month,
        frm.is_realized_in_committed_start_month_or_next_month,
        frm.months_since_committed_start_month
    from add_opportunity_id as aoi
        left join cte_first_realized_metrics as frm
            on
                aoi.reporting_month = frm.reporting_month
                and aoi.organization_id = frm.organization_id
                and aoi.primary_product_code = frm.primary_product_code
),

/*===================================== ACTIVATABLE MONTHLY RECURRING REVENUE =====================================*/

cte_activatable_recurring_revenue as (
    -- for the committed recurring revenue in each month, what amount is activatable
    select
        m.unique_key,
        -- in historical months, we need to compare with actuals
        -- for future months, we use the latest month of actuals
        case
            when m.reporting_month < date_trunc(month, current_date) then m.reporting_month
            else date_trunc(month, current_date) - interval '1 month'
        end as activated_comparison_month,
        coalesce(rppm.total_recurring_revenue, missing_rm.total_recurring_revenue, 0) as activated_recurring_revenue_estimate,
        greatest_ignore_nulls(0, m.committed_recurring_revenue - activated_recurring_revenue_estimate)
            as activatable_recurring_revenue

    from add_opportunity_metrics as m
        left join revenues_primary_products_monthly as rppm
            on
                activated_comparison_month = rppm.revenue_month
                and m.organization_id = rppm.organization_id
                and m.primary_product_code = rppm.primary_product_code
        left join revenues_monthly as missing_rm
            on
            -- only join to missing_product if the org has no other primary products that month
                activated_comparison_month = missing_rm.revenue_month
                and m.organization_id = missing_rm.organization_id
                and m.primary_product_code = 'missing_product'
                and m.count_primary_products_this_month = 1

    -- only for products that have a valid revenue comparison
    where m.has_revenue_comparison = true
),

final as (
    select
        aom.*,
        a.activated_comparison_month,
        a.activated_recurring_revenue_estimate,
        a.activatable_recurring_revenue
    from add_opportunity_metrics as aom
        left join cte_activatable_recurring_revenue as a
            on aom.unique_key = a.unique_key
)

select *
from final

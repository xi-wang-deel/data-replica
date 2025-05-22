-- rpt_order_form_revenue_comparison_monthly

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'order_forms',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

with of_line_items_monthly as (
    select * exclude (unique_key)
    from {{ ref('rpt_order_form_opportunity_product_country_monthly') }}
),

dbc_usage as (
    select
        unique_key,
        paid_month,
        primary_product_code,
        organization_id,
        organization_name,
        sum(consumed_dbc_credits) as consumed_dbc_credits
    from {{ ref('rpt_order_form_dbc_usage') }}
    group by all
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
        count(*) over (partition by reporting_month, organization_id) as count_primary_products_this_month,

        -- if this month only has an Admin-only OF that has no product allocations
        (
            primary_product_code = 'missing_product'
            and count_primary_products_this_month = 1
        ) as has_missing_product_only

    from of_primary_products_rollup
),

/*=============================================REVENUE COMPARISON============================================*/
revenues_primary_products_monthly as (
    -- revenues per org and primary product
    select
        date_trunc(month, fr.revenue_date) as reporting_month,
        fr.organization_id::int as organization_id,
        o.name as organization_name,
        rs.primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'fr.organization_id::int', 'rs.primary_product_code']) }} as unique_key,
        coalesce(sum(fr.revenue_in_usd), 0) as actual_revenue,
        coalesce(sum(case when rs.is_recurring then fr.revenue_in_usd end), 0)
            as actual_recurring_revenue,
        coalesce(sum(case when rs.new_revenue_stream rlike '.*Unrealized Commitment Fee$' then fr.revenue_in_usd end), 0)
            as unrealized_commitment_fee,
        actual_recurring_revenue - unrealized_commitment_fee as actual_recurring_revenue_excluding_unrealized_commitment_fee
    from {{ ref('fact_revenues') }} as fr
        left join {{ ref('dim_revenue_stream') }} as rs
            on fr.revenue_stream_id = rs.revenue_stream_id
        left join {{ ref('dim_organization') }} as o
            on fr.organization_id = o.organization_id
    where
        rs.primary_product_code is not null
        and fr.organization_id is not null
    group by all
),

revenues_monthly as (
    -- revenues from primary product, but without the product grain
    -- used for OFs with missing revenues
    select
        reporting_month,
        organization_id,
        organization_name,
        sum(actual_revenue) as actual_revenue,
        sum(actual_recurring_revenue) as actual_recurring_revenue,
        sum(unrealized_commitment_fee) as unrealized_commitment_fee,
        sum(actual_recurring_revenue_excluding_unrealized_commitment_fee) as actual_recurring_revenue_excluding_unrealized_commitment_fee
    from revenues_primary_products_monthly
    group by all
),

months_and_products as (
    select
        unique_key,
        reporting_month,
        organization_id,
        organization_name,
        primary_product_code,
        has_missing_product_only
    from of_primary_products_monthly

    union all

    -- join primary products with revenue that isn't committed
    select
        unique_key,
        reporting_month,
        organization_id,
        organization_name,
        primary_product_code,
        false as has_missing_product_only
    from revenues_primary_products_monthly as rppm
    where not exists (
        select 1 from of_primary_products_monthly as oppm
        where
            oppm.reporting_month = rppm.reporting_month
            and oppm.organization_id = rppm.organization_id
            and oppm.organization_name = rppm.organization_name
            -- if the primary product is already committed, exclude since it's in the above query
            -- if the only OF is missing_product, then exclude since we want the revenue comparison with the product grain
            and (
                oppm.primary_product_code = rppm.primary_product_code
                or oppm.has_missing_product_only
            )
    )


),

add_revenue_metrics as (
    select
        mp.*,

        -- change the default values for committed revenues to 0 (instead of null)
        -- each column has two version (with different prefix): no prefix and net_change_in_
        {% for column in ["committed_recurring_revenue", "committed_one_time_revenue", "committed_revenue",
                        "committed_primary_recurring_quantity", "committed_quantity"] %}
            {% set columnloop = loop %}
            {% for prefix in ["", "net_change_in_"] %}
                coalesce(ppm.{{ prefix ~ column }}, 0) as {{ prefix ~ column }},
            {% endfor %}
        {% endfor %}

        coalesce(ppm.count_primary_products_this_month, 0) as count_primary_products_this_month,

        coalesce(rppm.actual_revenue, missing_rm.actual_revenue, 0) as actual_revenue,
        coalesce(rppm.actual_recurring_revenue, missing_rm.actual_recurring_revenue, 0) as actual_recurring_revenue,
        coalesce(rppm.unrealized_commitment_fee, missing_rm.unrealized_commitment_fee, 0) as unrealized_commitment_fee

    from months_and_products as mp
        left join of_primary_products_monthly as ppm
            on mp.unique_key = ppm.unique_key
        left join revenues_primary_products_monthly as rppm
            on mp.unique_key = rppm.unique_key
        left join revenues_monthly as missing_rm
            on
                -- only join to missing_product if the org has no other primary products that month
                mp.reporting_month = missing_rm.reporting_month
                and mp.organization_id = missing_rm.organization_id
                and mp.has_missing_product_only
    group by all
),


add_realized_metrics as (
    select
        *,

        committed_revenue > 0
        and (
            primary_product_code not in ('other', 'missing_product')
            or (primary_product_code = 'missing_product' and has_missing_product_only)
        ) as has_revenue_comparison,

        -- two versions: committed revenue and committed recurring revenue
        {% for prefix in ["", "recurring_"] %}
            case
                when has_revenue_comparison
                    then actual_{{ prefix }}revenue
            end as net_realized_{{ prefix }}commitment,
            least(committed_{{ prefix }}revenue, net_realized_{{ prefix }}commitment)
                as gross_realized_{{ prefix }}commitment,
            greatest(committed_{{ prefix }}revenue - net_realized_{{ prefix }}commitment, 0)
                as under_realized_{{ prefix }}commitment,
            greatest(net_realized_{{ prefix }}commitment - committed_{{ prefix }}revenue, 0)
                as over_realized_{{ prefix }}commitment,
            case when net_realized_{{ prefix }}commitment is null then committed_{{ prefix }}revenue end
                as {{ prefix }}committed_no_comparison{% if not loop.last %},{% endif %}
        {% endfor %}

    from add_revenue_metrics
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
        coalesce(
            rppm.actual_recurring_revenue_excluding_unrealized_commitment_fee,
            missing_rm.actual_recurring_revenue_excluding_unrealized_commitment_fee,
            0
        ) as net_activated_recurring_revenue_estimate,
        least(m.committed_recurring_revenue, net_activated_recurring_revenue_estimate) as gross_activated_recurring_revenue_estimate,
        coalesce(m.committed_recurring_revenue - gross_activated_recurring_revenue_estimate, 0)
            as activatable_recurring_revenue

    from add_opportunity_metrics as m
        left join revenues_primary_products_monthly as rppm
            on
                activated_comparison_month = rppm.reporting_month
                and m.organization_id = rppm.organization_id
                and m.primary_product_code = rppm.primary_product_code
        left join revenues_monthly as missing_rm
            on
            -- only join to missing_product if the org has no other primary products that month
                activated_comparison_month = missing_rm.reporting_month
                and m.organization_id = missing_rm.organization_id
                and m.primary_product_code = 'missing_product'
                and m.count_primary_products_this_month = 1

    -- only for products that have a valid revenue comparison
    where m.has_revenue_comparison = true
),

final as (
    select
        coalesce(aom.unique_key, dbc.unique_key) as unique_key,
        coalesce(aom.reporting_month, dbc.paid_month) as reporting_month,
        coalesce(aom.organization_id, dbc.organization_id) as organization_id,
        coalesce(aom.organization_name, dbc.organization_name) as organization_name,
        coalesce(aom.primary_product_code, dbc.primary_product_code) as primary_product_code,
        coalesce(aom.has_missing_product_only, 0) as has_missing_product_only,
        coalesce(aom.committed_recurring_revenue, 0) as committed_recurring_revenue,
        coalesce(aom.net_change_in_committed_recurring_revenue, 0) as net_change_in_committed_recurring_revenue,
        coalesce(aom.committed_one_time_revenue, 0) as committed_one_time_revenue,
        coalesce(aom.net_change_in_committed_one_time_revenue, 0) as net_change_in_committed_one_time_revenue,
        coalesce(aom.committed_revenue, 0) as committed_revenue,
        coalesce(aom.net_change_in_committed_revenue, 0) as net_change_in_committed_revenue,
        coalesce(aom.committed_primary_recurring_quantity, 0) as committed_primary_recurring_quantity,
        coalesce(aom.net_change_in_committed_primary_recurring_quantity, 0) as net_change_in_committed_primary_recurring_quantity,
        coalesce(aom.committed_quantity, 0) as committed_quantity,
        coalesce(aom.net_change_in_committed_quantity, 0) as net_change_in_committed_quantity,
        coalesce(aom.count_primary_products_this_month, 0) as count_primary_products_this_month,
        coalesce(aom.actual_revenue, 0) as actual_revenue,
        coalesce(aom.actual_recurring_revenue, 0) as actual_recurring_revenue,
        coalesce(aom.unrealized_commitment_fee, 0) as unrealized_commitment_fee,
        aom.has_revenue_comparison,
        coalesce(aom.net_realized_commitment, 0) as net_realized_commitment,
        coalesce(aom.gross_realized_commitment, 0) as gross_realized_commitment,
        coalesce(aom.under_realized_commitment, 0) as under_realized_commitment,
        coalesce(aom.over_realized_commitment, 0) as over_realized_commitment,
        coalesce(aom.committed_no_comparison, 0) as committed_no_comparison,
        coalesce(aom.net_realized_recurring_commitment, 0) as net_realized_recurring_commitment,
        coalesce(aom.gross_realized_recurring_commitment, 0) as gross_realized_recurring_commitment,
        coalesce(aom.under_realized_recurring_commitment, 0) as under_realized_recurring_commitment,
        coalesce(aom.over_realized_recurring_commitment, 0) as over_realized_recurring_commitment,
        coalesce(aom.recurring_committed_no_comparison, 0) as recurring_committed_no_comparison,
        coalesce(dbc.consumed_dbc_credits, 0) as consumed_dbc_credits,
        coalesce(aom.number_opportunities, 0) as number_opportunities,
        aom.has_multiple_opportunities,
        aom.opportunity_id,
        aom.list_opportunity_ids,
        aom.opportunity_product_committed_start_month,
        aom.is_opportunity_product_committed_start_month,
        aom.first_realized_month,
        aom.had_first_realized_month,
        aom.months_to_realized,
        aom.is_realized_in_committed_start_month,
        aom.is_realized_in_committed_start_month_or_next_month,
        aom.months_since_committed_start_month,
        a.activated_comparison_month,
        coalesce(a.net_activated_recurring_revenue_estimate, 0) as net_activated_recurring_revenue_estimate,
        coalesce(a.gross_activated_recurring_revenue_estimate, 0) as gross_activated_recurring_revenue_estimate,
        coalesce(a.activatable_recurring_revenue, 0) as activatable_recurring_revenue
    from add_opportunity_metrics as aom
        left join cte_activatable_recurring_revenue as a
            on aom.unique_key = a.unique_key
        -- we need a full join because we don't have "others" data points in many cases, so left join wouldn't work
        full join dbc_usage as dbc
            on
                aom.reporting_month = dbc.paid_month
                and aom.organization_id = dbc.organization_id
                and aom.primary_product_code = dbc.primary_product_code
)

select *
from final
-- pipeline_error
qualify row_number() over (partition by unique_key order by reporting_month asc) = 1

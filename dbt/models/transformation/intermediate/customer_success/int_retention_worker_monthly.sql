-- int_retention_worker_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

{% set activity_type = ["new_business", "flat", "upgrade", "downgrade", "at_risk", "return", "churn", "win_back"] %}

{% set product_list = {
    'dhr' : 0,
    'ic' : 1,
    'shd' : 2,
    'eor' : 3,
    'peo' : 4,
    'usp' : 5,
    'gp' : 6
} %}

/*
 * Applying a product weight to establish a downgrade/upgrade logic,
 * where moving from lower to higher numbers signals an upgrade, and higher to lower signals a downgrade.
 * In cases of multiple products per worker in a month, use the maximum value, e.g., if shd = 2 and eor = 3, the result will be eor.
 */

with revenue_agg as ( -- group by month and list key revenue KPIs at worker level
    select
        reporting_month,
        organization_id,
        hris_profile_id,
        max(
            case
                {% for key, value in product_list.items() %}
                    when primary_product_code = '{{ key }}' then '{{ value }}'
                {% endfor %}
            end
        ) as product_weight,
        nullif(sum(revenue_usd), 0) as revenue_usd,
        nullif(sum(saas_revenue_usd), 0) as saas_revenue_usd,
        coalesce(sum(contracts_generating_saas_revenue), 0) as num_of_contracts
    from {{ ref('int_worker_product_monthly') }}
    where hris_profile_id != 'no_worker_attributed'
    group by all
),

/*
 * Date spine needs to be rebuilt in retention model
 * In upstream worker monthly model the spine ends last worker contract is deactivated
 * But for retention we need to carry 2 extra months due to churn definiton os 2 months no SaaS
 */

date_spine as ( -- import month values for date spine
    select distinct first_day_of_month as reporting_month
    from {{ ref('int_date') }}
    where date <= current_date()

),

revenue_ranges as ( -- get start and end dates
    select
        organization_id,
        hris_profile_id,
        min(reporting_month) as start_date_saas_rev,
        max(reporting_month) as end_date_saas_rev
    from revenue_agg
    where saas_revenue_usd is not null
    group by all
),

revenue_org_worker_date_spine as ( -- create spine using start and end dates for each org-worker
    select
        d.reporting_month,
        ror.start_date_saas_rev,
        ror.end_date_saas_rev,
        ror.organization_id,
        ror.hris_profile_id
    from
        date_spine as d
        inner join revenue_ranges as ror
            on d.reporting_month between ror.start_date_saas_rev and ror.end_date_saas_rev + interval '2 month'
),

revenue_base as ( -- combine date spine and key revenue metrics at org-worker level
    select
        {{ dbt_utils.generate_surrogate_key(['rods.reporting_month', 'rods.organization_id', 'rods.hris_profile_id']) }} as unique_key,
        rods.reporting_month,
        rods.start_date_saas_rev,
        rods.end_date_saas_rev,
        rods.organization_id,
        rods.hris_profile_id,
        rmd.product_weight,
        rmd.revenue_usd,
        rmd.saas_revenue_usd,
        rmd.num_of_contracts
    from
        revenue_org_worker_date_spine as rods
        left join revenue_agg as rmd
            on
                rods.reporting_month = rmd.reporting_month
                and rods.organization_id = rmd.organization_id
                and rods.hris_profile_id = rmd.hris_profile_id
),

activity_base_with_lag as ( -- create support fields for revenue and product activity
    select
        * exclude (product_weight),
        sum(saas_revenue_usd)
            over (
                partition by organization_id, hris_profile_id order by reporting_month asc rows between unbounded preceding and 1 preceding
            )
        is not null as had_saas_revenue_usd, -- indicating whether the org had saas revenue prior to the analyzed month
        lag(saas_revenue_usd, 1)
            over (partition by organization_id, hris_profile_id order by reporting_month asc)
            as prev_saas_revenue_usd_1mth, -- the amount of saas revenue per org-worker 1 month ago
        lag(saas_revenue_usd, 2)
            over (partition by organization_id, hris_profile_id order by reporting_month asc)
            as prev_saas_revenue_usd_2mth, -- the amount of saas revenue per org-worker 2 months ago
        reporting_month = date_trunc('month', current_date) as is_current_month,
        (saas_revenue_usd is not null) as has_saas_revenue_usd, -- the org-worker has saas revenue in the analyzed month
        (prev_saas_revenue_usd_1mth is not null) as has_prev_saas_revenue_usd_1mth, -- the org-worker has saas revenue 1 month ago
        (prev_saas_revenue_usd_2mth is not null) as has_prev_saas_revenue_usd_2mth, -- the org-worker has saas revenue 2 months ago
        last_value(product_weight ignore nulls) over (partition by organization_id, hris_profile_id order by reporting_month asc rows between unbounded preceding and current row) as product_weight -- fill in with the last not null value to determine the product at the time of churn
    from revenue_base
),

activity_status as ( -- create the revenue and product activity org-worker status
    select
        *,
        lag(product_weight, 1)
            over (partition by organization_id, hris_profile_id order by reporting_month asc)
            as prev_product_weight_1mth,

        case
            when had_saas_revenue_usd = false and has_saas_revenue_usd = true then 'new_business' -- first saas revenue for this org-worker
            when has_saas_revenue_usd = false and has_prev_saas_revenue_usd_1mth = true then 'at_risk' -- first month without revenue for this org-worker
            when has_saas_revenue_usd = false and has_prev_saas_revenue_usd_1mth = false and has_prev_saas_revenue_usd_2mth = true and is_current_month = true then 'at_risk' -- do not mark as churn yet until the month is not over
            when has_saas_revenue_usd = false and has_prev_saas_revenue_usd_1mth = false and has_prev_saas_revenue_usd_2mth = true then 'churn' -- second month without revenue for this org-worker
            when has_saas_revenue_usd = false and has_prev_saas_revenue_usd_1mth = false and has_prev_saas_revenue_usd_2mth = false then 'churned' -- more than 2 months without revenue for this org-worker
            when saas_revenue_usd = prev_saas_revenue_usd_1mth then 'flat' -- no change in the amount of revenue from prev month for this org-worker
            when saas_revenue_usd > prev_saas_revenue_usd_1mth then 'price_up' -- higher revenue than prev month for this org-worker
            when saas_revenue_usd < prev_saas_revenue_usd_1mth then 'price_down' -- lower revenue than prev month for this org-worker
            when has_saas_revenue_usd = true and has_prev_saas_revenue_usd_1mth = false and has_prev_saas_revenue_usd_2mth = false then 'win_back' -- the organization returns after being churned for that org-worker
            when has_saas_revenue_usd = true and has_prev_saas_revenue_usd_1mth = false and has_prev_saas_revenue_usd_2mth = true then 'return' -- the organization returns from 'at risk' for that org-worker
        end as saas_revenue_activity_type,

        case
            when saas_revenue_activity_type in ('new_business', 'at_risk', 'churn', 'churned', 'win_back', 'return') then saas_revenue_activity_type
            when product_weight = prev_product_weight_1mth then 'flat'
            when product_weight > prev_product_weight_1mth then 'upgrade'
            when product_weight < prev_product_weight_1mth then 'downgrade'
        end as product_activity_type
    from activity_base_with_lag

),

enriched_worker_org as ( -- map product weight to product codes
    select
        *,

        case
            {% for key, value in product_list.items() %}
                when product_weight = '{{ value }}' then '{{ key }}'
            {% endfor %}
        end as primary_product_code,
        case
            {% for key, value in product_list.items() %}
                when prev_product_weight_1mth = '{{ value }}' then '{{ key }}'
            {% endfor %}
        end as prev_primary_product_code_1mth,

        abs(coalesce(saas_revenue_usd, 0) - coalesce(prev_saas_revenue_usd_1mth, prev_saas_revenue_usd_2mth, 0)) as saas_rev_diff,

        saas_revenue_activity_type = 'churn' as is_churning_end_of_month, -- churning at the end of the analyzed month
        saas_revenue_activity_type in ('churn', 'churned') as is_churned_end_of_month, -- churned at the end of the month
        saas_revenue_activity_type not in ('new_business', 'churned', 'win_back') as is_active_start_of_month,  -- active at the start of the month
        saas_revenue_activity_type not in ('churned', 'churn') as is_active_end_of_month  -- active at the end of the month
    from activity_status

),

final as (
    select
        -- IDs
        unique_key,
        organization_id,
        hris_profile_id,

        -- Dates
        reporting_month,

        -- Strings
        saas_revenue_activity_type,
        product_activity_type,
        primary_product_code,
        prev_primary_product_code_1mth,

        -- Booleans
        is_churning_end_of_month,
        is_churned_end_of_month,
        is_active_start_of_month,
        is_active_end_of_month,

        -- Numerics
        -- Product Activity Type
        iff(is_active_start_of_month, 1, 0) as workers_active_start_of_month,
        {% for type in activity_type %}

            iff(product_activity_type = '{{ type }}', 1, 0) as workers_{{ type }}_mom,

            {% if not loop.last %} {% endif %}
        {% endfor %}
        iff(
            saas_revenue_activity_type not in ('new_business', 'win_back', 'price_up'),
            1,
            0
        ) as workers_expected_mom,
        iff(
            saas_revenue_activity_type not in ('new_business', 'win_back', 'price_up', 'churn', 'churned', 'return'),
            1,
            0
        ) as workers_retained_mom,
        -- MRR
        iff(
            saas_revenue_activity_type in ('new_business', 'win_back', 'price_up'),
            0,
            coalesce(prev_saas_revenue_usd_1mth, prev_saas_revenue_usd_2mth, 0)
        ) as mrr_expected_mom,
        iff(
            saas_revenue_activity_type in ('new_business', 'win_back', 'price_up', 'churn', 'churned', 'return'),
            0,
            coalesce(prev_saas_revenue_usd_1mth, prev_saas_revenue_usd_2mth, 0)
        ) as mrr_retained_mom,
        iff(saas_revenue_activity_type = 'new_business', saas_rev_diff, 0) as mrr_new_mom,
        iff(saas_revenue_activity_type = 'price_up', saas_rev_diff, 0) as mrr_expanded_mom,
        iff(saas_revenue_activity_type = 'price_down', saas_rev_diff, 0) as mrr_contracted_mom,
        iff(saas_revenue_activity_type = 'at_risk', saas_rev_diff, 0) as mrr_at_risk_mom,
        iff(saas_revenue_activity_type = 'return', saas_revenue_usd, 0) as mrr_returned_mom,
        iff(saas_revenue_activity_type = 'win_back', saas_rev_diff, 0) as mrr_won_back_mom,
        iff(saas_revenue_activity_type = 'churn', saas_rev_diff, 0) as mrr_churned_mom,

        -- Various
        revenue_usd,
        saas_revenue_usd,
        num_of_contracts
    from enriched_worker_org

)

select * from final

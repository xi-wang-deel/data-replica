-- int_organization_revenues_monthly.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    unique_key = 'organization_revenues_monthly_id',
    tags = ['hourly']
) }}

-- At the top of this file, please set the revenue categories to include
-- Submit these values as a pairing (Business facing category, backend column naming)
-- These values will be looped through and used to create dedicated Revenue and MRR fields

-- NOTE: this section should mirror int_contract_revenues_monthly
-- NOTE: this section will only update revenue fields, not MRR fields
{% set revenue_categories = [
    ('EOR', 'eor'),
    ('Contractor fees', 'contractor'),
    ('Deel shield', 'shield'),
    ('Global payroll', 'gp'),
    ('PEO Revenues', 'peo')
] %}

with monthly_org_base as ( -- aggregate contract table for main data points
    select
        month_date,
        organization_id,
        -- ARR
        sum(arr_in_usd) as arr_in_usd,
        sum(saas_arr_in_usd) as saas_arr_in_usd,
        sum(non_saas_arr_in_usd) as non_saas_arr_in_usd,
        -- MRR
        sum(mrr_in_usd) as mrr_in_usd,
        sum(saas_mrr_in_usd) as saas_mrr_in_usd,
        sum(non_saas_mrr_in_usd) as non_saas_mrr_in_usd,
        -- MRR per contract type
        sum(eor_mrr_in_usd) as eor_mrr_in_usd,
        sum(milestone_mrr_in_usd) as milestone_mrr_in_usd,
        sum(fixed_mrr_in_usd) as fixed_mrr_in_usd,
        sum(payg_mrr_in_usd) as payg_mrr_in_usd,
        sum(shield_mrr_in_usd) as shield_mrr_in_usd,
        sum(other_mrr_in_usd) as other_mrr_in_usd,
        -- Revenue
        sum(revenue_in_usd) as revenue_in_usd,
        sum(saas_revenue_in_usd) as saas_revenue_in_usd,
        sum(non_saas_revenue_in_usd) as non_saas_revenue_in_usd,
        -- Revenue per category
        -- This section will use a loop to create a Revenue column per category specified
        {% for revenue_category in revenue_categories %}
            sum({{ revenue_category.1 }}_revenue_in_usd) as {{ revenue_category.1 }}_revenue_in_usd,
        {% endfor %}
        sum(other_revenue_in_usd) as other_revenue_in_usd,
        --Revenue previous
        sum(previous_revenue_in_usd) as previous_revenue_in_usd,
        sum(previous_saas_revenue_in_usd) as previous_saas_revenue_in_usd
    from {{ ref('int_contract_revenues_monthly') }}
    group by 1, 2
),

max_month_per_org as ( -- get latest month per organization
    select
        organization_id,
        max(month_date) as max_month_date
    from monthly_org_base
    group by 1
),

final as ( -- join aggregated table with match date for flagging -- recalc running total per org
    select
        {{ dbt_utils.generate_surrogate_key(['mob.month_date', 'mob.organization_id']) }} as organization_revenues_monthly_id,
        mob.month_date,
        mob.organization_id,
        mob.month_date = mmpo.max_month_date as is_latest_month,
        --ARR
        mob.arr_in_usd,
        mob.saas_arr_in_usd,
        mob.non_saas_arr_in_usd,
        --MRR
        mob.mrr_in_usd,
        mob.saas_mrr_in_usd,
        mob.non_saas_mrr_in_usd,
        -- MRR per segment - this NEEDS to be remodeled - Todo: Growth Vertical to update MRR definitions and align with this model - category vs contract type
        mob.eor_mrr_in_usd,
        mob.milestone_mrr_in_usd,
        mob.fixed_mrr_in_usd,
        mob.payg_mrr_in_usd,
        mob.shield_mrr_in_usd,
        mob.other_mrr_in_usd,
        --Revenue
        mob.revenue_in_usd,
        mob.saas_revenue_in_usd,
        mob.non_saas_revenue_in_usd,
        --Revenue per category
        -- use loop for all categories
        {% for revenue_category in revenue_categories %}
            mob.{{ revenue_category.1 }}_revenue_in_usd,
        {% endfor %}
        mob.other_revenue_in_usd,
        -- comparisons for monthly pct change - utilize rounded values to 2 decimals
        mob.previous_revenue_in_usd,
        mob.previous_saas_revenue_in_usd,
        round(
            coalesce(coalesce(round(mob.saas_revenue_in_usd, 2), 0) - round(mob.previous_saas_revenue_in_usd, 2), 0)
            / nullif(round(mob.previous_saas_revenue_in_usd, 2), 0),
            2
        ) as latest_saas_revenue_change,
        round(
            coalesce(coalesce(round(mob.revenue_in_usd, 2), 0) - round(mob.previous_revenue_in_usd, 2), 0)
            / nullif(round(mob.previous_revenue_in_usd, 2), 0),
            2
        ) as latest_revenue_change,
        -- running sum revenues
        sum(coalesce(mob.revenue_in_usd, 0)) over (partition by mob.organization_id order by mob.month_date) as total_revenue_in_usd,
        sum(coalesce(mob.saas_revenue_in_usd, 0)) over (partition by mob.organization_id order by mob.month_date) as total_saas_revenue_in_usd,
        -- use loop for all categories
        {% for revenue_category in revenue_categories %}
            sum(coalesce(mob.{{ revenue_category.1 }}_revenue_in_usd, 0))
                over (partition by mob.organization_id order by mob.month_date)
                as total_{{ revenue_category.1 }}_revenue_in_usd,
        {% endfor %}
        sum(coalesce(mob.other_revenue_in_usd, 0)) over (partition by mob.organization_id order by mob.month_date) as total_other_revenue_in_usd
    from monthly_org_base as mob
        left join max_month_per_org as mmpo
            on mob.organization_id = mmpo.organization_id
)

select *
from final

-- int_contract_revenues_monthly.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    unique_key = 'contract_revenues_monthly_id',
    tags = ['hourly']
) }}

-- At the top of this file, please set the revenue categories to include
-- Submit these values as a pairing (Business facing category, backend column naming)
-- These values will be looped through and used to create dedicated Revenue and MRR fields

-- NOTE: this section should mirror int_organization_revenues_monthly
-- NOTE: this section will only update revenue fields, not MRR fields
{% set revenue_categories = [
    ('EOR', 'eor'),
    ('Contractor fees', 'contractor'),
    ('Deel shield', 'shield'),
    ('Global payroll', 'gp'),
    ('PEO Revenues', 'peo')
] %}

with date_base as ( -- import date fields, use distinct months
    select distinct date_trunc(month, date) as month_date
    from {{ ref('dim_date') }}
),

monthly_revenue as ( -- import all revenue data and define KPIs
    select
        date_trunc(month, fr.revenue_date) as month_date,
        fr.contract_id,
        fr.organization_id,
        -- ARR
        sum(fr.arr_in_usd) as arr_in_usd,
        sum(iff(rs.is_saas = true, fr.arr_in_usd, 0)) as saas_arr_in_usd,
        sum(iff(rs.is_saas = false, fr.arr_in_usd, 0)) as non_saas_arr_in_usd,
        -- MRR
        sum(fr.mrr_in_usd) as mrr_in_usd,
        sum(iff(rs.is_saas = true, fr.mrr_in_usd, 0)) as saas_mrr_in_usd,
        sum(iff(rs.is_saas = false, fr.mrr_in_usd, 0)) as non_saas_mrr_in_usd,

        -- MRR per segment - this NEEDS to be remodeled - Todo: Growth Vertical to update MRR definitions and align with this model - category vs contract type
        sum(iff(fc.contract_type in ('eor', 'employee'), fr.mrr_in_usd, 0)) as eor_mrr_in_usd,
        sum(iff(fc.contract_type in ('payg_milestones'), fr.mrr_in_usd, 0)) as milestone_mrr_in_usd,
        sum(iff(fc.contract_type in ('ongoing_time_based'), fr.mrr_in_usd, 0)) as fixed_mrr_in_usd,
        sum(iff(fc.contract_type in ('pay_as_you_go_time_based', 'payg_tasks'), fr.mrr_in_usd, 0)) as payg_mrr_in_usd,
        sum(iff(
            fc.contract_type not in (
                'eor',
                'employee',
                'payg_milestones',
                'ongoing_time_based',
                'pay_as_you_go_time_based',
                'payg_tasks',
                'global_payroll',
                'gp_client_agreement'
            )
            and (fc.is_shielded = false or fr.revenue_stream_id = 5), fr.mrr_in_usd, 0
        )) as shield_mrr_in_usd,
        sum(iff(
            fc.contract_type not in (
                'eor',
                'employee',
                'payg_milestones',
                'ongoing_time_based',
                'pay_as_you_go_time_based',
                'payg_tasks',
                'global_payroll',
                'gp_client_agreement'
            )
            and fc.is_shielded = false and fr.revenue_stream_id != 5, fr.mrr_in_usd, 0
        )) as other_mrr_in_usd,

        -- Revenue
        sum(fr.revenue_in_usd) as revenue_in_usd,
        sum(iff(rs.is_saas = true, fr.revenue_in_usd, 0)) as saas_revenue_in_usd,
        sum(iff(rs.is_saas = false, fr.revenue_in_usd, 0)) as non_saas_revenue_in_usd,
        -- Revenue per category
        -- This section will use a loop to create a Revenue column per category specified
        {% for revenue_category in revenue_categories %}
            sum(iff(rs.revenue_category = '{{ revenue_category.0 }}', fr.revenue_in_usd, 0)) as {{ revenue_category.1 }}_revenue_in_usd,
        {% endfor %}
        -- Revenue Other
        -- This section will use a loop to build a NOT IN (%s) filter in which we fetch all records where not in a specified category
        sum(iff(rs.revenue_category not in (
            {% for revenue_category in revenue_categories %}
                '{{ revenue_category.0 }}'
                {% if not loop.last %}
                    ,
                {% endif %}
            {% endfor %}
        ), fr.revenue_in_usd, 0)) as other_revenue_in_usd
    from {{ ref('fact_revenues_base') }} as fr
        inner join {{ ref('stg_deel_revenue__revenue_streams') }} as rs
            on fr.revenue_stream_id = rs.revenue_stream_id
        left join {{ ref('int_contracts') }} as fc
            on fr.contract_id = fc.contract_id
    group by 1, 2, 3
),

date_ranges as ( -- use min and max month to create range
    select
        contract_id,
        organization_id,
        min(month_date) as min_month_date,
        max(month_date) + interval '1 month' as max_month_date -- add
    from monthly_revenue
    group by 1, 2
),

date_spine as ( -- create date spine
    select
        d.month_date,
        ror.contract_id,
        ror.organization_id
    from
        date_base as d
        left join date_ranges as ror
            on d.month_date::date between ror.min_month_date::date and ror.max_month_date::date
    where d.month_date <= current_date()
),

final as ( -- join to date spine - after we join, we run a table calc for running total
    select
        {{ dbt_utils.generate_surrogate_key(['d.contract_id', 'd.month_date', 'd.organization_id']) }} as contract_revenues_monthly_id,
        d.month_date,
        d.organization_id,
        d.contract_id,
        (mb.month_date = mmpp.max_month_date or mb.month_date = date_trunc(month, current_date)) as is_latest_month,
        -- ARR
        coalesce(mb.arr_in_usd, 0) as arr_in_usd,
        coalesce(mb.saas_arr_in_usd, 0) as saas_arr_in_usd,
        coalesce(mb.non_saas_arr_in_usd, 0) as non_saas_arr_in_usd,
        -- MRR
        coalesce(mb.mrr_in_usd, 0) as mrr_in_usd,
        coalesce(mb.saas_mrr_in_usd, 0) as saas_mrr_in_usd,
        coalesce(mb.non_saas_mrr_in_usd, 0) as non_saas_mrr_in_usd,
        -- MRR per contract type
        coalesce(mb.eor_mrr_in_usd, 0) as eor_mrr_in_usd,
        coalesce(mb.milestone_mrr_in_usd, 0) as milestone_mrr_in_usd,
        coalesce(mb.fixed_mrr_in_usd, 0) as fixed_mrr_in_usd,
        coalesce(mb.payg_mrr_in_usd, 0) as payg_mrr_in_usd,
        coalesce(mb.shield_mrr_in_usd, 0) as shield_mrr_in_usd,
        coalesce(mb.other_mrr_in_usd, 0) as other_mrr_in_usd,
        -- Revenue
        coalesce(mb.revenue_in_usd, 0) as revenue_in_usd,
        coalesce(mb.saas_revenue_in_usd, 0) as saas_revenue_in_usd,
        coalesce(mb.non_saas_revenue_in_usd, 0) as non_saas_revenue_in_usd,
        -- Revenue per category
        -- use loop for all categories
        {% for revenue_category in revenue_categories %}
            coalesce(mb.{{ revenue_category.1 }}_revenue_in_usd, 0) as {{ revenue_category.1 }}_revenue_in_usd,
        {% endfor %}
        coalesce(mb.other_revenue_in_usd, 0) as other_revenue_in_usd,
        -- comparisons for monthly pct change - utilize rounded values to 2 decimals
        lag(mb.revenue_in_usd) over (partition by d.contract_id, d.organization_id order by d.month_date) as previous_revenue_in_usd,
        lag(mb.saas_revenue_in_usd) over (partition by d.contract_id, d.organization_id order by d.month_date) as previous_saas_revenue_in_usd,
        round(
            coalesce(coalesce(round(saas_revenue_in_usd, 2), 0) - round(previous_saas_revenue_in_usd, 2), 0)
            / nullif(round(previous_saas_revenue_in_usd, 2), 0),
            2
        ) as latest_saas_revenue_change,
        round(
            coalesce(coalesce(round(revenue_in_usd, 2), 0) - round(previous_revenue_in_usd, 2), 0) / nullif(round(previous_revenue_in_usd, 2), 0), 2
        ) as latest_revenue_change,
        -- running sum revenues
        sum(coalesce(revenue_in_usd, 0)) over (partition by d.contract_id, d.organization_id order by d.month_date) as total_revenue_in_usd,
        sum(coalesce(saas_revenue_in_usd, 0)) over (partition by d.contract_id, d.organization_id order by d.month_date) as total_saas_revenue_in_usd,
        -- use loop for all categories
        {% for revenue_category in revenue_categories %}
            sum(coalesce({{ revenue_category.1 }}_revenue_in_usd, 0))
                over (partition by d.contract_id, d.organization_id order by d.month_date)
                as total_{{ revenue_category.1 }}_revenue_in_usd,
        {% endfor %}
        sum(coalesce(other_revenue_in_usd, 0))
            over (partition by d.contract_id, d.organization_id order by d.month_date)
            as total_other_revenue_in_usd
    from date_spine as d
        left join monthly_revenue as mb
            on
                d.month_date = mb.month_date
                and coalesce(mb.organization_id, 0) = coalesce(d.organization_id, 0)
                and coalesce(mb.contract_id, 0) = coalesce(d.contract_id, 0)
        left join date_ranges as mmpp
            on
                coalesce(mmpp.organization_id, 0) = coalesce(d.organization_id, 0)
                and coalesce(mmpp.contract_id, 0) = coalesce(d.contract_id, 0)
    where d.month_date is not null
)

select *
from final

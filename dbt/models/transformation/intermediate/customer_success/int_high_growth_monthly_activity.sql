--int_high_growth_monthly_activity.sql
{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}
-- noqa: disable=PRS
-- noqa: disable=LT02

{% set window_sizes = [3, 6, 12] %}
{% set segment_types = ['smb l3', 'smb - pooled scale', 'smb - scale', 'smb l2', 'smb l1', 
                        'mm l3', 'mm l2', 'mm l1', 'ent l3', 'ent l2', 'ent l1'] %}
{% set thresholds = {'smb l3': 0.15, 'smb - pooled scale': 0.15, 'smb - scale': 0.15, 
                     'smb l2': 0.21, 'smb l1': 0.32, 'mm l3': 0.16, 'mm l2': 0.18, 'mm l1': 0.21, 
                     'ent l3': 0.22, 'ent l2': 0.26, 'ent l1': 0.28} %}

with revenue_monthly as (
    select
        rev_org.reporting_month,
        rev_org.organization_id,
        base_org.name as organization_name,
        sum(rev_org.arr_usd) / 12 as mrr_usd
    from {{ ref('int_organization_revenue_monthly') }} as rev_org
    inner join {{ ref('base_organization') }} as base_org
        on rev_org.organization_id = coalesce(base_org.organization_id::int::text, 'no_organization_attributed')
    where
        -- only look at complete months in the two last years
        rev_org.reporting_month between date_trunc('month', dateadd('month', -24, current_date))
        and date_trunc('month', dateadd('month', -1, current_date))
        and base_org.name != 'deel hq'
    group by 1, 2, 3
),

revenue_windows as (
    select
        -- connecting the revenue aggregated on the last 3, 6 and 12 months
        reporting_month,
        organization_id,
        organization_name,
        mrr_usd,
        {% for window in window_sizes %}
            sum(mrr_usd) over (
                partition by organization_id
                order by reporting_month
                rows between {{ window - 1 }} preceding and current row
            ) as revenue_last_{{ window }}m,
            sum(mrr_usd) over (
                partition by organization_id
                order by reporting_month
                rows between {{ window * 2 - 1 }} preceding and {{ window }} preceding
            ) as revenue_previous_{{ window }}m
            {%- if not loop.last -%},{%- endif %}
        {% endfor %}
    from revenue_monthly
),

all_segments as (
    select
        organization_id_num_gc as organization_id,
        partition_date,
        lower(csm_client_segment_gc) as csm_client_segment,
        case
            when partition_date = date_trunc('month', partition_date)
                then 'historical_segment'
            when partition_date = last_day(date_trunc('month', current_date) - interval '1 month')
                then 'segments_end_of_last_month'
        end as segment_type
    from
        {{ ref('stg_gainsight_deel__company_history') }}
    where
        organization_id_num_gc is not null
        and partition_date in (
            date_trunc('month', partition_date),
            last_day(date_trunc('month', current_date) - interval '1 month')
        )
    -- filtering for just one partition date in case of duplicated per organization
    qualify (row_number() over (partition by organization_id, partition_date order by partition_date desc)) = 1
),

aggregated_revenue_data as (
    -- connecting revenue with their given segment
    select
        rd.reporting_month,
        rd.organization_id,
        rd.organization_name,
        {% for window in window_sizes %}
            hs_{{ window }}.csm_client_segment as csm_client_segment_{{ window }}m,
            rd.revenue_last_{{ window }}m,
            rd.revenue_previous_{{ window }}m,
        {% endfor %}
        selm.csm_client_segment as csm_client_segment_end_last_month
    from
        revenue_windows as rd
        -- dynamically join historical client segment data for each window period
        {% for window in window_sizes %}
            left join all_segments as hs_{{ window }}
                on
                    rd.organization_id = hs_{{ window }}.organization_id
                    and date_trunc('month', dateadd('month', -{{ window }}, rd.reporting_month)) = hs_{{ window }}.partition_date
                    and hs_{{ window }}.segment_type = 'historical_segment'
        {% endfor %}

        left join all_segments as selm
            on
                rd.organization_id = selm.organization_id
                and selm.segment_type = 'segments_end_of_last_month'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id']) }} as unique_key,
        reporting_month,
        -- IDs --
        organization_id,
        -- Strings --
        organization_name,
        {% for window in window_sizes %}
            csm_client_segment_{{ window }}m,
        {% endfor %}
        csm_client_segment_end_last_month,
        -- Numeric --
        {% for window in window_sizes %}
            revenue_last_{{ window }}m,
            revenue_previous_{{ window }}m,
            nullif(revenue_last_{{ window }}m - revenue_previous_{{ window }}m, 0)
            / nullif(revenue_previous_{{ window }}m, 0) as growth_rate_{{ window }}m,
        {% endfor %}
        -- Booleans --
        {% for window in window_sizes %}
            case
                {% for segment in segment_types %}
                    when
                        csm_client_segment_{{ window }}m = '{{ segment }}'
                        and growth_rate_{{ window }}m >= {{ thresholds[segment] }}
                        then true
                {% endfor %}
                else false
            end as is_high_growth_client_{{ window }}m_based_on_initial_segment,

            case
                {% for segment in segment_types %}
                    when
                        csm_client_segment_end_last_month = '{{ segment }}'
                        and growth_rate_{{ window }}m >= {{ thresholds[segment] }}
                        then true
                {% endfor %}
                else false
            end as is_high_growth_client_{{ window }}m_based_on_final_segment{%- if not loop.last -%},{%- endif %}
        {% endfor %}
    from aggregated_revenue_data
)

select *
from final

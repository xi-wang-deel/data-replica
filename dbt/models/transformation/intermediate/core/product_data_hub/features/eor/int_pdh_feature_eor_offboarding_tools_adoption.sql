-- int_pdh_feature_eor_offboarding_tools_adoption.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub'],
    incremental_strategy='delete+insert',
    on_schema_change = 'fail',
    transient = false,
    cluster_by=['reporting_date'],
) }}

with spine as (
    select *
    from {{ ref('int_pdh_daily_organization_spine') }}
    {% if is_incremental() %} --noqa
        where reporting_date >= (select coalesce(max(reporting_date), '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

feature_specific_logic_cte as (

    select
        t.organization_id,
        t.termination_created_at::date as date,
        1::integer as metric_result
    from {{ ref('int_eor_contracts') }} as t
        inner join {{ ref('int_amplitude_events') }} as a
            on
                t.organization_id = a.organization_id
                and a.event_at::date between t.termination_created_at::date - 30 and t.termination_created_at::date
                and (a.event_type = 'Offboarding Calculator - Calculate Cost' or a.page_path = '/offboarding-assistant')
    group by all
),

orgs_requested_termination as (

    select distinct organization_id
    from {{ ref('int_eor_contracts') }}
    where has_termination_details = true

),

joined as (
    -- join the two previous CTEs together with the correct join condition
    -- This CTE should be at the organization_id | reporting_date grain
    select
        spine.reporting_date,
        spine.organization_id,
        sum(feature_specific_logic_cte.metric_result) as count_dates_offboarding_features_used_30d
    from spine
        left join feature_specific_logic_cte
            on
                spine.organization_id = feature_specific_logic_cte.organization_id
                and spine.reporting_date >= feature_specific_logic_cte.date
        inner join orgs_requested_termination as ot
            on spine.organization_id = ot.organization_id
    group by 1, 2
),

adoption_metric as (
    -- define adoption metric here
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category, -- replace here metric category
        'count_dates_offboarding_features_used_30d' as metric_name, -- replace here metric name
        coalesce(joined.count_dates_offboarding_features_used_30d, 0) as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'eor_offboarding_tools_adoption'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id', 'feature_name',
        'metric_category']) }} as unique_key,
        *
    from adoption_metric
)

select *
from final

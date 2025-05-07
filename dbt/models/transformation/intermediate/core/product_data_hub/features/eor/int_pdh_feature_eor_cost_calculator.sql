-- int_pdh_feature_eor_cost_calculator.sql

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

joined as (

    select
        org.reporting_date,
        org.organization_id,
        iff(boolor_agg(evt.organization_id is not null), 1, 0) as metric_result
    from spine as org
        left join {{ ref('int_amplitude_events') }} as evt
            on
                org.organization_id = evt.organization_id
                and lower(evt.event_type) in (
                    'eor cost calculator - employee cost calculated', 'eor cost calculator - start employee cost calculation'
                )
                and evt.event_at::date between org.reporting_date::date - 90 and org.reporting_date::date
    where org.eor_contracts_active > 0
    group by all
),

adoption_metric as (
    -- define adoption metric here
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category, -- replace here metric category
        'is_org_a_bulk_cost_calculator_user' as metric_name, -- replace here metric name
        coalesce(joined.metric_result, 0) as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'eor_cost_calculator'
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

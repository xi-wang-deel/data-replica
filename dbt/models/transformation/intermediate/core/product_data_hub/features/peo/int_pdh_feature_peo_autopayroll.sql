-- int_pdh_feature_peo_autopayroll.sql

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
        iff(boolor_agg(
            flows.is_active
            and pa.is_deel_peo_enabled
            and lower(act.action_display_name) = 'automate payroll'
        ), 1, 0) as metric_result
    from spine as org
        left join  {{ ref('stg_deel_public__hris_workflows') }} as flows
            on org.organization_id = flows.organization_id
        left join {{ ref('int_product_activations') }} as pa
            on flows.organization_id = pa.organization_id
        left join {{ ref('deel_hr_hris_workflow_actions') }} as act
            on flows.hris_workflow_id = act.hris_workflow_id
    where org.peo_contracts_active > 0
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
        'is_peo_autopayroll_activated' as metric_name, -- replace here metric name
        coalesce(joined.metric_result, 0) as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'peo_autopayroll'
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

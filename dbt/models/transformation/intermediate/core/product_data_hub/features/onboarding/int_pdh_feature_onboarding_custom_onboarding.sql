-- int_pdh_feature_onboarding_custom_onboarding.sql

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
        f.organization_id,
        s.current_step_completed_at::date as completed_date,
        count(distinct s.profile_id) as count_workers_custom_step
    from {{ ref('dim_signup_and_onboarding_profile_steps') }} as s
        left join {{ ref('int_contracts') }} as f
            on s.profile_id = f.worker_profile_id
    where s.current_step = 'ONBOARDING_TODO'
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        sum(coalesce(fs.count_workers_custom_step, 0)) as metric_value
    from spine
        left join feature_specific_logic_cte as fs
            on
                spine.organization_id = fs.organization_id
                and spine.reporting_date >= fs.completed_date
    where spine.total_contracts_active > 0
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
        'count_workers_custom_step' as metric_name, -- replace here metric name
        joined.metric_value::numeric(38, 6) as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'onboarding_custom_onboarding'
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

-- int_pdh_feature_deel_engage_adoption.sql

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
        organization_id,
        success_handoff_date::date as success_handoff_date,
        first_worker_assigned_date::date as first_worker_assigned_date
    from {{ ref('dim_deel_engage_companies') }}
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        iff(
            (fsl.success_handoff_date is not null and spine.reporting_date >= fsl.success_handoff_date)
            or (fsl.first_worker_assigned_date is not null and spine.reporting_date >= fsl.first_worker_assigned_date),
            1,
            0
        ) as metric_result
    from spine
        left join feature_specific_logic_cte as fsl
            on spine.organization_id = fsl.organization_id
        inner join {{ ref('int_organization_engage_daily') }} as engage_daily
            on
                spine.organization_id = engage_daily.organization_id
                and spine.reporting_date = engage_daily.reporting_date
    where
        engage_daily.is_deel_engage_enabled
        and spine.total_contracts_active > 0
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'is_handoff_or_first_assignment_completed' as metric_name,
        coalesce(joined.metric_result, 0)::numeric(38, 6) as metric_value,
        case
            when metric_value = 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_engage_adoption'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id',
        'feature_name', 'metric_category']) }} as unique_key,
        *
    from adoption_metric
)

select *
from final

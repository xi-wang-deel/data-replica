-- int_pdh_feature_deel_hr_workflows_adoption.sql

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

active_workflows as (
    select
        hws.organization_id::varchar as organization_id,
        hws.dbt_valid_from::date as dbt_valid_from,
        hws.dbt_valid_to::date as dbt_valid_to,
        hws.id
    from {{ ref('deel_public__hris_workflows_snapshot') }} as hws
    where hws.is_active
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct active_workflows.id) as count_active_workflows
    from spine
        left join active_workflows
            on
                active_workflows.organization_id::varchar = spine.organization_id
                and spine.reporting_date::date between date(active_workflows.dbt_valid_from) and coalesce(
                    date(active_workflows.dbt_valid_to), current_date
                )
    where
        spine.total_contracts_active > 0
    group by all

),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'count_active_workflows' as metric_name,
        coalesce(joined.count_active_workflows, 0) as metric_value,
        case
            when metric_value >= 2 then 'adopted'
            when metric_value = 1 then 'early_adoption'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_workflows_adoption'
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

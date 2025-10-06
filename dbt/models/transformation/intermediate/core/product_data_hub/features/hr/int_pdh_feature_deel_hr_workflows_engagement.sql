-- int_pdh_feature_deel_hr_workflows_engagement.sql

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

workflows_base as (
    select * from {{ ref('stg_deel_public__hris_workflows') }}
),

workflows_created_edited as (
    -- count all workflows created
    select
        hris_workflows.organization_id as organization_id,
        hris_workflows.created_at::date as event_date,
        hris_workflows.hris_workflow_id
    from workflows_base as hris_workflows

    union all

    -- count all workflows edited
    select
        hris_workflows.organization_id as organization_id,
        hris_workflows.modified_at::date as event_date,
        hris_workflows.hris_workflow_id
    from workflows_base as hris_workflows

),

valid_workflow_events as (
    -- exclude_non_triggered_workflows
    select distinct
        workflows_created_edited.organization_id,
        workflows_created_edited.event_date,
        workflows_created_edited.hris_workflow_id

    from workflows_created_edited
        inner join {{ ref('stg_deel_public__hris_workflow_histories') }} as workflow_histories
            on
                workflows_created_edited.hris_workflow_id = workflow_histories.hris_workflow_id
                and workflow_histories.status = 'SUCCESS'
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(workflows.hris_workflow_id) as count_workflows_30d
    from spine
        left join valid_workflow_events as workflows
            on
                spine.organization_id = workflows.organization_id
                and date_trunc(day, workflows.event_date) between spine.reporting_date::date - 30 and spine.reporting_date::date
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
        'count_workflows_30d' as metric_name,
        coalesce(joined.count_workflows_30d, 0) as metric_value,
        case
            when metric_value >= 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_workflows_engagement'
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

-- int_pdh_feature_deel_it_configurations.sql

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

-- Custom policies data (non-default policies)
custom_policies_data as (
    select
        deel_organization_id as organization_id,
        policy_updated_at::date as reporting_date,
        count(distinct it_policy_id) as custom_policies_count
    from {{ ref('int_deel_it_policies') }}
    where
        organization_status = 'active'
        and is_default_policy = false
        and policy_updated_at is not null
        and organization_id is not null
    group by 1, 2
),

-- Worker access policies data (team member create order enabled)
worker_access_policies_data as (
    select
        deel_organization_id as organization_id,
        policy_updated_at::date as reporting_date,
        count(distinct it_policy_id) as worker_access_policies_count
    from {{ ref('int_deel_it_policies') }}
    where 
        organization_status = 'active'
        and team_member_create_order_enabled = true
        and policy_updated_at is not null
        and organization_id is not null
    group by 1, 2
),

custom_policies_joined as (
    -- Join spine with custom policies data
    select
        spine.reporting_date,
        spine.organization_id,
        coalesce(cpd.custom_policies_count, 0) as custom_policies_count
    from spine
        left join custom_policies_data as cpd
            on spine.organization_id = cpd.organization_id
            and spine.reporting_date >= cpd.reporting_date
),

worker_access_joined as (
    -- Join spine with worker access policies data
    select
        spine.reporting_date,
        spine.organization_id,
        coalesce(wapd.worker_access_policies_count, 0) as worker_access_policies_count
    from spine
        left join worker_access_policies_data as wapd
            on spine.organization_id = wapd.organization_id
            and spine.reporting_date >= wapd.reporting_date
),

-- Custom policies adoption metric
custom_policies_adoption_metric as (
    select
        custom_policies_joined.reporting_date,
        custom_policies_joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'deel_it_custom_policies_adoption' as metric_name,
        custom_policies_joined.custom_policies_count as metric_value,
        case
            when custom_policies_joined.custom_policies_count > 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from custom_policies_joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_it_configurations'
),

-- Worker access adoption metric
worker_access_adoption_metric as (
    select
        worker_access_joined.reporting_date,
        worker_access_joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'deel_it_worker_access_policy_adoption' as metric_name,
        worker_access_joined.worker_access_policies_count as metric_value,
        case
            when worker_access_joined.worker_access_policies_count > 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from worker_access_joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_it_configurations'
),

-- Union all metrics
unioned_metrics as (
    select * from custom_policies_adoption_metric
    union all
    select * from worker_access_adoption_metric
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id', 'feature_name',
        'metric_category']) }} as unique_key,
        *
    from unioned_metrics
)

select *
from final

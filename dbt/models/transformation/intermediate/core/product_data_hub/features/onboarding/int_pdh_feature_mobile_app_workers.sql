-- int_pdh_feature_mobile_app_workers.sql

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
        profiles.last_organization_id as organization_id,
        fact.created_at::date as created_date,
        count(distinct fact.profile_id) as count_worker_mobile_app_users
    from {{ ref('stg_deel_public__profile_events') }} as fact
        left join {{ ref('int_profile') }} as profiles
            on fact.profile_id = profiles.profile_id
    where
        fact.type = 'login'
        and fact.platform = 'mobile'
        and profiles.profile_category = 'worker'
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        sum(coalesce(fs.count_worker_mobile_app_users, 0)) as metric_value
    from spine
        left join feature_specific_logic_cte as fs
            on
                spine.organization_id = fs.organization_id
                and fs.created_date between spine.reporting_date::date - 30 and spine.reporting_date::date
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
        'count_worker_mobile_app_users_last_30d' as metric_name, -- replace here metric name
        joined.metric_value::numeric(38, 6) as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'mobile_app_workers'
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

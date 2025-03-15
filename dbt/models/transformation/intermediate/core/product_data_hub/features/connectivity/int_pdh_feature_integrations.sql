-- int_pdh_feature_integrations.sql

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

integrations_daily as (
    select
        inte.activity_month as start_date,
        last_day(inte.activity_month) as end_date,
        inte.organization_id,
        'integrations_' || replace(inte.integration_category, ' ', '_') as feature_name,
        1 as metric_result
    from {{ ref('int_integration_activities_stitched') }} as inte
        inner join {{ ref('int_product_features') }} as pf
            on 'integrations_' || replace(inte.integration_category, ' ', '_') = pf.feature_name
    where
        inte.is_active = true
        and inte.integration_built_by = 'deel'
    group by all
),

/*  one row per activity by organization and integration_category
    organization is considered to be active for the entire month by definition */
joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        pf.feature_name,
        coalesce(inte.metric_result, 0) as metric_result
    from spine
        cross join (
            select feature_name
            from {{ ref('int_product_features') }}
            where left(feature_name, 13) = 'integrations_'
        ) as pf
        left join integrations_daily as inte
            on
                spine.organization_id = inte.organization_id
                and spine.reporting_date between inte.start_date and inte.end_date
                and pf.feature_name = inte.feature_name
    where spine.total_contracts_active > 0
    group by 1, 2, 3, 4
),

integrations_features_category as (
    select mode(pf.category) as integrations_category
    from (select 1) -- trick so the CI check do not fail
        inner join {{ ref('int_product_features') }} as pf on pf.feature_name is not null
    where left(pf.feature_name, 13) = 'integrations_'
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        ipc.integrations_category as feature_category,
        joined.feature_name,
        'adoption' as metric_category,
        'pct_orgs' || '_using_' || joined.feature_name as metric_name,
        coalesce(joined.metric_result, 0)::numeric as metric_value,
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join integrations_features_category as ipc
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

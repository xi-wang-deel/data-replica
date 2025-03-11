-- int_pdh_feature_api_requests.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub_new'],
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

api_monthly as (
    select
        reporting_month,
        organization_id
    from {{ ref('int_organization_api_monthly') }}
    where
        has_active_api_usage = true
        and request_type in ('direct', 'indirect')
    group by 1, 2
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        boolor_agg(api.organization_id is not null) as has_api_usage
    from spine
        left join api_monthly as api on
            spine.organization_id = api.organization_id
            and spine.reporting_date between api.reporting_month and last_day(api.reporting_month)
    where spine.total_contracts_active > 0
    group by 1, 2
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_orgs_adopted_api' as metric_name,
        iff(coalesce(joined.has_api_usage, false), 1, 0) as metric_value,
        case
            when metric_value = 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'api_requests'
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

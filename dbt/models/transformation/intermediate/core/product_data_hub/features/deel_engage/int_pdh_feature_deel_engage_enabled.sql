-- int_pdh_feature_deel_engage_enabled.sql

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

orgs_enabled as (
    select
        org.reporting_date,
        org.organization_id,
        boolor_agg(org.is_deel_engage_enabled) as is_deel_engage_enabled
    from {{ ref('int_organization_engage_daily') }} as org
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        iff(orgs_enabled.is_deel_engage_enabled, 1, 0) as is_org_deel_engage_enabled
    from spine
        left join orgs_enabled
            on
                spine.organization_id = orgs_enabled.organization_id
                and spine.reporting_date = orgs_enabled.reporting_date
    where spine.total_contracts_active > 0
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'enablement' as metric_category,
        'is_org_deel_engage_enabled' as metric_name,
        coalesce(joined.is_org_deel_engage_enabled, 0) as metric_value,
        case
            when metric_value = 1 then 'enabled'
            else 'no_enablement'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'enabled', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_engage_enabled'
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

-- int_pdh_feature_deel_it.sql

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
-- include here the logic that is specific to the feature.
-- should contain the organization_id and some dates
    select
        organization_id,
        deel_it_activated_at
    from {{ ref('base_organization') }}
    where
        is_deel_it_enabled = true
        and deel_it_activated_at is not null
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        feature_specific_logic_cte.organization_id as enabled_org_id
    from spine
        left join feature_specific_logic_cte
            on
                spine.organization_id = feature_specific_logic_cte.organization_id
                and spine.reporting_date >= feature_specific_logic_cte.deel_it_activated_at
),

enablement_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'enablement' as metric_category,
        'deel_it' as metric_name,
        case
            when joined.enabled_org_id is not null then 1
            else 0
        end as metric_value,
        case
            when joined.enabled_org_id is not null then 'enabled'
            else 'no_enablement'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'enabled', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_it'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id', 'feature_name',
        'metric_category']) }} as unique_key,
        *
    from enablement_metric
)

select *
from final

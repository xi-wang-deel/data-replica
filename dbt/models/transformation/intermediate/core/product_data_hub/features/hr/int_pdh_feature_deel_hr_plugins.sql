-- int_pdh_feature_deel_hr_plugins.sql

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

active_plugins as (
    select distinct
        organization_id,
        status,
        billing_plugins_enabled,
        row_combination_valid_from,
        row_combination_valid_to
    from {{ ref('int_deel_hr_plugin_connections') }}
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct case
            when
                active_plugins.status = 'active'
                and active_plugins.billing_plugins_enabled = true
                then active_plugins.organization_id
        end) as count_orgs_w_deel_hr_active_plugins
    from spine
        left join active_plugins
            on
                spine.organization_id = active_plugins.organization_id
                and spine.reporting_date between active_plugins.row_combination_valid_from and coalesce(
                    active_plugins.row_combination_valid_to, current_date
                )
    where spine.total_contracts_active > 0
    group by spine.reporting_date, spine.organization_id
),

enablement_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'enablement' as metric_category,
        'count_orgs_w_deel_hr_active_plugins' as metric_name,
        coalesce(joined.count_orgs_w_deel_hr_active_plugins, 0) as metric_value,
        iff(metric_value = 1, 'enabled', 'no_enablement') as feature_metric_status,
        coalesce(feature_metric_status = 'enabled', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_plugins'
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id',
        'feature_name', 'metric_category']) }} as unique_key,
        *
    from enablement_metric
)

select *
from final

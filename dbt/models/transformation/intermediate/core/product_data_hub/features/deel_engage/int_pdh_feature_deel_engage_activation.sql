-- int_pdh_feature_deel_engage_activation.sql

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
    with daily_activation_status as (
        select
            reporting_date,
            organization_id
        from {{ ref('int_organization_engage_daily') }}
        group by all
        having sum(total_active_worker_users_count) / nullifzero(sum(total_seats)) >= 0.3
    )

    select
        organization_id,
        min(reporting_date)::date as activated_date
    from daily_activation_status
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        case
            when spine.reporting_date >= fs.activated_date then 1
            else 0
        end as metric_result
    from spine
        left join feature_specific_logic_cte as fs
            on spine.organization_id = fs.organization_id
        left join {{ ref('int_organization_engage_daily') }} as engage_daily
            on
                spine.organization_id = engage_daily.organization_id
                and spine.reporting_date = engage_daily.reporting_date
    where
        engage_daily.is_deel_engage_enabled
        and spine.total_contracts_active > 0
),

adoption_metric as (
    -- define adoption metric here
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'activation' as metric_category, -- replace here metric category
        'is_org_deel_engage_activated' as metric_name, -- replace here metric name
        joined.metric_result::numeric(38, 6) as metric_value, -- implement here metric value (coming from feature_specific_logic_cte)
        case
            when metric_value = 1 then 'activation'
            else 'no_activation'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'activation', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_engage_activation'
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

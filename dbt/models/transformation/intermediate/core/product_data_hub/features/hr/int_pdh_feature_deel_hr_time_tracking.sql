-- int_pdh_feature_deel_hr_time_tracking.sql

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

time_tracking as (
    select
        tt.shift_created_at::date as created_at,
        le.organization_id,
        tt.shift_id
    from {{ ref('int_deel_time_tracking_new') }} as tt
        left join {{ ref('int_legal_entity') }} as le
            on
                tt.contract_legal_entity_id = le.legal_entity_id
    where tt.shift_id is not null
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(time_tracking.shift_id) as count_time_tracking_shifts_submitted_30d
    from spine
        left join time_tracking
            on
                spine.organization_id = time_tracking.organization_id
                and time_tracking.created_at between spine.reporting_date::date - 30 and spine.reporting_date::date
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
        'count_time_tracking_shifts_submitted_30d' as metric_name,
        coalesce(joined.count_time_tracking_shifts_submitted_30d, 0) as metric_value,
        case
            when metric_value >= 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_time_tracking'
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

-- int_pdh_feature_deel_hr_time_off.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub'],
    incremental_strategy = 'delete+insert',
    on_schema_change = 'fail',
    transient = false,
    cluster_by = ['reporting_date']
) }}

with spine as (
    select *
    from {{ ref('int_pdh_daily_organization_spine') }}
    {% if is_incremental() %} --noqa
        where reporting_date >= (select coalesce(max(reporting_date), '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

daily_time_off_requests as (
    select
        time_offs.created_at::date as created_at,
        time_offs.organization_id,
        time_offs.recipient_profile_id
    from {{ ref('time_off_requests') }} as time_offs
    group by all
),

recent_syncs as (
    select
        syncs.organization_id,
        date_trunc(day, syncs.sync_created_at) as sync_created_date
    from {{ ref('int_integration_syncs_unioned') }} as syncs
    where syncs.sync_item in ('gp_time_off', 'time_off')
    group by all
),

joined as (

    select
        spine.reporting_date,
        spine.organization_id,
        case
            when count(distinct recent_syncs.organization_id) > 0
                then 0
            else count(distinct daily_time_off_requests.recipient_profile_id)
        end as count_time_off_recipients_180d,
        spine.total_contracts_active
    from spine
        left join daily_time_off_requests
            on
                spine.organization_id = daily_time_off_requests.organization_id
                and daily_time_off_requests.created_at
                between spine.reporting_date::date - interval '180 day' and spine.reporting_date::date
        left join recent_syncs
            on
                spine.organization_id = recent_syncs.organization_id
                and recent_syncs.sync_created_date between spine.reporting_date::date - interval '90 day' and spine.reporting_date::date
    where spine.total_contracts_active > 0
    group by all
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_active_workers_requested_time_off_180d' as metric_name,
        round(coalesce(joined.count_time_off_recipients_180d, 0) / nullif(joined.total_contracts_active, 0), 2) as metric_value,
        case
            when metric_value >= .2 then 'adopted'
            when metric_value > 0 then 'early_adoption'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_time_off'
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

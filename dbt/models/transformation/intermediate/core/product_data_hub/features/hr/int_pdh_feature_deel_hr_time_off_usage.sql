-- int_pdh_feature_deel_hr_time_off_usage.sql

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

time_offs as (
    select
        profiles.organization_id,
        time_offs.requested_at as event_date,
        time_offs.time_off_id as event_id
    from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
        left join {{ ref('stg_deel_time_off__profiles') }} as profiles
            on time_offs.requester_profile_id = profiles.time_off_profile_id

    union all

    -- approved & rejected time off requests
    select
        profiles.organization_id as organization_id,
        time_offs.updated_at::date as event_date,
        time_offs.time_off_id as event_id
    from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
        left join {{ ref('stg_deel_time_off__profiles') }} as profiles
            on time_offs.requester_profile_id = profiles.time_off_profile_id
    where lower(time_offs.status) in ('approved', 'rejected')

    union all

    -- created time off policies
    select
        p.organization_id,
        p.created_at as event_date,
        p.policy_id as event_id
    from {{ ref('stg_deel_time_off__policies') }} as p
    where p.policy_origin_type in ('CLIENT', 'ONBOARDING')

    union all

    -- updated time off policies
    select
        p.organization_id,
        p.updated_at as event_date,
        p.policy_id as event_id

    from {{ ref('stg_deel_time_off__policies') }} as p
    where p.policy_origin_type in ('CLIENT', 'ONBOARDING')
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct time_offs.event_id) as count_time_off_uses_30d
    from spine
        left join time_offs
            on
                spine.organization_id = time_offs.organization_id
                and time_offs.event_date between spine.reporting_date::date - 30 and spine.reporting_date::date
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
        'count_time_off_uses_30d' as metric_name,
        coalesce(joined.count_time_off_uses_30d, 0) as metric_value,
        case
            when metric_value >= 1 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_time_off_usage'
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

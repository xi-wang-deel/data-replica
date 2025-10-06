-- int_pdh_feature_mobile_app_mfa.sql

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
        events.created_at::date as login_date,
        profiles.last_organization_id as organization_id,
        users.user_id,
        users.mfa_first_enabled_at,
        users.mfa_last_disabled_at
    from {{ ref('stg_deel_public__profile_events') }} as events
        inner join {{ ref('int_profile') }} as profiles
            on events.profile_id = profiles.profile_id
        inner join {{ ref('int_user') }} as users
            on profiles.user_id = users.user_id
    where
        events.type = 'login'
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(
            distinct case
                when
                    fs.mfa_first_enabled_at is not null
                    and fs.login_date >= fs.mfa_first_enabled_at::date
                    and (fs.mfa_last_disabled_at is null or fs.login_date < fs.mfa_last_disabled_at::date)
                    then fs.user_id
            end
        ) as mfa_distinct_users_last_30d,
        count(distinct fs.user_id) as total_distinct_users_last_30d
    from spine
        left join feature_specific_logic_cte as fs
            on
                spine.organization_id = fs.organization_id
                and fs.login_date between spine.reporting_date::date - 30 and spine.reporting_date::date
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
        'adoption' as metric_category,
        'pctg_users_mfa_last_30d' as metric_name,
        coalesce(round(joined.mfa_distinct_users_last_30d / nullif(joined.total_distinct_users_last_30d, 0), 2), 0) as metric_value,
        case
            when metric_value > 0 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'mobile_app_mfa'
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

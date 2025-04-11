-- int_pdh_feature_deel_hr_org_chart_adoption.sql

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

daily_hris_profile_spine as ( -- import date / hris_profile_id values for date spine
    select
        iac.date::date as reporting_date,
        iac.hris_profile_id as hris_profile_id,
        iac.organization_id,
        count(distinct iac.contract_id) as count_active_contracts_on_date
    from {{ ref('int_contract_activity_daily') }} as iac
        left join {{ ref('int_hris_profiles') }} as ihp
            on iac.hris_profile_id = ihp.hris_profile_id
    where
        iac.hris_profile_id is not null
        and iac.organization_id is not null
        and iac.is_active_on_date
    group by all
),

key_actions as (
    -- summing the org chart key action per hris_profile - date across different profiles
    select
        hris_profiles.value as hris_profile_id,
        poced.event_date::date as event_date
    from {{ ref('int_deel_hr__profile_org_chart_events_daily') }} as poced,
        table(flatten(poced.hris_profile_ids)) as hris_profiles
    where
        poced.has_active_contracts_on_date
        and poced.count_key_actions_events > 0
    group by all
),

org_chart as (
    select
        daily_hris_profile_spine.reporting_date,
        daily_hris_profile_spine.organization_id,
        key_actions.hris_profile_id
    from daily_hris_profile_spine
        left join key_actions
            on
                daily_hris_profile_spine.hris_profile_id = key_actions.hris_profile_id
                and daily_hris_profile_spine.reporting_date = key_actions.event_date
    group by all
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct org_chart.hris_profile_id) as count_workers_w_org_chart_key_actions_180d,
        spine.hris_profiles_with_contract_active
    from spine
        left join org_chart
            on
                spine.organization_id = org_chart.organization_id
                and org_chart.reporting_date between spine.reporting_date::date - 180 and spine.reporting_date::date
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
        'pct_workers_w_org_chart_key_actions_180d' as metric_name,
        round(coalesce(joined.count_workers_w_org_chart_key_actions_180d, 0) / nullif(joined.hris_profiles_with_contract_active, 0), 2)
            as metric_value,
        case
            when metric_value != 0 and metric_value < .05 then 'early_adoption'
            when metric_value >= .05 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr_org_chart_adoption'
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

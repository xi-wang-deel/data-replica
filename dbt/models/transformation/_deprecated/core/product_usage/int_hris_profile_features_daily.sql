-- int_hris_profile_features_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['core', 'product_data_hub'],
    enabled = false,
  )
}}

-- ideal schema > unique_key | date | organization_id | hris_profile_id | feature_category | feature_name | metric_name | metric_result
-- all metric_results represented as integers

with daily_hris_profile_spine as ( -- import date / hris_profile_id values for date spine
    select
        iac.date::date as reporting_date,
        iac.hris_profile_id as hris_profile_id,
        iac.organization_id,

        -- Example Flags that might be helpful
        ihp.is_hris_profile_active,
        count(case when iac.is_active_on_date then iac.contract_id end) as count_active_contracts_on_date
    from {{ ref('int_contract_activity_daily') }} as iac
        left join {{ ref('int_hris_profiles') }} as ihp
            on iac.hris_profile_id = ihp.hris_profile_id
    where
        iac.hris_profile_id is not null
        and iac.organization_id is not null
    group by all
),

ai_misclassification_assessment__count_misclassification_assessments as ( -- CTE for the count_misclassification_assessments metric
    select
        created_at::date as start_date,
        updated_at::date as end_date,
        hris_profile_id,
        'ai' as feature_category,
        'misclassification_assessment' as feature_name,
        'count_misclassification_assessments' as metric_name,
        count(distinct misclassification_assessment_id) as metric_result
    from {{ ref('stg_deel_public__worker_misclassification_assessments') }}
    where assessment_status = 'COMPLETED'
    group by all
),

equity__count_equities as (
    select
        created_at::date as start_date,
        created_at::date as end_date,
        hris_profile_id,
        'equity' as feature_category,
        'equity_grants' as feature_name,
        'count_equity_grants' as metric_name,
        count(distinct equity_id) as metric_result
    from {{ ref('stg_deel_public__equities') }}
    group by all
),

equity__eor_equity_enabled_profiles as (
    select
        enabled_at as start_date,
        coalesce(disabled_at, current_date) as end_date,
        hris_profile_id,
        'equity' as feature_category,
        'eor_equity_service' as feature_name,
        'eor_equity_enabled_profiles' as metric_name,
        1 as metric_result
    from {{ ref('stg_deel_public__equity_enabled_profiles') }}
    group by all
),

hr__workers_using_custom_fields_w_value as ( -- CTE for hris_profiles with filled custom fields
    select
        spine.reporting_date::date as start_date,
        spine.reporting_date::date as end_date,
        spine.hris_profile_id,
        'hr' as feature_category,
        'deel_hr_custom_fields' as feature_name,
        'workers_using_custom_fields_w_value' as metric_name,
        1 as metric_result
    from {{ ref('int_deel_hr_custom_field_usage') }} as cf
        inner join daily_hris_profile_spine as spine
            on
                cf.custom_field_worker_hris_profile_id = spine.hris_profile_id
                and cf.value_created_at <= spine.reporting_date
    where
        cf.field_value is not null
        and spine.count_active_contracts_on_date > 0
    group by all
),

hr__workers_w_org_structure as (
    select
        spine.reporting_date::date as start_date,
        spine.reporting_date::date as end_date,
        spine.hris_profile_id,
        'hr' as feature_category,
        'deel_hr_org_structure_adoption' as feature_name,
        'count_org_structures_or_relations_assigned' as metric_name,
        count(distinct events.event_id) as metric_result
    from daily_hris_profile_spine as spine
        inner join
            (
                -- assigned a position - usage of org structures
                select
                    ihp.hris_profile_id,
                    hp.created_at::date as event_date,
                    hp.hris_position_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_positions') }} as hp
                    left join {{ ref('int_hris_profiles') }} as ihp
                        on hp.hris_profile_id = ihp.hris_profile_oid
                where
                    hp.hris_team_id is not null
                    and not hp.is_supportive

                union all

                -- assignment of relationships - parent
                select
                    parent_hris_profile_id as hris_profile_id,
                    created_at::date as event_date,
                    hris_relationship_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_relationships') }}

                union all

                -- assignment of relationships - child
                select
                    child_hris_profile_id as hris_profile_id,
                    created_at::date as event_date,
                    hris_relationship_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_relationships') }}

            ) as events
            on
                spine.hris_profile_id = events.hris_profile_id
                and spine.reporting_date >= events.event_date
    where spine.count_active_contracts_on_date > 0
    group by all
),

hr_count_org_chart_adoption_step1 as (
    -- summing the org chart key action per hris_profile - date across different profiles
    select
        hris_profiles.value as hris_profile_id,
        poced.event_date,
        sum(poced.count_key_actions_events) as count_key_actions_events
    from {{ ref('int_deel_hr__profile_org_chart_events_daily') }} as poced,
        table(flatten(poced.hris_profile_ids)) as hris_profiles
    where
        poced.has_active_contracts_on_date
        and poced.count_key_actions_events > 0
    group by all
),

hr__count_org_chart_adoption as (
    select
        spine.reporting_date::date as start_date,
        spine.reporting_date::date as end_date,
        spine.hris_profile_id,
        'hr' as feature_category,
        'deel_hr_org_chart_adoption' as feature_name,
        'org_chart_key_actions_180d' as metric_name,
        sum(events.count_key_actions_events) as metric_result
    from daily_hris_profile_spine as spine
        inner join hr_count_org_chart_adoption_step1 as events
            on
                spine.hris_profile_id = events.hris_profile_id
                and events.event_date between spine.reporting_date::date - 180 and spine.reporting_date::date
    where spine.count_active_contracts_on_date > 0
    group by all
),

hris_profile_feature_union as ( -- Union all profile feature CTE's into one table
    select *
    from ai_misclassification_assessment__count_misclassification_assessments

    union all

    select *
    from equity__count_equities

    union all

    select *
    from equity__eor_equity_enabled_profiles

    union all

    select *
    from hr__workers_using_custom_fields_w_value

    union all

    select *
    from hr__workers_w_org_structure

    union all

    select *
    from hr__count_org_chart_adoption
),

final as ( -- Join daily_profile_spine to the profile features union cte
    select
        {{ dbt_utils.generate_surrogate_key(['spine.reporting_date', 'spine.hris_profile_id', 'hpfu.feature_name', 'hpfu.metric_name']) }}
            as unique_key,
        spine.reporting_date,
        spine.hris_profile_id,
        spine.organization_id,

        hpfu.feature_category,
        hpfu.feature_name,
        hpfu.metric_name,
        hpfu.metric_result

    from hris_profile_feature_union as hpfu
        inner join daily_hris_profile_spine as spine
            on
                spine.reporting_date between hpfu.start_date and hpfu.end_date
                and hpfu.hris_profile_id = spine.hris_profile_id
)

select *
from final

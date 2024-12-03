-- int_hris_profile_features_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['core', 'product_data_hub', 'daily']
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
        ihp.is_hris_profile_active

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

hris_profile_feature_union as ( -- Union all profile feature CTE's into one table
    select *
    from ai_misclassification_assessment__count_misclassification_assessments

    union all

    select *
    from equity__count_equities

    union all

    select *
    from equity__eor_equity_enabled_profiles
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

    from daily_hris_profile_spine as spine
        inner join hris_profile_feature_union as hpfu
            on
                spine.reporting_date between hpfu.start_date and hpfu.end_date
                and spine.hris_profile_id = hpfu.hris_profile_id
)

select *
from final

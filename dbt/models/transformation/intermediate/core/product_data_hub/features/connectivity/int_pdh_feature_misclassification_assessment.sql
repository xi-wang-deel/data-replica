-- int_pdh_feature_misclassification_assessment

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

base_misclassification_assessments as ( -- Completed assessments with active date range (created to completed)
    select
        created_at::date as start_date,
        updated_at::date as end_date,
        hris_profile_id
    from {{ ref('stg_deel_public__worker_misclassification_assessments') }}
    where assessment_status = 'COMPLETED'
),

profiles_with_assessment as ( -- Profiles active on dates when assessments were ongoing
    select
        iac.date as reporting_date,
        iac.organization_id,
        iac.hris_profile_id
    from {{ ref('int_contract_activity_daily') }} as iac
        inner join base_misclassification_assessments as bma
            on
                iac.hris_profile_id = bma.hris_profile_id
                and iac.date between bma.start_date and bma.end_date
),

joined as (  -- Link org spine to profiles who had assessments in the past 365 days
    select
        spine.reporting_date,
        spine.organization_id,
        spine.hris_profiles_with_ic_contracts_active as count_hris_profiles_w_ic_contracts_active,
        count(distinct pwa.hris_profile_id) as count_hris_profiles_w_misclassification_assessment_365d
    from spine
        left join profiles_with_assessment as pwa
            on
                spine.organization_id = pwa.organization_id
                and pwa.reporting_date between spine.reporting_date - 365 and spine.reporting_date
    where spine.hris_profiles_with_ic_contracts_active > 0  -- Keep only orgs with active IC profiles
    group by 1, 2, 3
),

adoption_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'pct_hris_profiles_w_misclassification_assessment_365d' as metric_name,
        round(joined.count_hris_profiles_w_misclassification_assessment_365d / nullif(joined.count_hris_profiles_w_ic_contracts_active, 0), 2)
            as metric_value,
        case
            when metric_value != 0 and metric_value < .10 then 'early_adoption'
            when metric_value >= .10 then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,
        coalesce(feature_metric_status = 'adopted', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'misclassification_assessment'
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

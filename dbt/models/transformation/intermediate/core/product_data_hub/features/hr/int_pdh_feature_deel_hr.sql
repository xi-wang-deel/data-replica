-- int_pdh_feature_deel_hr.sql

{{ config(
    materialized = 'incremental',
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['core', 'product_data_hub', 'weekly_full_refresh'],
    incremental_strategy='delete+insert',
    on_schema_change = 'fail',
    transient = false,
    cluster_by=['reporting_date'],
) }}

with spine as (
    select *
    from {{ ref('int_pdh_daily_organization_spine') }}
    {% if is_incremental() %} --noqa
        where reporting_date >= (select coalesce(dateadd(day, -7, max(reporting_date)), '2015-01-01') from {{ this }}) --noqa
    {% endif %} --noqa
),

setup_conditions_per_day as (
    select
        s.organization_id,
        s.reporting_date,
        s.is_matching_setup_conditions
    from {{ ref('int_deel_hr_activation_setup') }} as s
),

setup_date_immutable as (
    select
        s.organization_id,
        min(s.reporting_date) as start_date
    from {{ ref('int_deel_hr_activation_setup') }} as s
    where
        s.has_setup_moment_on_date
        and s.reporting_date is not null
    group by s.organization_id
),

joined as (
    select
        spine.reporting_date,
        spine.organization_id,
        count(distinct case
            when
                setup_date_immutable.start_date is not null
                and setup_date_immutable.start_date <= spine.reporting_date
                then setup_date_immutable.organization_id
        end) as count_orgs_w_deel_hr_setup_date,
        sum(iff(setup_by_date.is_matching_setup_conditions, 1, 0)) as count_orgs_matching_setup_conditions
    from spine
        left join setup_date_immutable
            on
                spine.organization_id = setup_date_immutable.organization_id
        left join setup_conditions_per_day as setup_by_date
            on
                spine.organization_id = setup_by_date.organization_id
                and spine.reporting_date = setup_by_date.reporting_date
    group by spine.reporting_date, spine.organization_id
),

engagement_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'engagement' as metric_category,
        'count_orgs_matching_setup_conditions' as metric_name,
        coalesce(joined.count_orgs_matching_setup_conditions, 0) as metric_value,
        iff(metric_value = 1, 'engaged', 'no_engagement') as feature_metric_status,
        coalesce(feature_metric_status = 'engaged', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr'
),

enablement_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'enablement' as metric_category,
        'count_orgs_w_deel_hr_setup_date' as metric_name,
        coalesce(joined.count_orgs_w_deel_hr_setup_date, 0) as metric_value,
        iff(metric_value = 1, 'enabled', 'no_enablement') as feature_metric_status,
        coalesce(feature_metric_status = 'enabled', false) as is_observed
    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr'
),

first_time_offs as ( -- calculating the first time off event for each organization
    select
        profiles.organization_id,
        min(iff(lower(time_offs.status) in ('approved', 'used'), time_offs.updated_at::date, null)) as earliest_time_off_approved_date
    from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
        left join {{ ref('stg_deel_time_off__profiles') }} as profiles
            on time_offs.requester_profile_id = profiles.time_off_profile_id
    group by profiles.organization_id
),

first_time_tracking as (
    select
        le.organization_id,
        min(shifts.shift_last_update_at)::date as time_tracking_first_shift_submitted
    from {{ ref('stg_deel_time_tracking__contracts') }} as contracts
        left join {{ ref('stg_deel_time_tracking__shifts') }} as shifts
            on contracts.contract_oid = shifts.contract_id
        left join {{ ref('int_legal_entity') }} as le
            on
                contracts.legal_entity_id = le.legal_entity_id
    where
        shifts.shift_id is not null
        and shifts.time_sheet_status = 'APPROVED'
        and contracts.contract_type <> 'PAY_AS_YOU_GO_TIME_BASED'
    group by all
),

first_time_off_or_time_tracking as (
    select
        coalesce(fto.organization_id, ftt.organization_id) as organization_id,
        coalesce(
            least(fto.earliest_time_off_approved_date, ftt.time_tracking_first_shift_submitted),
            fto.earliest_time_off_approved_date,
            ftt.time_tracking_first_shift_submitted
        ) as first_time_off_or_time_tracking_date
    from first_time_offs as fto
        full outer join first_time_tracking as ftt
            on fto.organization_id = ftt.organization_id
),

{% if is_incremental() %}
    first_adoption_date as (
        select
            organization_id,
            min(reporting_date) as first_adoption_date
        from {{ this }}
        where
            metric_category = 'adoption'
            and is_observed = true
        group by organization_id
    ),
{% endif %}

adopted_metric as (
    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'adoption' as metric_category,
        'count_orgs_w_deel_hr_aha_date' as metric_name,

        -- Enforce immutability: prioritize first_adoption_date, fallback to regular logic
        case
            {% if is_incremental() %}
                when -- first_adoption_date
                    em.is_observed = true
                    and fad.first_adoption_date is not null
                    and joined.reporting_date >= fad.first_adoption_date
                    then 1
            {% endif %}
            when -- fallback to regular logic
                em.is_observed = true
                and fto.first_time_off_or_time_tracking_date <= joined.reporting_date
                then 1
            else 0
        end as metric_value,

        case
            {% if is_incremental() %}
                when -- first_adoption_date
                    em.is_observed = true
                    and fad.first_adoption_date is not null
                    and joined.reporting_date >= fad.first_adoption_date
                    then 'adopted'
            {% endif %}
            when -- fallback to regular logic
                em.is_observed = true
                and fto.first_time_off_or_time_tracking_date <= joined.reporting_date
                then 'adopted'
            else 'no_adoption'
        end as feature_metric_status,

        case
            {% if is_incremental() %}
                when -- first_adoption_date
                    em.is_observed = true
                    and fad.first_adoption_date is not null
                    and joined.reporting_date >= fad.first_adoption_date
                    then true
            {% endif %}
            when-- fallback to regular logic
                em.is_observed = true
                and fto.first_time_off_or_time_tracking_date <= joined.reporting_date
                then true
            else false
        end as is_observed

    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr'
        left join enablement_metric as em
            on
                joined.organization_id = em.organization_id
                and joined.reporting_date = em.reporting_date
        left join first_time_off_or_time_tracking as fto
            on
                em.organization_id = fto.organization_id
                {% if is_incremental() %}
            left join first_adoption_date as fad
                on
                    joined.organization_id = fad.organization_id
                {% endif %}

),

habit_features_union as (
    {% set habit_activation_features = [
        'deel_hr_custom_fields',
        'deel_hr_custom_reports',
        'deel_hr_dashboards',
        'deel_hr_direct_employee_logins',
        'deel_hr_direct_employee_onboarding',
        'deel_hr_org_chart_adoption',
        'deel_hr_org_chart_usage',
        'deel_hr_org_structure_usage',
        'deel_hr_time_off_usage',
        'deel_hr_time_tracking',
        'deel_hr_workflows_engagement'
    ] %}

    {% for feature in habit_activation_features %}
        {% set model_feature = 'int_pdh_feature_' ~ feature %}

        select
            reporting_date,
            organization_id,
            feature_name,
            metric_category,
            is_observed
        from {{ ref(model_feature) }}

        {% if is_incremental() %}
            where reporting_date >= (
                select coalesce(max(reporting_date), '2015-01-01') --noqa
                from {{ this }}
            )
        {% endif %}

        {% if not loop.last %}
            union all
        {% endif %}
    {% endfor %}
),

habit_features as (
    select
        reporting_date, --noqa
        organization_id, --noqa

        -- Adoption flags for habit activation features
        {% for feature in habit_activation_features %}
            max(case when feature_name = '{{ feature }}' then is_observed end) as {{ feature }}_is_adopted
            {% if not loop.last %},{% endif %}
        {% endfor %},

        -- Sum of habit activation features used in last 30 days
        coalesce(
            {% for feature in habit_activation_features %}
                iff(coalesce({{ feature }}_is_adopted, false), 1, 0)
                {% if not loop.last %}+ {% endif %}
            {% endfor %},
            0
        ) as sum_habit_features_adopted_30d

    from habit_features_union

    where
        metric_category = 'adoption'
        and feature_name in (
            {% for feature in habit_activation_features %}
                '{{ feature }}'{% if not loop.last %}, {% endif %}
            {% endfor %}
        )

    group by reporting_date, organization_id --noqa
),

first_activation_date as (

    select
        organization_id,
        min(reporting_date) as first_habit_date

    from ( --subquery to ensure immutability
        {% if is_incremental() %}
            -- Use historical data from {{ this }} for immutability
            select
                organization_id,
                reporting_date
            from {{ this }}
            where
                metric_category = 'activation'
                and is_observed = true

            union all
        {% endif %}

        -- Fallback to current logic if no previous true status exists
        select
            adopted_metric.organization_id,
            adopted_metric.reporting_date
        from adopted_metric
            left join habit_features
                on
                    adopted_metric.organization_id = habit_features.organization_id
                    and adopted_metric.reporting_date = habit_features.reporting_date
        where
            adopted_metric.is_observed = true
            and habit_features.sum_habit_features_adopted_30d >= 4  -- only include organizations that have adopted at least 4 habit features in the last 30 days
    ) as combined
    group by organization_id
),

activation_metric as (

    select
        joined.reporting_date,
        joined.organization_id,
        pf.category as feature_category,
        pf.feature_name,
        'activation' as metric_category,
        'sum_habit_features_adopted_30d' as metric_name,
        habit_features.sum_habit_features_adopted_30d as metric_value,

        -- Enforce immutability: prioritize first_activation_date, fallback to existing logic
        case
            when
                first_activation_date.first_habit_date is not null
                and joined.reporting_date >= first_activation_date.first_habit_date
                then 'activated'
            when
                am.is_observed = true
                and habit_features.sum_habit_features_adopted_30d >= 4
                then 'activated'
            else 'no_activation'
        end as feature_metric_status, --noqa

        coalesce(
            first_activation_date.first_habit_date is not null
            and joined.reporting_date >= first_activation_date.first_habit_date,
            am.is_observed = true
            and habit_features.sum_habit_features_adopted_30d >= 4,
            false
        ) as is_observed

    from joined
        inner join {{ ref('int_product_features') }} as pf
            on pf.feature_name = 'deel_hr'
        left join adopted_metric as am
            on
                joined.organization_id = am.organization_id
                and joined.reporting_date = am.reporting_date
        left join first_activation_date
            on joined.organization_id = first_activation_date.organization_id
        left join habit_features
            on
                joined.organization_id = habit_features.organization_id
                and joined.reporting_date = habit_features.reporting_date
),

unioned_metrics as (

    select * from engagement_metric

    union all
    
    select * from enablement_metric

    union all

    select * from adopted_metric

    union all

    select * from activation_metric

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id',
        'feature_name', 'metric_category']) }} as unique_key,
        *
    from unioned_metrics
)

select *
from final

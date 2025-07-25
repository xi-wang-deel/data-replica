-- int_deel_hr_engagement.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    transient = false,
    schema = 'deel_hr',
    tags = ['daily'],
    enabled = false
) }}

with product_data_hub as (

    select
        reporting_date,
        organization_id,
        feature_name

    from {{ ref('int_pdh_daily') }}
    where
        is_observed
        and feature_category = 'hr'
        and feature_name not in
        (
            'engagement_stakeholder_seniority_hr',
            'engagement_stakeholder_seniority_finance',
            'deel_hr',
            'deel_hr_features_discovery',
            'deel_hr_org_chart_relationships',
            'deel_hr_workflows_engagement'
        )
    group by all
),

activation_base as (
    -- Step 1: Calculate the base engagement status for each day. This part has no window functions.
    select
        organization_id,
        reporting_date,
        has_habit_moment_on_date,
        sum_habit_features_adopted_30d,
        percentage_workers_on_deel,
        is_percentage_workers_on_deel_above_threshold,
        has_gp_or_hris_active_workers,
        has_used_hris_integration_l90d,
        is_num_habit_features_used_above_threshold,
        iff(
            sum_habit_features_adopted_30d >= 3
            and not has_used_hris_integration_l90d
            and percentage_workers_on_deel >= 0.7
            and has_gp_or_hris_active_workers,
            true,
            false
        ) as is_engaged_with_deel_hr,
        is_meeting_habit_conditions
    from {{ ref('int_deel_hr_activation') }}
    where has_habit_moment_on_date
),

activation_with_previous_state as (
    -- Step 2: Replicate LAG() using a self-join to get the previous day's engagement status.
    -- NOTE: This assumes your data has no gaps in reporting_date. Window functions handle gaps automatically.
    select
        current_day.*,
        iff(
            not current_day.is_engaged_with_deel_hr and previous_day.is_engaged_with_deel_hr,
            true,
            false
        ) as has_lost_engagement,
        iff(
            current_day.is_meeting_habit_conditions and not next_day.is_meeting_habit_conditions,
            true,
            false
        ) as is_last_day_on_habit,
        -- The 'lost_engagement_cause' logic from the original query would also be replicated here
        -- using the columns from the 'current_day' and a CASE statement. (Omitted for brevity).
        case
            when not current_day.has_gp_or_hris_active_workers and previous_day.has_gp_or_hris_active_workers then 'no_hris_gp_workers'
            when current_day.percentage_workers_on_deel < 0.7 and previous_day.percentage_workers_on_deel >= 0.7 then 'insufficient_perc_workers'
            when current_day.has_used_hris_integration_l90d and not previous_day.has_used_hris_integration_l90d then 'used_integration'
            when current_day.sum_habit_features_adopted_30d < 3 and previous_day.sum_habit_features_adopted_30d >= 3 then 'less_features_used'
        end as disengagement_reason,
        iff(
            current_day.is_meeting_habit_conditions and not previous_day.is_meeting_habit_conditions,
            true,
            false
        ) as has_regained_habit_entitlement,
        case
            when not previous_day.has_gp_or_hris_active_workers and current_day.has_gp_or_hris_active_workers then 'added_hris_gp_workers'
            when
                not previous_day.is_percentage_workers_on_deel_above_threshold and current_day.is_percentage_workers_on_deel_above_threshold
                then 'increased_perc_workers'
            when previous_day.has_used_hris_integration_l90d and not current_day.has_used_hris_integration_l90d then 'not_using_integrations'
            when
                not previous_day.is_num_habit_features_used_above_threshold and current_day.is_num_habit_features_used_above_threshold
                then 'more_features_used'
        end as reactivation_reason

    from activation_base as current_day
        left join activation_base as previous_day
            on
                current_day.organization_id = previous_day.organization_id
                and previous_day.reporting_date = dateadd(day, -1, current_day.reporting_date)
        left join activation_base as next_day
            on
                current_day.organization_id = next_day.organization_id
                and next_day.reporting_date = dateadd(day, 1, current_day.reporting_date)
),

lost_habit_events as (
    -- Step 3: Isolate only the churn events.
    select
        organization_id,
        reporting_date as last_habit_date
    from activation_with_previous_state
    where is_last_day_on_habit
),

churn_events as (
    -- Step 3: Isolate only the churn events.
    select
        organization_id,
        reporting_date as disengagement_date
        -- , lost_engagement_cause
    from activation_with_previous_state
    where has_lost_engagement
),

re_engagement_events as (
    -- Step 4: Isolate all re-engagement events.
    select
        organization_id,
        reporting_date as re_engagement_date
    from activation_with_previous_state
    where has_regained_habit_entitlement
),

-- Final Step: Join churns to future re-engagements and find the first one.
churn_and_next_reactivation as (
    select
        ce.organization_id,
        ce.disengagement_date,
        min(ree.re_engagement_date) as reactivation_date,
        max(lhe.last_habit_date) as last_habit_date

    from churn_events as ce
        left join re_engagement_events as ree
            on
                ce.organization_id = ree.organization_id
                and ce.disengagement_date < ree.re_engagement_date  -- Join a churn to ALL future re-engagements
        left join lost_habit_events as lhe
            on
                ce.organization_id = lhe.organization_id
                and ce.disengagement_date > lhe.last_habit_date
    group by all
),

--add CTA dates
churn_intervals as (
    select
        c.organization_id,
        c.disengagement_date,
        c.reactivation_date,
        iff(
            c.reactivation_date is null, row_number() over (partition by c.organization_id, c.reactivation_date order by c.disengagement_date), null
        ) as rn,
        c.last_habit_date,
        act.disengagement_reason,
        reengagement_date.reactivation_reason,
        iff(
            c.reactivation_date <= at_risk_date.reporting_date, null,
            at_risk_date.reporting_date
        ) as at_risk_date,
        iff(
            c.reactivation_date <= churn_date.reporting_date, null,
            churn_date.reporting_date
        ) as churn_date

    from churn_and_next_reactivation as c
        left join activation_with_previous_state as act
            on
                c.organization_id = act.organization_id
                and c.disengagement_date = act.reporting_date
        left join activation_with_previous_state as at_risk_date
            on
                c.organization_id = at_risk_date.organization_id
                and c.disengagement_date = dateadd(day, -31, at_risk_date.reporting_date)
        left join activation_with_previous_state as churn_date
            on
                c.organization_id = churn_date.organization_id
                and c.disengagement_date = dateadd(day, -61, churn_date.reporting_date)
        left join activation_with_previous_state as reengagement_date
            on
                c.organization_id = churn_date.organization_id
                and c.reactivation_date = act.reporting_date
),

features_used_on_current_date as (
    select
        base.organization_id,
        base.disengagement_date,
        current_feat.feature_name
    from churn_intervals as base
    -- get features used on the previous date
        left join product_data_hub as current_feat
            on
                base.organization_id = current_feat.organization_id
                and current_feat.reporting_date
                = (select max(reporting_date) from {{ ref('int_pdh_daily') }})

),

features_used_on_last_engaged_date as (
    select
        base.organization_id,
        base.disengagement_date,
        fuoled.feature_name
    from churn_intervals as base
    -- get features used on the previous date
        left join product_data_hub as fuoled
            on
                base.organization_id = fuoled.organization_id
                and base.last_habit_date = fuoled.reporting_date

),

features_used_on_at_risk_date as (
    select
        base.organization_id,
        base.disengagement_date,
        warn_date_feat.feature_name
    from churn_intervals as base
    -- get features used on the warning date
        left join product_data_hub as warn_date_feat
            on
                base.organization_id = warn_date_feat.organization_id
                and base.at_risk_date = warn_date_feat.reporting_date
    where base.at_risk_date is not null
),

features_with_lost_engagement as (
    -- Find elements in List1Elements that are not in List2Elements
    select
        organization_id,
        disengagement_date,
        feature_name
    from features_used_on_last_engaged_date
    except
    select
        organization_id,
        disengagement_date,
        feature_name
    from features_used_on_at_risk_date
),

features_with_current_lost_engagement as (
    -- Find elements in List1Elements that are not in List2Elements
    select
        organization_id,
        disengagement_date,
        feature_name
    from features_used_on_last_engaged_date
    except
    select
        organization_id,
        disengagement_date,
        feature_name
    from features_used_on_current_date
),

features_used_on_reactivation_date as (
    -- Find elements in List1Elements that are not in List2Elements
    select
        base.organization_id,
        base.disengagement_date,
        react_date_feat.feature_name
    from churn_intervals as base
    -- get features used on the previous date
        left join product_data_hub as react_date_feat
            on
                base.organization_id = react_date_feat.organization_id
                and base.reactivation_date = react_date_feat.reporting_date
    where base.reactivation_date is not null
),

features_reactivated as (
    -- Find elements in List1Elements that are not in List2Elements
    select
        organization_id,
        disengagement_date,
        feature_name
    from features_used_on_reactivation_date
    except
    select
        base.organization_id,
        base.disengagement_date,
        diseng_date_feat.feature_name
    from churn_intervals as base
    -- get features used on the warning date
        left join product_data_hub as diseng_date_feat
            on
                base.organization_id = diseng_date_feat.organization_id
                and base.disengagement_date = diseng_date_feat.reporting_date
    where base.reactivation_date is not null
),

churn_intervals_with_features as (
    select
        c.organization_id,
        c.last_habit_date,
        c.disengagement_date,
        c.disengagement_reason,
        c.reactivation_date,
        c.reactivation_reason,
        c.at_risk_date,
        c.churn_date,
        listagg(distinct features_used_on_last_engaged_date.feature_name, ',') within group (
            order by features_used_on_last_engaged_date.feature_name
        ) as features_used_on_last_engaged_date,
        listagg(distinct features_with_current_lost_engagement.feature_name, ',') within group (
            order by features_with_current_lost_engagement.feature_name)
            as disengaged_features_on_current_date,
        listagg(distinct features_used_on_current_date.feature_name, ',') within group (
            order by features_used_on_current_date.feature_name)
            as features_used_on_current_date,
        count(distinct features_with_current_lost_engagement.feature_name) as number_disengaged_features_on_current_date,
        listagg(distinct features_with_lost_engagement.feature_name, ',') within group (
            order by features_with_lost_engagement.feature_name)
            as disengaged_features_on_at_risk_date,
        listagg(distinct features_used_on_at_risk_date.feature_name, ',') within group (
            order by features_used_on_at_risk_date.feature_name)
            as features_used_on_at_risk_date,
        count(distinct features_with_lost_engagement.feature_name) as number_disengaged_features_on_at_risk_date
    from churn_intervals as c
        left join features_with_current_lost_engagement
            on
                c.organization_id = features_with_current_lost_engagement.organization_id
                and c.disengagement_date = features_with_current_lost_engagement.disengagement_date
        left join features_with_lost_engagement
            on
                c.organization_id = features_with_lost_engagement.organization_id
                and c.disengagement_date = features_with_lost_engagement.disengagement_date
        left join features_used_on_current_date
            on
                c.organization_id = features_used_on_current_date.organization_id
                and c.disengagement_date = features_used_on_current_date.disengagement_date
        left join features_used_on_at_risk_date
            on
                c.organization_id = features_used_on_at_risk_date.organization_id
                and c.disengagement_date = features_used_on_at_risk_date.disengagement_date
        left join features_used_on_last_engaged_date
            on
                c.organization_id = features_used_on_last_engaged_date.organization_id
                and c.disengagement_date = features_used_on_last_engaged_date.disengagement_date
        left join features_reactivated
            on
                c.organization_id = features_reactivated.organization_id
                and c.disengagement_date = features_reactivated.disengagement_date
    --this condition is to avoid duplicate warnings
    where c.rn = 1 or c.reactivation_date is not null
    group by all


),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['ci.disengagement_date', 'ci.organization_id']) }} as unique_key,
        ci.*,
        datediff(day, max(cooldown.at_risk_date), ci.at_risk_date) as days_from_previous_warning
    from churn_intervals_with_features as ci
        left join churn_intervals_with_features
            as cooldown on ci.organization_id = cooldown.organization_id
        and cooldown.at_risk_date is not null
        and ci.disengagement_date > cooldown.disengagement_date
    group by all
)

select * from final

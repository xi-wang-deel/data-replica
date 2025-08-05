-- int_deel_hr_adopters_disengagement_intervals.sql

{{ config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'deel_hr',
    tags = ['daily']
) }}

with product_data_hub as (

    select
        reporting_date,
        organization_id,
        case
            when feature_name = 'deel_hr_custom_fields' then '>10% workers with Custom Fields filled'
            when feature_name = 'deel_hr_org_structure_usage' then 'Org Structure/Worker Relations'
            when feature_name = 'deel_hr_custom_reports' then 'Custom Reports'
            when feature_name = 'deel_hr_direct_employee_offboarding' then 'Direct Employees Offboarded'
            when feature_name = 'deel_hr_time_tracking' then 'Time Tracking'
            when feature_name = 'deel_hr_direct_employee_logins' then 'Direct Employees Logging In'
            when feature_name = 'documents_engagement' then 'Documents'
            when feature_name = 'deel_hr_dashboards' then 'Dashboards'
            when feature_name = 'deel_hr_time_off_usage' then 'New Time Off requests/policies'
            when feature_name = 'deel_hr_org_chart_adoption' then '>5% Workers using Org Chart'
            when feature_name = 'deel_hr_direct_employee_onboarding' then 'Direct Employees Onboarded'
            when feature_name = 'deel_hr_workflows_adoption' then '>=2 Active Workflows'
            when feature_name = 'deel_hr_org_chart_usage' then 'Org Chart'
            when feature_name = 'deel_hr_time_off' then '>20% Workers with Time Off requests last 180 days'
        end as feature_name
    from {{ ref('int_pdh_daily') }}
    where
        is_observed
        and feature_category = 'hr'
        and feature_category = 'adoption'
        and feature_name in
        (
            'deel_hr_custom_fields',
            'deel_hr_org_structure_usage',
            'deel_hr_custom_reports',
            'deel_hr_direct_employee_offboarding',
            'deel_hr_time_tracking',
            'deel_hr_direct_employee_logins',
            'documents_engagement',
            'deel_hr_dashboards',
            'deel_hr_time_off_usage',
            'deel_hr_org_chart_adoption',
            'deel_hr_direct_employee_onboarding',
            'deel_hr_workflows_adoption',
            'deel_hr_org_chart_usage',
            'deel_hr_time_off'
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
            and percentage_workers_on_deel >= 0.5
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
            when current_day.percentage_workers_on_deel < 0.5 and previous_day.percentage_workers_on_deel >= 0.5 then 'insufficient_perc_workers'
            when current_day.has_used_hris_integration_l90d and not previous_day.has_used_hris_integration_l90d then 'used_integration'
            when current_day.sum_habit_features_adopted_30d < 3 and previous_day.sum_habit_features_adopted_30d >= 3 then 'less_features_used'
        end as engagement_decrease_reason,
        case
            when engagement_decrease_reason = 'no_hris_gp_workers' then dateadd(day, 7, current_day.reporting_date)
            when engagement_decrease_reason = 'insufficient_perc_workers' then dateadd(day, 31, current_day.reporting_date)
            when engagement_decrease_reason = 'used_integration' then dateadd(day, 7, current_day.reporting_date)
            when engagement_decrease_reason = 'less_features_used' then dateadd(day, 31, current_day.reporting_date)
        end as at_risk_date,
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
        end as reengagement_reason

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
        reporting_date as engagement_decrease_date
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
        ce.engagement_decrease_date,
        min(ree.re_engagement_date) as reengaged_date,
        max(lhe.last_habit_date) as last_habit_date

    from churn_events as ce
        left join re_engagement_events as ree
            on
                ce.organization_id = ree.organization_id
                and ce.engagement_decrease_date < ree.re_engagement_date
        left join lost_habit_events as lhe
            on
                ce.organization_id = lhe.organization_id
                and ce.engagement_decrease_date > lhe.last_habit_date
    group by all
),

--add CTA dates
churn_intervals as (
    select
        c.organization_id,
        c.engagement_decrease_date,
        c.reengaged_date,
        row_number() over (partition by c.organization_id, c.reengaged_date order by c.engagement_decrease_date) as rn,
        c.last_habit_date,
        act.engagement_decrease_reason,
        reengagement.reengagement_reason,
        -- invalidating the at_risk_date if the org gets re engaged before then
        iff(
            c.reengaged_date is not null
            and c.reengaged_date <= act.at_risk_date, null, act.at_risk_date
        ) as at_risk_date,
        iff(
            c.reengaged_date <= disengaged.reporting_date, null,
            disengaged.reporting_date
        ) as disengaged_date

    from churn_and_next_reactivation as c
        left join activation_with_previous_state as act
            on
                c.organization_id = act.organization_id
                and c.engagement_decrease_date = act.reporting_date
        -- after 31 days from at_risk_date, we mark the org as disengaged
        left join activation_with_previous_state as disengaged
            on
                c.organization_id = disengaged.organization_id
                and act.at_risk_date = dateadd(day, -30, disengaged.reporting_date)
        left join activation_with_previous_state as reengagement
            on
                c.organization_id = reengagement.organization_id
                and c.reengaged_date = reengagement.reporting_date
),

features_used_on_current_date as (
    select
        base.organization_id,
        base.engagement_decrease_date,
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
        base.engagement_decrease_date,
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
        base.engagement_decrease_date,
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
        engagement_decrease_date,
        feature_name
    from features_used_on_last_engaged_date
    except
    select
        organization_id,
        engagement_decrease_date,
        feature_name
    from features_used_on_at_risk_date
),

features_with_current_lost_engagement as (
    -- Find elements in List1Elements that are not in List2Elements
    select
        organization_id,
        engagement_decrease_date,
        feature_name
    from features_used_on_last_engaged_date
    except
    select
        organization_id,
        engagement_decrease_date,
        feature_name
    from features_used_on_current_date
),

features_used_on_reengaged_date as (
    -- Find elements in List1Elements that are not in List2Elements
    select
        base.organization_id,
        base.engagement_decrease_date,
        react_date_feat.feature_name
    from churn_intervals as base
    -- get features used on the previous date
        left join product_data_hub as react_date_feat
            on
                base.organization_id = react_date_feat.organization_id
                and base.reengaged_date = react_date_feat.reporting_date
    where base.reengaged_date is not null
),

features_reactivated as (
    -- Find elements in List1Elements that are not in List2Elements
    select
        organization_id,
        engagement_decrease_date,
        feature_name
    from features_used_on_reengaged_date
    except
    select
        base.organization_id,
        base.engagement_decrease_date,
        diseng_date_feat.feature_name
    from churn_intervals as base
    -- get features used on the warning date
        left join product_data_hub as diseng_date_feat
            on
                base.organization_id = diseng_date_feat.organization_id
                and base.engagement_decrease_date = diseng_date_feat.reporting_date
    where base.reengaged_date is not null
),

syncs as (
    select
        organization_id,
        listagg(distinct integration_name, ',') within group (order by integration_name) as integration_name,
        listagg(distinct sync_item, ',') within group (order by sync_item) as sync_items,
        sync_created_at::date as sync_date,
        count(sync_id) as synced_elements
    from {{ ref('int_integration_syncs') }}
    where
        integration_category = 'hris'
        and sync_item <> 'sync_test'
        and is_synced
        and sync_created_at > '2025-01-01'
    group by all
),

churn_intervals_with_features as (
    select
        c.organization_id,
        c.last_habit_date,
        c.engagement_decrease_date,
        c.engagement_decrease_reason,
        c.reengaged_date,
        c.reengagement_reason,
        c.at_risk_date,
        c.disengaged_date,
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
        count(distinct features_with_lost_engagement.feature_name) as number_disengaged_features_on_at_risk_date,
        listagg(distinct features_reactivated.feature_name, ',') within group (
            order by features_reactivated.feature_name)
            as reengaged_features_on_reengaged_date,
        count(distinct features_reactivated.feature_name) as number_reengaged_features_on_reengaged_date,
        syncs.integration_name as integration_used_on_engagement_decrease_date,
        syncs.sync_items as integration_items_synced_on_engagement_decrease_date,
        syncs.synced_elements as number_integration_elements_synced_on_engagement_decrease_date,
        max(last_sync.sync_date) as latest_hris_integration_sync_date,
        datediff(day, latest_hris_integration_sync_date, coalesce(c.reengaged_date, current_date)) as number_days_last_sync_to_reengaged_date_or_now,
        max_by(last_sync.integration_name, last_sync.sync_date) as latest_hris_integration_sync_used
    from churn_intervals as c
        left join features_with_current_lost_engagement
            on
                c.organization_id = features_with_current_lost_engagement.organization_id
                and c.engagement_decrease_date = features_with_current_lost_engagement.engagement_decrease_date
        left join features_with_lost_engagement
            on
                c.organization_id = features_with_lost_engagement.organization_id
                and c.engagement_decrease_date = features_with_lost_engagement.engagement_decrease_date
        left join features_used_on_current_date
            on
                c.organization_id = features_used_on_current_date.organization_id
                and c.engagement_decrease_date = features_used_on_current_date.engagement_decrease_date
        left join features_used_on_at_risk_date
            on
                c.organization_id = features_used_on_at_risk_date.organization_id
                and c.engagement_decrease_date = features_used_on_at_risk_date.engagement_decrease_date
        left join features_used_on_last_engaged_date
            on
                c.organization_id = features_used_on_last_engaged_date.organization_id
                and c.engagement_decrease_date = features_used_on_last_engaged_date.engagement_decrease_date
        left join features_reactivated
            on
                c.organization_id = features_reactivated.organization_id
                and c.engagement_decrease_date = features_reactivated.engagement_decrease_date
        left join syncs
            on
                c.engagement_decrease_reason = 'used_integration' and c.organization_id = syncs.organization_id
                and c.engagement_decrease_date = syncs.sync_date
        left join syncs as last_sync
            on
                c.organization_id = last_sync.organization_id
                and last_sync.sync_date between c.engagement_decrease_date and coalesce(c.reengaged_date, current_date)
    --this condition is to avoid duplicate warnings / overlapping intervals
    where c.rn = 1
    group by all


),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['ci.engagement_decrease_date', 'ci.organization_id']) }} as unique_key,
        ci.*,
        datediff(day, max(cooldown.at_risk_date), ci.at_risk_date) as days_from_previous_warning
    from churn_intervals_with_features as ci
        left join churn_intervals_with_features
            as cooldown on ci.organization_id = cooldown.organization_id
        and cooldown.at_risk_date is not null
        and ci.engagement_decrease_date > cooldown.engagement_decrease_date

    group by all
)

select * from final

-- int_organization_engagement_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with retention_organization_spine as ( -- Defines the same spine as the retention model, but daily
    select
        dd.date as reporting_date,
        dd.is_week_last_day_or_now,
        dd.is_month_last_day_or_now,
        dd.is_quarter_last_day_or_now,
        dd.is_year_last_day_or_now,
        rm.organization_id,
        rm.saas_revenue_activity_type,
        rm.is_active_end_of_month as is_active_in_month
    from {{ ref('int_retention_organization_monthly') }} as rm
        left join {{ ref('int_date') }} as dd
            on rm.reporting_month = date_trunc('month', dd.date)
    where dd.date < current_date
),

order_forms as (
    select
        dd.date as reporting_date,
        oo.organization_id,
        max(oo.order_form_end_date) as latest_order_form_end_date,
        true as has_order_form
    from {{ ref('int_order_forms') }} as oo
        left join {{ ref('int_date') }} as dd
            on
                oo.order_form_start_date <= dd.date
                and oo.order_form_end_date >= dd.date
    group by 1, 2
),

golden_deel as ( -- Checks if org is golden each day
    select
        observed_date as reporting_date,
        organization_id,
        is_golden_organization,
        total_points,
        golden_threshold
    from {{ ref('int_golden_deel_history_deduped') }}
),

daily_csm_owner as (
    select
        isad.organization_id,
        isad.account_id,
        isad.partition_date,
        isad.account_csm_id,
        lower(isud.name) as account_csm_name,
        isud.email as account_csm_email
    from
        {{ ref('int_salesforce_accounts_daily') }} as isad
        left join {{ ref('int_salesforce_users_daily') }} as isud
            on
                isad.account_csm_id = isud.user_id
                and isad.partition_date = isud.partition_date
),

activities_union as ( -- Get the Gainsight activities related to the disengaged clients definition
    select
        organization_id,
        max(activity_date) as last_activity_date,
        max(case when type_name = 'Meeting' then activity_date end) as last_meeting_activity_date,
        max(case when type_name != 'Email' then activity_date end) as last_non_email_activity_date,
        max(case when type_name in ('Email', 'Slack/WhatsApp') then activity_date end) as last_low_engagement_activity_date,
        max(case when type_name not in ('Email', 'Slack/WhatsApp') then activity_date end) as last_high_engagement_activity_date

    from {{ ref('int_gainsight_activity_timeline') }}

    where
        type_name in ( -- Event types defined in the Disengaged Clients definition
            'Meeting', 'Email', 'Call',
            'Client Business Review',
            'Success Plan & Meeting',
            'Client Visit', 'Slack/WhatsApp'
        )
    group by 1

    union all

    select
        izsdt.ticket_linked_organization_id as organization_id,
        max(izsdt.created_at::date) as last_activity_date,
        max(izsdt.created_at::date) as last_meeting_activity_date,
        max(izsdt.created_at::date) as last_non_email_activity_date,
        null as last_low_engagement_activity_date,
        null as last_high_engagement_activity_date

    from
        {{ ref('int_zendesk_support_deel__tickets') }} as izsdt
        inner join daily_csm_owner as dco
            on
                izsdt.organization_id = dco.organization_id
                and izsdt.created_at::date = dco.partition_date
                -- we can only take into account ZD tickets if the client was assigned to Pooled Scale at the time the ticket was created
                and dco.account_csm_name = 'csm urgent assist'

    group by 1

    union all

    select
        -- Get the gong calls activities
        do.organization_id,
        max(conv.conversation_start_date) as last_activity_date,
        max(case when conv.is_meeting then conv.conversation_start_date end) as last_meeting_activity_date,
        max(conv.conversation_start_date) as last_non_email_activity_date,
        null as last_low_engagement_activity_date,
        max(conv.conversation_start_date) as last_high_engagement_activity_date
    from {{ ref('int_gong_conversations') }} as conv
        left join {{ ref('stg_gong_data_cloud__conversation_contexts') }} as cont
            on
                cont.conversation_key = coalesce(conv.conversation_key, conv.meeting_key)
                and cont.object_type = 'account'
        left join {{ ref('base_organization') }} as do
            on cont.object_id = do.account_id
    where
        conv.only_deel_attendees = false
        and conv.number_of_attendees > 1
        and conv.call_duration_minutes is not null
    group by 1
),

activities as (
    select
        organization_id,
        max(last_activity_date) as last_activity_date,
        max(last_meeting_activity_date) as last_meeting_activity_date,
        max(last_non_email_activity_date) as last_non_email_activity_date,
        max(last_low_engagement_activity_date) as last_low_engagement_activity_date,
        max(last_high_engagement_activity_date) as last_high_engagement_activity_date

    from activities_union

    group by 1
),

revenue_monthly_product_filter as (
    select
        reporting_month,
        organization_id,
        primary_product_code,
        saas_revenue_usd
    from {{ ref('int_organization_revenue_monthly') }}
    where
        primary_product_code not in ('no_primary_product_attributed', 'lp', 'pyg')
        and saas_revenue_usd > 0
),

revenue_monthly as ( -- Monthly revenue and number of rev generating primary products
    select
        reporting_month,
        organization_id,
        count(distinct primary_product_code) as num_saas_primary_products_m0,
        listagg(distinct primary_product_code, ' | ') within group (order by 1) as saas_primary_product_codes_m0,
        coalesce(sum(saas_revenue_usd), 0) as saas_revenue_usd_m0
    from revenue_monthly_product_filter
    group by 1, 2
),

gainsight_snapshot as ( -- Used to get CS segment before Gainsight daily snapshots started
    select
        organization_id,
        partition_date,
        csm_segment as csm_client_segment,
        slack_channel_id,
        csm_journey
    from {{ ref('int_gs_company_history') }}
),

first_gainsight_snapshot as (
    select
        organization_id,
        min(partition_date) as first_partition_date
    from gainsight_snapshot
    group by 1
),

first_gainsight_snapshot_enriched as (
    select
        gainsight_snapshot.organization_id,
        gainsight_snapshot.csm_client_segment,
        gainsight_snapshot.slack_channel_id,
        gainsight_snapshot.csm_journey,
        first_gainsight_snapshot.first_partition_date
    from gainsight_snapshot
        inner join first_gainsight_snapshot
            on
                gainsight_snapshot.organization_id = first_gainsight_snapshot.organization_id
                and gainsight_snapshot.partition_date = first_gainsight_snapshot.first_partition_date
),

daily_clients as ( -- Joins org daily spine to GS clients history
    select
        ros.*,
        case
            when ros.reporting_date < fgs.first_partition_date then fgs.csm_client_segment
            else gch.csm_client_segment
        end as csm_client_segment,
        case
            when ros.reporting_date < fgs.first_partition_date then fgs.slack_channel_id
            else gch.slack_channel_id
        end is not null as has_slack_channel,
        coalesce(gch.csm_journey, fgs.csm_journey) as csm_journey,
        coalesce(gch.csm_journey = 'escalations only', false) as is_escalations_only
    from retention_organization_spine as ros
        left join gainsight_snapshot as gch
            on
                ros.organization_id = gch.organization_id
                and ros.reporting_date = gch.partition_date
        left join first_gainsight_snapshot_enriched as fgs
            on
                ros.organization_id = fgs.organization_id
),

daily_clients_segment_lagged as ( -- Takes the last available segment if a GS snapshot is unavailable for the reporting date
    select
        *,
        coalesce(
            csm_client_segment,
            lag(csm_client_segment) ignore nulls over (partition by organization_id order by reporting_date)
        ) as csm_client_segment_at_date
    from daily_clients
),

daily_clients_with_activities_and_owners as ( -- Joins daily clients with GS activities
    select
        dc.*,
        -- csm owner
        coalesce(co.account_csm_id, co_fallback.account_csm_id) as account_csm_id,
        coalesce(co.account_csm_name, co_fallback.account_csm_name) as account_csm_name,
        coalesce(co.account_csm_email, co_fallback.account_csm_email) as account_csm_email,
        coalesce(co.account_csm_name, co_fallback.account_csm_name, 'other') in ('csm urgent assist') as is_csm_scaled_pooled,
        -- activities
        ac.last_activity_date,
        ac.last_meeting_activity_date,
        ac.last_non_email_activity_date,
        ac.last_high_engagement_activity_date,
        ac.last_low_engagement_activity_date,
        datediff('day', ac.last_activity_date, dc.reporting_date) as days_since_last_activity,
        datediff('day', ac.last_meeting_activity_date, dc.reporting_date) as days_since_last_meeting_activity,
        datediff('day', ac.last_non_email_activity_date, dc.reporting_date) as days_since_last_non_email_activity,
        datediff('day', ac.last_low_engagement_activity_date, dc.reporting_date) as days_since_last_low_engagement_activity,
        datediff('day', ac.last_high_engagement_activity_date, dc.reporting_date) as days_since_last_high_engagement_activity,
        ac.last_activity_date is null as had_no_activity,
        (
            ac.last_high_engagement_activity_date is not null
            and ac.last_high_engagement_activity_date = ac.last_activity_date
        ) as is_last_activity_high_engagement,
        -- dates
        case
            when date_trunc('month', dc.reporting_date) = date_trunc('month', current_date)
                then date_trunc('month', dc.reporting_date) - interval '1 month'
            else date_trunc('month', dc.reporting_date)
        end as adjusted_month
    from daily_clients_segment_lagged as dc
        left join activities as ac
            on
                dc.organization_id = ac.organization_id
        left join daily_csm_owner as co
            on
                dc.organization_id = co.organization_id
                and dc.reporting_date = co.partition_date
        left join daily_csm_owner as co_fallback -- Take previous day as fallback in case daily snapshot fails
            on
                dc.organization_id = co_fallback.organization_id
                and dc.reporting_date - interval '1 day' = co_fallback.partition_date
),

lagged_revenue_monthly as ( -- Check revenues and products for a 12-month window or first month of less than 12
    select
        *,
        lag(saas_revenue_usd_m0) over (partition by organization_id order by reporting_month) as saas_revenue_usd_m1,
        -- Uses `first_value` because in case the org doesn't have the full window yet, we take from its first available month
        first_value(num_saas_primary_products_m0)
            over (
                partition by organization_id
                order by reporting_month
                rows between 12 preceding and current row
            ) as num_saas_primary_products_window_start,
        first_value(saas_revenue_usd_m0)
            over (
                partition by organization_id
                order by reporting_month
                rows between 12 preceding and current row
            ) as saas_revenue_usd_window_start,
        case
            when saas_revenue_usd_window_start = 0
                then sign(saas_revenue_usd_m0)
            else div0(saas_revenue_usd_m0, saas_revenue_usd_window_start) - 1
        end as saas_growth,
        num_saas_primary_products_m0 - num_saas_primary_products_window_start as num_saas_primary_products_added,
        num_saas_primary_products_m0 - num_saas_primary_products_window_start > 0 as has_new_saas_primary_product_added,
        saas_growth > 0.25 as has_saas_expansion -- 25% growth as defined by Luke, Head of CS
    from revenue_monthly
),

daily_client_engagement_base as ( -- Defines required fields on Org daily used for the engagement status classification
    select
        dc.*,
        -- order form
        coalesce(os.has_order_form, false) as has_order_form,
        os.latest_order_form_end_date,
        -- revenue
        coalesce(rm.has_new_saas_primary_product_added, false) as has_new_saas_primary_product_added,
        coalesce(rm.has_saas_expansion, false) as has_saas_expansion,
        rm.saas_revenue_usd_m0,
        rm.saas_revenue_usd_m1,
        rm.saas_growth as saas_revenue_growth_in_window,
        rm.num_saas_primary_products_added,
        nullif(rm.saas_primary_product_codes_m0, '') as saas_primary_product_codes_m0,
        -- golden
        coalesce(gd.is_golden_organization, gd_fallback.is_golden_organization, false) as is_golden_organization,
        coalesce(gd.total_points, gd_fallback.total_points) as total_golden_points,
        coalesce(gd.golden_threshold, gd_fallback.golden_threshold) as golden_threshold,
        -- engagement
        case
            when dc.csm_client_segment_at_date like '% l1' then 15
            when
                dc.csm_client_segment_at_date like '% l2'
                and coalesce(rm.saas_revenue_usd_m1, 0) * 12 >= 25000 then 30
            else 45
        end as engagement_window_length,
        case
            when dc.csm_client_segment_at_date like '%l1%' then 14
            when dc.csm_client_segment_at_date like '%l2%' then 30
            else 90
        end as engagement_cadence_window_days,
        dc.days_since_last_activity / nullif(engagement_cadence_window_days, 0) as activity_delay_ratio,
        dc.days_since_last_high_engagement_activity / nullif(engagement_cadence_window_days, 0) as high_engagement_activity_delay_ratio

    from
        daily_clients_with_activities_and_owners as dc
        left join order_forms as os
            on
                dc.organization_id = os.organization_id
                and dc.reporting_date = os.reporting_date
        left join golden_deel as gd
            on
                dc.organization_id = gd.organization_id
                and dc.reporting_date = gd.reporting_date
        left join golden_deel as gd_fallback -- Fallback to day before if the GD daily snpshot fails
            on
                dc.organization_id = gd_fallback.organization_id
                and dc.reporting_date - interval '1 day' = gd_fallback.reporting_date
        left join lagged_revenue_monthly as rm
            on
                dc.organization_id = rm.organization_id
                and dc.adjusted_month = rm.reporting_month
),

is_deel_advocate_flag as (
    select
        reporting_month,
        organization_id,
        true as is_deel_advocate
    from {{ ref('int_organization_product_features_usage_monthly') }}
    where
        feature_name = 'deel_advocate'
        and adoption_status = 'adopted'
),

daily_client_engagement_base_enriched as ( -- Defines engagement level booleans
    select
        base.*,
        coalesce(daf.is_deel_advocate, false) as is_deel_advocate,
        base.golden_threshold - base.total_golden_points as total_points_to_golden,
        base.engagement_window_length - base.days_since_last_activity as engagement_window_remaining,
        (
            base.is_active_in_month
            and not base.has_slack_channel
            and coalesce(
                base.days_since_last_activity > base.engagement_window_length,
                true -- Default to true if no activity is found in GS
            )
        ) as is_disengaged,
        (
            base.is_active_in_month
            and not base.has_slack_channel
            and not is_disengaged
            and coalesce(
                base.days_since_last_non_email_activity > base.engagement_window_length,
                true -- Default to true if no activity is found in GS
            )
        ) as is_low_engagement,
        (
            base.is_active_in_month
            and not is_disengaged
            and not is_low_engagement
        ) as is_high_engagement,
        (
            not base.has_slack_channel
            and engagement_window_remaining between 1 and 7
        ) as is_almost_disengaged,
        case
            when not base.is_active_in_month
                then 'not_active'
            when not is_disengaged and base.is_golden_organization and base.has_saas_expansion and base.has_new_saas_primary_product_added
                then 'golden_expanding'
            when not is_disengaged and base.is_golden_organization and base.has_saas_expansion
                then 'golden_growing'
            when not is_disengaged and base.is_golden_organization
                then 'golden_flat'
            when is_high_engagement
                then 'high_engagement'
            when is_low_engagement
                then 'low_engagement'
            when is_disengaged
                then 'disengaged'
        end as client_engagement_status,
        framework.framework_status as csm_engagement_framework_status,
        framework.framework_score as csm_engagement_framework_score,
        case
            -- No activity ever: 0 points
            when base.had_no_activity then 0
            -- Last activity has more than 100% delay and is low engagement: 0 points
            when base.activity_delay_ratio > 2 and not base.is_last_activity_high_engagement then 0
            -- Last activity has more than 100% delay and is high engagement: 1 point
            when base.activity_delay_ratio > 2 and base.is_last_activity_high_engagement then 1
            -- Last activity has less than 100% delay and is low engagement: 1 point
            when base.activity_delay_ratio <= 2 and not base.is_last_activity_high_engagement then 1
            -- Last activity has 50-100% delay and is high engagement: 2 points
            when base.high_engagement_activity_delay_ratio > 1.5 then 2
            -- Last activity has 0-50% delay and is high engagement: 3 points
            when base.high_engagement_activity_delay_ratio <= 1.5 and base.high_engagement_activity_delay_ratio > 1 then 3
            -- Last activity has no delay and is high engagement: 4 points
            when base.high_engagement_activity_delay_ratio <= 1 then 4
        end as csm_engagement_cadence_score

    from
        daily_client_engagement_base as base
        left join {{ ref('cs_engagement_framework') }} as framework
            on
                base.has_order_form = framework.has_order_form
                and client_engagement_status = framework.framework_engagement
        left join is_deel_advocate_flag as daf
            on
                date_trunc('month', base.reporting_date) = daf.reporting_month
                and base.organization_id = daf.organization_id
),

final as ( -- Classify the engagement status on daily level
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id']) }} as unique_key,
        organization_id,
        account_csm_id,

        -- Strings
        csm_journey,
        csm_client_segment_at_date,
        account_csm_name,
        account_csm_email,
        saas_primary_product_codes_m0,
        client_engagement_status,
        csm_engagement_framework_status,

        -- Numerics
        engagement_window_length,
        engagement_cadence_window_days,
        days_since_last_activity,
        days_since_last_meeting_activity,
        days_since_last_non_email_activity,
        days_since_last_high_engagement_activity,
        days_since_last_low_engagement_activity,
        total_golden_points,
        total_points_to_golden,
        saas_revenue_growth_in_window,
        num_saas_primary_products_added,
        csm_engagement_framework_score,
        csm_engagement_cadence_score,

        -- Booleans
        is_week_last_day_or_now::boolean as is_week_last_day_or_now,
        is_month_last_day_or_now::boolean as is_month_last_day_or_now,
        is_quarter_last_day_or_now::boolean as is_quarter_last_day_or_now,
        is_year_last_day_or_now::boolean as is_year_last_day_or_now,
        is_active_in_month,
        is_almost_disengaged,
        is_disengaged,
        is_low_engagement,
        is_high_engagement,
        is_golden_organization,
        has_slack_channel,
        is_escalations_only,
        is_csm_scaled_pooled,
        has_new_saas_primary_product_added,
        has_saas_expansion,
        has_order_form,
        is_deel_advocate,

        -- Dates
        reporting_date,
        last_activity_date,
        last_meeting_activity_date,
        last_non_email_activity_date,
        last_high_engagement_activity_date,
        last_low_engagement_activity_date,
        latest_order_form_end_date

    from daily_client_engagement_base_enriched
)

select * from final

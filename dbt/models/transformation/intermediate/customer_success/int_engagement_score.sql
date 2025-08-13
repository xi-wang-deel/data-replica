-- int_engagement_score.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with cs_base as (
    select *
    from {{ ref('int_cs_base') }}
),

order_forms as (
    select
        dd.date as reporting_date,
        oo.organization_id,
        max(oo.order_form_end_date) as latest_order_form_end_date,
        true as has_order_form
    from {{ ref('int_order_forms') }} as oo
        inner join {{ ref('int_date') }} as dd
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

activities as (
    select
        organization_id,
        greatest(
            last_cs_activity_date,
            last_scaled_pool_zendesk_ticket_created_at,
            last_gong_call_start_date
        ) as last_activity_date,
        max(last_meeting_cs_activity_date) as last_meeting_activity_date,
        max(last_non_email_cs_activity_date) as last_non_email_activity_date,
        max(last_low_engagement_cs_activity_date) as last_low_engagement_activity_date,
        max(last_high_engagement_cs_activity_date) as last_high_engagement_activity_date,
        max(last_cs_director_activity_date) as last_director_activity_date,
        max(last_cs_manager_activity_date) as last_manager_activity_date,
        max(last_cs_csm_activity_date) as last_csm_activity_date,
    from {{ ref('int_client_intelligence_account') }}
    group by 1, 2
),

daily_clients_with_activities as (
    select
        cb.*,
        -- activities
        ac.last_activity_date,
        ac.last_meeting_activity_date,
        ac.last_non_email_activity_date,
        ac.last_low_engagement_activity_date,
        ac.last_high_engagement_activity_date,
        -- executive engagement
        case 
            when cb.csm_segment like '%l1%' then last_director_activity_date
            when cb.csm_segment like '%l2%' then last_manager_activity_date
            when cb.csm_segment like '%l3%' then last_csm_activity_date
        end as last_executive_engagement_activity_date,
        last_executive_engagement_activity_date is not null has_exec_engagement,
        -- date diff
        datediff('day', ac.last_activity_date, cb.reporting_date) as days_since_last_activity,
        datediff('day', ac.last_meeting_activity_date, cb.reporting_date) as days_since_last_meeting_activity,
        datediff('day', ac.last_non_email_activity_date, cb.reporting_date) as days_since_last_non_email_activity,
        datediff('day', ac.last_low_engagement_activity_date, cb.reporting_date) as days_since_last_low_engagement_activity,
        datediff('day', ac.last_high_engagement_activity_date, cb.reporting_date) as days_since_last_high_engagement_activity,
        datediff('day', last_executive_engagement_activity_date, cb.reporting_date) as days_since_last_exec_activity,
        case
            when date_trunc('month', cb.reporting_date) = date_trunc('month', current_date)
                then date_trunc('month', cb.reporting_date) - interval '1 month'
            else date_trunc('month', cb.reporting_date)
        end as adjusted_month
    from cs_base as cb
        left join activities as ac
            on cb.organization_id = ac.organization_id
),

revenue_monthly as (
    select
        reporting_month,
        organization_id,
        coalesce(sum(saas_revenue_usd), 0) as saas_revenue_usd_m0,
        sum(prev_saas_revenue_usd_1mth) as saas_revenue_usd_m1,
        coalesce(saas_revenue_usd_m1, 0) * 12 as annualized_mrr,
        listagg(distinct primary_product_code, ' | ') within group (order by 1) as saas_primary_product_codes_m0
    from {{ ref('int_retention_organization_product_monthly') }}
    where
        primary_product_code not in ('no_primary_product_attributed', 'lp', 'pyg')
    group by 1, 2
    having sum(saas_revenue_usd) > 0
),

retention_org_monthly as (
    select
        reporting_month,
        organization_id,
        case
            when saas_revenue_core_products_usd_12m = 0
                then sign(saas_revenue_core_products_usd_0m)
            else div0(saas_revenue_core_products_usd_0m, saas_revenue_core_products_usd_12m) - 1
        end as saas_growth,
        num_saas_core_primary_products_0m - num_saas_core_primary_products_12m as num_saas_primary_products_added,
        num_saas_core_primary_products_0m - num_saas_core_primary_products_12m > 0 as has_new_saas_primary_product_added,
        saas_growth > 0.25 as has_saas_expansion -- 25% growth as defined by Luke, Head of CS
    from {{ ref('int_retention_organization_monthly') }}
),

daily_client_engagement_base as ( -- Defines required fields on Org daily used for the engagement status classification
    select
        dc.*,
        -- order form
        coalesce(os.has_order_form, false) as has_order_form,
        os.latest_order_form_end_date,
        -- revenue
        coalesce(rom.has_new_saas_primary_product_added, false) as has_new_saas_primary_product_added,
        coalesce(rom.has_saas_expansion, false) as has_saas_expansion,
        rm.saas_revenue_usd_m0,
        rm.saas_revenue_usd_m1,
        rom.saas_growth as saas_revenue_growth_in_window,
        rom.num_saas_primary_products_added,
        nullif(rm.saas_primary_product_codes_m0, '') as saas_primary_product_codes_m0,
        -- golden
        gd.is_golden_organization,
        gd.total_points as total_golden_points,
        gd.golden_threshold,
        -- engagement
        case
            when dc.csm_segment like '% l1' then 15
            when
                dc.csm_segment like '% l2' and rm.annualized_mrr >= 25000 then 30
            else 45
        end as engagement_window_length
    from daily_clients_with_activities as dc
        left join order_forms as os
            on
                dc.organization_id = os.organization_id
                and dc.reporting_date = os.reporting_date
        left join golden_deel as gd
            on
                dc.organization_id = gd.organization_id
                and dc.reporting_date = gd.reporting_date
        left join revenue_monthly as rm
            on
                dc.organization_id = rm.organization_id
                and dc.adjusted_month = rm.reporting_month
        left join retention_org_monthly as rom
            on
                dc.organization_id = rom.organization_id
                and dc.adjusted_month = rom.reporting_month
),

daily_engagement as ( -- Defines engagement level booleans
    select
        base.*,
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
        base.reporting_date >= '2025-01-01'
        or coalesce(base.csm_segment, '') not ilike '%scale%'
            as is_portfolio_eligible_current,
        base.account_csm_name = 'csm urgent assist'
        or not base.is_escalations_only
            as is_portfolio_engaged_current
    from daily_client_engagement_base as base
        left join {{ ref('cs_engagement_framework') }} as framework
            on
                base.has_order_form = framework.has_order_form
                and client_engagement_status = framework.framework_engagement
),

daily_engagement_quarterly as (
    select
        organization_id,
        account_csm_id as account_csm_id_end_last_quarter,
        reporting_date as date_end_last_quarter,
        date_trunc('quarter', reporting_date + interval '1 day') as reporting_quarter, -- Adds a day to report on the following quarter
        is_escalations_only as was_escalations_only_end_last_quarter,
        is_csm_scaled_pooled as was_csm_scaled_pooled_end_last_quarter,
        account_csm_name as account_csm_name_end_last_quarter,
        coalesce(account_csm_name_end_last_quarter, 'other') as last_quarter_csm_name,
        csm_engagement_framework_status as csm_engagement_framework_status_end_last_quarter,
        csm_engagement_framework_score as target_baseline_csm_engagement_framework_score,
        csm_segment as csm_client_segment_end_last_quarter,
        date_end_last_quarter >= '2024-12-31'
        or coalesce(csm_client_segment_end_last_quarter, '') not ilike '%scale%'
            as is_portfolio_eligible_previous,
        account_csm_name_end_last_quarter = 'csm urgent assist'
        or not was_escalations_only_end_last_quarter
            as is_portfolio_engaged_previous
    from
        daily_engagement
    where
        reporting_date = last_day(reporting_date, 'QUARTER') -- Reports last day of the quarter
        and is_active_in_month
),

final as (
    select
        -- PK
        {{ dbt_utils.generate_surrogate_key(['de.reporting_date', 'de.organization_id']) }} as unique_key,
        -- IDs
        de.organization_id,
        de.account_csm_id,
        deq.account_csm_id_end_last_quarter,
        -- Strings
        de.csm_journey,
        de.csm_segment,
        de.client_engagement_status,
        de.account_csm_email,
        de.account_csm_job_title,
        de.cs_role,
        de.saas_primary_product_codes_m0,
        de.csm_engagement_framework_status,
        deq.csm_engagement_framework_status_end_last_quarter,
        deq.csm_client_segment_end_last_quarter,
        -- If the CSM ID is null or corresponds to 'Scaled Pooled' or 'CSM Team', we cannot assign a job title and the score target level must be specific to such groups
        case
            when de.csm_target_group != 'assigned' then ''
            else de.account_csm_job_title
        end as account_csm_job_title_end_last_quarter,
        case
            when de.csm_target_group != 'assigned' then de.csm_target_group
            else iff(de.cs_role in ('senior_csm', 'csm', 'associate_csm'), de.cs_role, 'senior_csm')
        end as engagement_score_target_level,
        -- Numerics
        de.engagement_window_length,
        de.days_since_last_activity,
        de.days_since_last_non_email_activity,
        de.days_since_last_meeting_activity,
        de.days_since_last_high_engagement_activity,
        de.days_since_last_low_engagement_activity,
        de.days_since_last_exec_activity,
        de.csm_engagement_framework_score,
        coalesce(deq.target_baseline_csm_engagement_framework_score, 0) as target_baseline_csm_engagement_framework_score,
        de.total_golden_points,
        de.total_points_to_golden,
        de.saas_revenue_growth_in_window,
        de.num_saas_primary_products_added,
        -- Booleans
        de.reporting_date = date_trunc('quarter', de.reporting_date) as is_first_date_reporting_quarter,
        de.is_almost_disengaged,
        de.is_disengaged,
        de.is_low_engagement,
        de.is_high_engagement,
        de.is_golden_organization,
        de.has_slack_channel,
        de.is_escalations_only,
        de.is_csm_scaled_pooled,
        deq.organization_id is not null and deq.was_csm_scaled_pooled_end_last_quarter as was_csm_scaled_pooled_end_last_quarter,
        de.has_new_saas_primary_product_added,
        de.has_saas_expansion,
        de.has_order_form,
        de.is_active_in_month,
        deq.organization_id is not null as was_active_end_last_quarter,
        (de.is_active_in_month and de.is_portfolio_eligible_current and de.is_portfolio_engaged_current) as is_included_in_portfolio,
        (deq.organization_id is not null and deq.is_portfolio_eligible_previous and deq.is_portfolio_engaged_previous)
            as was_included_in_portfolio_end_last_quarter,
        (
            is_included_in_portfolio
            or (
                was_included_in_portfolio_end_last_quarter
                and was_csm_scaled_pooled_end_last_quarter
            )
        ) as is_included_in_report,
        (
            de.normalized_csm_name != deq.last_quarter_csm_name
            and de.account_csm_name is not null
            and deq.account_csm_name_end_last_quarter is null
        ) as is_csm_first_assigned_in_quarter,
        (
            de.normalized_csm_name != deq.last_quarter_csm_name
            and de.account_csm_name is not null
            and deq.account_csm_name_end_last_quarter is not null
        ) as is_csm_reassigned_in_quarter,
        (
            de.normalized_csm_name not in ('csm urgent assist', 'csm team', 'support team', 'other')
            and de.account_csm_email is null
        ) as is_csm_new_joiner_in_quarter,
        de.has_exec_engagement,
        -- Dates
        de.reporting_date,
        date_trunc('quarter', de.reporting_date) as first_date_reporting_quarter,
        deq.date_end_last_quarter,
        de.last_activity_date,
        de.last_non_email_activity_date,
        de.last_meeting_activity_date,
        de.last_low_engagement_activity_date,
        de.last_high_engagement_activity_date,
        de.latest_order_form_end_date
    from
        daily_engagement as de
        left join daily_engagement_quarterly as deq
            on
                de.organization_id = deq.organization_id
                and date_trunc('quarter', de.reporting_date) = deq.reporting_quarter
)

select *
from final

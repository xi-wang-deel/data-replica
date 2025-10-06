-- rpt_scale_pooled_quarterly_reporting.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily'],
) }}

with

fact_success_organization_monthly_enriched as (
    select
        dateadd(day, -1, date_trunc(quarter, reporting_month)) as locking_date,
        dateadd(month, -1, date_trunc(quarter, reporting_month)) as locking_month,
        reporting_month,
        organization_id,
        csm_id,
        csm_name,
        csm_manager_name,
        csm_client_segment,
        csm_journey,
        ifnull(saas_revenue_usd * 12, 0) as arr_usd,
        sum(saas_revenue_usd) over 
            (partition by organization_id order by reporting_month asc rows between unbounded preceding and current row)
        as historical_saas_revenue_usd,
        ifnull(historical_saas_revenue_usd, 0) = 0 as had_no_revenue_ever,
        is_active_start_of_month,
        is_churning_end_of_month,
        is_churned_end_of_month,
        churn_main_reason_current as churn_main_reason_current_,
        lag(csm_client_segment, 3, null) 
            over (partition by organization_id order by reporting_month asc) as csm_client_segment_3m,
        lag(is_active_start_of_month, 6, 0) 
            over (partition by organization_id order by reporting_month asc) as was_active_6_months_before,
        count_csqls_generated,
        sum(count_csqls_generated) over (partition by organization_id, locking_month) as count_csqls_generated_in_quarter,

        count_emails_sent,
        sum(count_emails_sent) over (
            partition by organization_id, locking_month
            order by reporting_month asc
            rows between unbounded preceding and current row
        ) as count_emails_sent_in_quarter_rolling,
        sum(count_emails_sent) over (
            partition by organization_id
            order by reporting_month asc
            rows between 2 preceding and current row
        ) as count_emails_sent_3m_rolling,

        count_emails_opened,
        sum(count_emails_opened) over (
            partition by organization_id, locking_month
            order by reporting_month asc
            rows between unbounded preceding and current row
        ) as count_emails_opened_in_quarter_rolling,
        sum(count_emails_opened) over (
            partition by organization_id
            order by reporting_month asc
            rows between 2 preceding and current row
        ) as count_emails_opened_3m_rolling,

        count_emails_clicked,
        sum(count_emails_clicked) over (
            partition by organization_id, locking_month
            order by reporting_month asc
            rows between unbounded preceding and current row
        ) as count_emails_clicked_in_quarter_rolling,
        sum(count_emails_clicked) over (
            partition by organization_id
            order by reporting_month asc
            rows between 2 preceding and current row
        ) as count_emails_clicked_3m_rolling,

        count_norah_tickets,
        sum(count_norah_tickets) over (
            partition by organization_id, locking_month
            order by reporting_month asc
            rows between unbounded preceding and current row
        ) as count_norah_tickets_in_quarter_rolling,
        sum(count_norah_tickets) over (
            partition by organization_id
            order by reporting_month asc
            rows between 2 preceding and current row
        ) as count_norah_tickets_3m_rolling,

        count_ai_conversations,
        sum(count_ai_conversations) over (
            partition by organization_id, locking_month
            order by reporting_month asc
            rows between unbounded preceding and current row
        ) as count_ai_conversations_in_quarter_rolling,
        sum(count_ai_conversations) over (
            partition by organization_id
            order by reporting_month asc
            rows between 2 preceding and current row
        ) as count_ai_conversations_3m_rolling,

    from {{ ref('fact_success_organization_monthly') }}
),

scale_pooled_metrics as (
    select
        fsome.organization_id,
        fsome.locking_date,
        fsome.locking_month,
        eolq.csm_client_segment as base_csm_client_segment,
        eolq.csm_client_segment_3m as base_csm_client_segment_3m,
        eolq.arr_usd as base_arr_usd,
        fsome.reporting_month,
        fsome.csm_id,
        fsome.csm_name,
        fsome.csm_manager_name,
        fsome.csm_client_segment,
        fsome.csm_journey,
        fsome.arr_usd,
        case
            when
                /*
                Graduated: 
                - hasn't churned
                - moved to a higher segment
                */
                not fsome.is_churned_end_of_month
                and fsome.csm_client_segment <> base_csm_client_segment
                and fsome.csm_client_segment is not null
                then '6. Graduated'
            when
                /*
                Expanded: 
                - hasn't churned
                - remained within Scale
                - increased revenue (more than 10% increase)
                */
                not fsome.is_churned_end_of_month
                and fsome.csm_client_segment = base_csm_client_segment
                and fsome.arr_usd > 1.1 * base_arr_usd
                then '5. Expanded'
            when
                /*
                Retained:
                - hasn't churned
                - remained within Scale
                - maintained revenue (10% or less variation)
                */
                not fsome.is_churned_end_of_month
                and fsome.csm_client_segment = base_csm_client_segment
                and fsome.arr_usd >= 0.9 * base_arr_usd
                and fsome.arr_usd <= 1.1 * base_arr_usd
                and fsome.arr_usd > 0
                then '4. Retained'
            when
                /*
                Contracted:
                - hasn't churned
                - remained within Scale
                - decreased revenue (more than 10% decrease)
                */
                not fsome.is_churned_end_of_month
                and fsome.csm_client_segment = base_csm_client_segment
                and fsome.arr_usd < 0.9 * base_arr_usd
                then '3. Contracted'
            when
                /*
                Churned:
                - has churned
                - was already in Scale 3 months before the end of the previous quarter
                */
                fsome.is_churned_end_of_month
                and base_csm_client_segment = base_csm_client_segment_3m
                then '2. Churned'
            when
                /*
                Churned (after contracting-in):
                - has churned
                - was not in Scale 3 months before the end of the previous quarter
                */
                fsome.is_churned_end_of_month
                and base_csm_client_segment <> base_csm_client_segment_3m
                and base_csm_client_segment_3m is not null
                then '1. Churned (after contracting-in)'
            else '0. Other'
        end as scale_movement,
        case
            when scale_movement in ('6. Graduated', '5. Expanded') then '3. Upwards'
            when scale_movement in ('4. Retained') then '2. Flat'
            when scale_movement in ('3. Contracted', '2. Churned', '1. Churned (after contracting-in)') then '1. Downwards'
            else '0. Other'
        end as scale_movement_simplified,
        -- This condition must be applied to most reports
        (
            eolq.csm_client_segment = 'smb - pooled scale'
            and eolq.is_active_start_of_month
            and not eolq.is_churned_end_of_month
            and eolq.was_active_6_months_before
        ) as was_scale_pooled_eolq,
        (
            fsome.arr_usd = 0
            and not fsome.is_churned_end_of_month
        ) as is_at_risk,
        fsome.is_churned_end_of_month as is_churned,
        fsome.is_churning_end_of_month as is_churning,
        (
            fsome.reporting_month = dateadd(month, 1, fsome.locking_month)
            and fsome.is_churned_end_of_month
        ) as is_churned_in_start_month,
        (
            fsome.arr_usd = 0
            and base_arr_usd = 0
        ) as has_no_arr_since_locking_month,
        (
            base_csm_client_segment <> base_csm_client_segment_3m
            and base_csm_client_segment_3m is not null
        ) as has_contracted_in,
        (
            not fsome.is_churned_end_of_month
            and fsome.csm_client_segment <> base_csm_client_segment
            and fsome.csm_client_segment is not null
        ) as has_graduated,
        (
            -- Condition added to track new clients that immediately fall into the segment
            (
                eolq.organization_id is null
                or eolq.had_no_revenue_ever
            )
            and fsome.csm_client_segment = 'smb - pooled scale'
        ) as is_new_client_in_scale,
        iff(is_churned, fsome.churn_main_reason_current_, '') as churn_main_reason_current,
        churn_main_reason_current <> '' as has_churn_main_reason,
        fsome.count_csqls_generated,
        fsome.count_csqls_generated_in_quarter,
        fsome.count_emails_sent,
        fsome.count_emails_sent_in_quarter_rolling,
        fsome.count_emails_sent_3m_rolling,
        fsome.count_emails_opened,
        fsome.count_emails_opened_in_quarter_rolling,
        fsome.count_emails_opened_3m_rolling,
        fsome.count_emails_clicked,
        fsome.count_emails_clicked_in_quarter_rolling,
        fsome.count_emails_clicked_3m_rolling,
        fsome.count_norah_tickets,
        fsome.count_norah_tickets_in_quarter_rolling,
        fsome.count_norah_tickets_3m_rolling,
        fsome.count_ai_conversations,
        fsome.count_ai_conversations_in_quarter_rolling,
        fsome.count_ai_conversations_3m_rolling,
        
        coalesce(
            fsome.count_emails_opened_in_quarter_rolling > 0
            or fsome.count_emails_clicked_in_quarter_rolling > 0
            or fsome.count_norah_tickets_in_quarter_rolling > 0
            or fsome.count_ai_conversations_in_quarter_rolling > 0,
            false
        ) as has_digital_engagement_in_quarter_rolling,
        coalesce(
            fsome.count_emails_opened_3m_rolling > 0
            or fsome.count_emails_clicked_3m_rolling > 0
            or fsome.count_norah_tickets_3m_rolling > 0
            or fsome.count_ai_conversations_3m_rolling > 0,
            false
        ) as has_digital_engagement_3m_rolling

    from
        fact_success_organization_monthly_enriched as fsome
        -- End Of Last Quarter
        left join fact_success_organization_monthly_enriched as eolq
            on
                fsome.organization_id = eolq.organization_id
                and fsome.locking_month = eolq.reporting_month
    
    where
        (
            eolq.csm_client_segment = 'smb - pooled scale'
            or (
                -- Condition added to track new clients that immediately fall into the segment
                eolq.organization_id is null
                and fsome.csm_client_segment = 'smb - pooled scale'
            )
        )
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'reporting_month']) }} as unique_key,
        organization_id,
        csm_id,

        -- Strings
        base_csm_client_segment,
        base_csm_client_segment_3m,
        csm_name,
        csm_manager_name,
        csm_client_segment,
        csm_journey,
        scale_movement,
        scale_movement_simplified,
        churn_main_reason_current,

        -- Numerics
        base_arr_usd,
        arr_usd,
        count_csqls_generated,
        count_csqls_generated_in_quarter,
        count_emails_sent,
        count_emails_sent_in_quarter_rolling,
        count_emails_sent_3m_rolling,
        count_emails_opened,
        count_emails_opened_in_quarter_rolling,
        count_emails_opened_3m_rolling,
        count_emails_clicked,
        count_emails_clicked_in_quarter_rolling,
        count_emails_clicked_3m_rolling,
        count_norah_tickets,
        count_norah_tickets_in_quarter_rolling,
        count_norah_tickets_3m_rolling,
        count_ai_conversations,
        count_ai_conversations_in_quarter_rolling,
        count_ai_conversations_3m_rolling,

        -- Booleans
        was_scale_pooled_eolq,
        is_at_risk,
        is_churned,
        is_churning,
        is_churned_in_start_month,
        has_no_arr_since_locking_month,
        has_contracted_in,
        has_graduated,
        is_new_client_in_scale,
        has_churn_main_reason,
        has_digital_engagement_in_quarter_rolling,
        has_digital_engagement_3m_rolling,

        -- Dates
        locking_date,
        locking_month,
        reporting_month

    from 
        scale_pooled_metrics
)

select *

from final
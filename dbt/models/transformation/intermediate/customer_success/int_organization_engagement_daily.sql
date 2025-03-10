-- int_organization_engagement_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'customer_success',
    tags = ['daily']
  )
}}

with
/*********************************************************************************************
**                                  IMPORTING CTES SECTION                                  **
*********************************************************************************************/

retention_organization_spine as ( -- Defines the same spine as the retention model, but daily
    select
        -- rm.reporting_month,
        dd.date as reporting_date,
        dd.is_week_last_day_or_now,
        dd.is_month_last_day_or_now,
        dd.is_quarter_last_day_or_now,
        dd.is_year_last_day_or_now,
        rm.organization_id,
        rm.saas_revenue_activity_type,
        rm.saas_revenue_activity_type not in ('pre_saas', 'churned', 'churn') as is_active_in_month  -- TODO: Move this definition upstream
    from {{ ref('int_retention_organization_monthly') }} as rm
        left join {{ ref('int_date') }} as dd
            on rm.reporting_month = date_trunc('month', dd.date)
    where dd.date < current_date
),

activities as ( -- Get the Gainsight activities related to the disengaged clients definition
    select
        organization_id,
        activity_id,
        type_name,
        activity_date
    from {{ ref('int_gainsight_activity_timeline') }}
    where type_name in ( -- Event types defined in the Disengaged Clients definition
        'Meeting', 'Email', 'Call',
        'Client Business Review',
        'Success Plan & Meeting',
        'Client Visit', 'Slack/Whatsapp'
    )
),

/*
** TODO: The Order form section below (next 3 CTEs) needs to be replaced with an INT level model for unified Order Forms.
** As of Dec 13th, 2024 this unified OF model is being handled by @floss-pearson-deel for Jan 2025.
*/
prepaid_billing_order_forms as ( -- Get Prepaid Billing Order Forms range form Admin
    select
        organization_id,
        min(least_ignore_nulls(created_at::date, start_date)) as start_date, -- Signature or OF Start, whichever comes first
        max(least_ignore_nulls(canceled_at::date, end_date)) as end_date
    from {{ ref('stg_deel_public__prepaid_billing_client_contracts') }}
    group by all
),

monthly_in_arrears_order_forms as ( -- Get Montlhy-in-Arrears Order Forms rage from Salesforce (not available in admin)
    select
        og.organization_id,
        min(least_ignore_nulls(op.order_form_signed_date::date, op.quote_start_date)) as start_date, -- Signature or OF Start, whichever comes first
        max(op.quote_end_date) as end_date
    from {{ ref('int_salesforce_opportunities') }} as op
        left join {{ ref('base_organization') }} as og
            on op.account_id = og.account_id
    where
        lower(op.deal_type) = 'committed' -- Committed Opps = Order Forms
        and lower(op.deal_room_status) = 'won' -- Take only won OFs
        and lower(op.billing_term) = 'monthly in arrears' -- Filter for Montlhy in Arrears, since Prepaid Billing is being handled in the CTE above
    group by all
),

order_forms_union as (
    select * from prepaid_billing_order_forms
    union all
    select * from monthly_in_arrears_order_forms
),

order_forms as ( -- Check the dates where each org had a valid order form in admin
    select
        dd.date as reporting_date,
        oo.organization_id,
        true as has_order_form,
        max(oo.end_date) as latest_order_form_end_date
    from order_forms_union as oo
        left join {{ ref('int_date') }} as dd
            on
                oo.start_date <= dd.date
                and oo.end_date >= dd.date
    group by all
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

revenue_monthly as ( -- Monthly revenue and number of rev generating primary products
    select
        reporting_month,
        organization_id,
        count(
            distinct
            iff(
                (
                    primary_product_code not in ('no_primary_product_attributed', 'pysp', 'pyg')
                    and saas_revenue_usd > 0
                ),
                primary_product_code,
                null
            )
        ) as num_saas_primary_products_m0,
        listagg(
            distinct
            iff(
                (
                    primary_product_code not in ('no_primary_product_attributed', 'pysp', 'pyg')
                    and saas_revenue_usd > 0
                ),
                primary_product_code,
                null
            ), ' | '
        ) within group (order by 1) as saas_primary_product_codes_m0,
        coalesce(sum(saas_revenue_usd), 0) as saas_revenue_usd_m0
    from {{ ref('int_organization_revenue_monthly') }}
    group by all
),

first_gainsight_snapshot as ( -- Used to get CS segment before Gainsight daily snapshots started
    select *
    from {{ ref('stg_gainsight_deel__company_history') }}
    qualify row_number() over (partition by organization_id_2_gc order by partition_date) = 1
),

/*********************************************************************************************
**                                     CALCULATION CTES                                     **
*********************************************************************************************/

daily_clients as ( -- Joins org daily spine to GS clients history
    select
        ros.*,
        gch.sfdc_account_id,
        case
            when ros.reporting_date < fgs.partition_date then fgs.csm_client_segment_gc
            else gch.csm_client_segment_gc
        end as csm_client_segment_gc,
        case
            when ros.reporting_date < fgs.partition_date then fgs.slack_channel_id_gc
            else gch.slack_channel_id_gc
        end is not null as has_slack_channel,
        coalesce(lower(gch.csm_journey_gc) = 'escalations only', false) as is_escalations_only

    from retention_organization_spine as ros
        left join {{ ref('stg_gainsight_deel__company_history') }} as gch
            on
                ros.organization_id = gch.organization_id_2_gc
                and ros.reporting_date = gch.partition_date
        left join first_gainsight_snapshot as fgs
            on
                ros.organization_id = fgs.organization_id_2_gc

    group by all
),

daily_clients_segment_lagged as ( -- Takes the last available segment if a GS snapshot is unavailable for the reporting date
    select
        *,
        coalesce(
            csm_client_segment_gc,
            lag(csm_client_segment_gc) ignore nulls over (partition by organization_id order by reporting_date)
        ) as csm_client_segment_at_date
    from daily_clients
),

daily_clients_with_activities_and_owners as ( -- Joins daily clients with GS activities
    select
        dc.*,
        iff(co.partition_date is null, co_fallback.account_csm_id, co.account_csm_id) as account_csm_id,
        coalesce(iff(co.partition_date is null, co_fallback.account_csm_name, co.account_csm_name), 'other') in (
            'csm urgent assist'
        ) as is_csm_scaled_pooled,
        iff(co.partition_date is null, co_fallback.account_csm_name, co.account_csm_name) as account_csm_name,
        iff(co.partition_date is null, co_fallback.account_csm_email, co.account_csm_email) as account_csm_email,
        max(ac.activity_date) as last_activity_date,
        max(iff(ac.type_name != 'Email', ac.activity_date, null)) as last_non_email_activity_date
    from daily_clients_segment_lagged as dc
        left join activities as ac
            on
                dc.organization_id = ac.organization_id
                and dc.reporting_date >= ac.activity_date
        left join daily_csm_owner as co
            on
                dc.sfdc_account_id = co.account_id
                and dc.reporting_date = co.partition_date
        left join daily_csm_owner as co_fallback -- Take previous day as fallback in case daily snapshot fails
            on
                dc.sfdc_account_id = co_fallback.account_id
                and dc.reporting_date - interval '1 day' = co_fallback.partition_date
    group by all
),

lagged_revenue_monthly as ( -- Check revenus and products for a 12-month window or first month of less than 12
    select
        *,
        lag(saas_revenue_usd_m0) over (partition by organization_id order by reporting_month) as saas_revenue_usd_m1,
        -- Uses `first_value` because in case the org doesn't have the full window yet, we take from its first available month
        first_value(num_saas_primary_products_m0, 12)
            over (
                partition by organization_id
                order by reporting_month
                rows between 12 preceding and current row
            ) as num_saas_primary_products_window_start,

        first_value(saas_revenue_usd_m0, 12)
            over (
                partition by organization_id
                order by reporting_month
                rows between 12 preceding and current row
            ) as saas_revenue_usd_window_start,

        case
            when saas_revenue_usd_window_start = 0 and saas_revenue_usd_m0 = 0 then 0
            when saas_revenue_usd_window_start = 0 and saas_revenue_usd_m0 > 0 then 1
            when saas_revenue_usd_window_start = 0 and saas_revenue_usd_m0 < 0 then -1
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
        datediff('day', dc.last_activity_date, dc.reporting_date) as days_since_last_activity,
        datediff('day', dc.last_non_email_activity_date, dc.reporting_date) as days_since_last_non_email_activity,

        coalesce(os.has_order_form, false) as has_order_form,
        coalesce(gd.is_golden_organization, gd_fallback.is_golden_organization, false) as is_golden_organization,
        coalesce(rm.has_new_saas_primary_product_added, false) as has_new_saas_primary_product_added,
        coalesce(rm.has_saas_expansion, false) as has_saas_expansion,
        dc.saas_revenue_activity_type,
        rm.saas_revenue_usd_m0,
        rm.saas_revenue_usd_m1,
        rm.saas_growth as saas_revenue_growth_in_window,
        rm.num_saas_primary_products_added,
        nullif(rm.saas_primary_product_codes_m0, '') as saas_primary_product_codes_m0,

        case
            when dc.csm_client_segment_at_date is null then 45
            when dc.csm_client_segment_at_date like '% Scale' then 45
            when dc.csm_client_segment_at_date like '% L1' then 15
            when dc.csm_client_segment_at_date like '% L3' then 45
            when dc.csm_client_segment_at_date like '% L2' and coalesce(rm.saas_revenue_usd_m1, 0) * 12 < 25000 then 45
            when dc.csm_client_segment_at_date like '% L2' and coalesce(rm.saas_revenue_usd_m1, 0) * 12 >= 25000 then 30
            when dc.csm_client_segment_at_date like '% L2' then 45
        end as engagement_window_length,

        coalesce(gd.total_points, gd_fallback.total_points) as total_golden_points,
        coalesce(gd.golden_threshold, gd_fallback.golden_threshold) as golden_threshold,

        os.latest_order_form_end_date

    from daily_clients_with_activities_and_owners as dc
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
                and
                -- We join on the same month if month is complete or the last month if it's current month
                case
                    when date_trunc('month', dc.reporting_date) = date_trunc('month', current_date)
                        then date_trunc('month', dc.reporting_date) - interval '1 month'
                    else date_trunc('month', dc.reporting_date)
                end = rm.reporting_month
),

daily_client_engagement_base_enriched as ( -- Defines engagement level booleans
    select
        base.*,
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
        iff(base.has_order_form, '5. Has Order Form', framework.framework_status) as csm_engagement_framework_status,
        iff(base.has_order_form, 4, framework.framework_score) as csm_engagement_framework_score
    from daily_client_engagement_base as base
        left join {{ ref('cs_engagement_framework') }} as framework
            on client_engagement_status = framework.framework_engagement
),

final as ( -- Classify the engagement status on daily level
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'organization_id']) }} as unique_key,
        organization_id,
        account_csm_id,

        -- Strings
        csm_client_segment_at_date,
        account_csm_name,
        account_csm_email,
        saas_primary_product_codes_m0,
        client_engagement_status,
        csm_engagement_framework_status,
        csm_engagement_framework_score,

        -- Dates
        reporting_date,
        last_activity_date,
        last_non_email_activity_date,
        latest_order_form_end_date,

        -- Numerics
        engagement_window_length,
        days_since_last_activity,
        days_since_last_non_email_activity,
        total_golden_points,
        golden_threshold - total_golden_points as total_points_to_golden,
        saas_revenue_growth_in_window,
        num_saas_primary_products_added,

        --Booleans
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
        has_order_form

    from daily_client_engagement_base_enriched
)

select * from final

-- noqa
{% snapshot export__gainsight_organizations_snapshot %}

{{ config(
    tags = ['gainsight'],
    target_schema = 'export_gainsight',
    unique_key = 'organization_id',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true
  )
}}

--------- Import the core organization object --------
    with organizations as (
        select
            organization_id,
            organization_uuid,
            account_id as sf_account_id,
            'https://admin.deel.network/organizations/' || organization_id || '/overview' as admin_link,
            iff(lower(name) = 'null', 'Customer did not name organization', name) as organization_name,
            account_name as sf_account_name,
            domain,
            financial_poc_full_name,
            financial_poc_email,
            case
                when is_churn = true then 'Churned'
                when is_churn = false then 'Not churned'
            end as churn_status,
            engage_billing_status,
            replace(engage_apps_active_list, ', ', ';') as engage_apps_active_list, -- requested format by Jen - DR-14900
            active_gp_country_codes_list,
            org_age_in_months,
            average_ticket_sentiment,
            churn_predicted_probability,
            netx_days_until_payment_due as count_netx_days_until_payment_due,
            has_insights_enabled,
            is_global_payroll_enabled,
            is_deel_peo_enabled,
            is_deel_shield_enabled,
            is_deel_it_enabled,
            latest_revenue_saas_change,
            latest_revenue_saas_diff,
            latest_revenue_change,
            last_month_revenue,
            last_month_revenue_saas,
            last_month_revenue_non_saas,
            total_revenue,
            total_revenue_eor,
            total_revenue_contractor,
            total_revenue_saas,
            total_revenue_shield,
            total_revenue_gp,
            total_revenue_peo,
            total_revenue_other,
            sum_mrr,
            sum_eor_mrr,
            sum_milestone_mrr,
            sum_fixed_mrr,
            sum_payg_mrr,
            sum_shield_mrr,
            sum_other_mrr,
            total_arr,
            total_arr_saas,
            total_arr_non_saas,
            count_total_contracts_active,
            count_eor_contracts_active,
            count_milestone_contracts_active,
            count_fixed_contracts_active,
            count_payg_contracts_active,
            count_shielded_contracts_active,
            count_gp_contracts_active,
            count_usp_contracts_active,
            count_peo_contracts_active,
            count_hris_contracts_active,
            count_total_contracts_active_w_premium,
            count_countries_five_eor,
            count_countries_three_eor,
            count_entities,
            count_eor_overdue_invoices,
            count_gp_entities_milestone_due_today,
            count_gp_entities_milestone_overdue,
            count_gp_entities_submission_milestone_overdue,
            count_gp_entities_approval_milestone_overdue,
            count_gp_entities_payment_receipt_milestone_overdue,
            total_eor_overdue_invoices_amount,
            has_early_invoice_processing,
            first_payment_date as min_payment_date,
            last_payment_date as max_payment_date,
            last_saas_revenue_date as max_saas_revenue_date,
            min_integration_date,
            min_eor_overdue_invoice_due_at,
            max_churn_month,
            max_discount_ic_end_at,
            onboarding_completed_at,
            case
                when churn_predicted_at::date between '1999-01-01' and '9999-01-01' then churn_predicted_at
            end as churn_predicted_at, --removes invalid timestamps
            created_date,
            slack_channel_id,
            slack_channel_name,
            slack_node,
            is_support_enabled,
            enabled_integrations,
            key_client_tier_exception,
            deel_it_csm_email,
            deel_it_csm_owner,
            first_due_date
        from {{ ref('dim_organization') }}
    ),

    --------- Import revenue monthly aggregations ---------
    revenue_monthly as ( -- pull in monthly revenue per organization
        select
            month_date,
            organization_id,
            is_latest_month,
            saas_revenue_in_usd,
            -- max ARR in a month over the lifetime of a client
            max(arr_in_usd) over (partition by organization_id) as max_arr_in_usd_in_1m_over_lifetime,
            max(saas_arr_in_usd) over (partition by organization_id) as max_saas_arr_in_usd_in_1m_over_lifetime
        from {{ ref('int_organization_revenues_monthly') }}
    ),

    max_arr_per_organization as (
        select *
        from revenue_monthly
        where is_latest_month = true
    ),

    previous_3_month_revenue_comparison as ( -- pull in previous 3 month for comparison revenue values
        select
            month_date,
            organization_id,
            saas_revenue_in_usd as saas_revenue_previous_3months
        from revenue_monthly
        where month_date = date_trunc(month, current_date) - interval '3 Month'
    ),

    previous_6_month_revenue_comparison as ( -- pull in previous 6 month for comparison revenue values
        select
            month_date,
            organization_id,
            saas_revenue_in_usd as saas_revenue_previous_6months
        from revenue_monthly
        where month_date = date_trunc(month, current_date) - interval '6 Month'
    ),

    --------- Import contract core model ---------
    -- Todo: All of this logic should be moved to fact_contracts  - or have it added to an activity model
    --  -- possibly a column for is_terminated and a timestamp for creation
    --  -- a field for is_created_last6m

    -- Todo: should this move to dim_org?

    rolling_eor_terminations as (
        select
            c.organization_id,
            count(distinct c.contract_id) as count_terminations_eor_requested_last30d
        from
            {{ ref('int_eor_contracts') }} as ec
            left join {{ ref('int_contracts') }} as c
                on ec.contract_id = c.contract_id
            inner join {{ ref('eor_termination_flows') }} as etf
                on
                    ec.eor_contract_id = etf.eor_contract_id
                    and etf.status != 'CANCELLED'
                    and etf.cancelled_at is null
        where etf.created_at::date >= current_date - interval '30 days'
        group by 1
    ),

    rolling_ic_terminations as (
        select
            organization_id,
            count(distinct iff(is_shielded = false, contract_id, null)) as count_terminations_ic_requested_last30d,
            count(distinct iff(is_shielded = true, contract_id, null)) as count_terminations_shield_requested_last30d
        from {{ ref('int_contracts') }}
        where
            termination_created_at >= current_date - interval '30 days'
            and contract_type_main = 'ic'
        group by 1
    ),

    last_6_month_active_contracts as ( -- cte for grabbing the total number of active contracts created in the past 6 completed months
        select
            organization_id,
            count(distinct contract_oid) as count_contracts_active_created_last6m
        from {{ ref('int_contracts') }}
        where
            is_active_now = true
            and created_at between date_trunc(month, current_date) - interval '6 Month' and date_trunc(month, current_date) - interval '1 day'
            and effective_date between date_trunc(month, current_date) - interval '6 Month' and date_trunc(month, current_date) - interval '1 day'
        group by 1
    ),

    current_payg_no_work_submitted as (
        select
            organization_id,
            count(distinct contract_id) as count_contracts_payg_no_work
        from {{ ref('int_contracts') }}
        where
            has_work_submitted_payg = false
            and is_active_now = true
        group by 1
    ),

    contracts_by_org_and_product_monthly as ( -- select total active contracts by org, product and month
        select
            reporting_month,
            organization_id,
            primary_product_code,
            sum(contracts_active_monthly) as contracts_active_monthly
        from {{ ref('int_organization_contracts_monthly') }}
        group by all
    ),

    max_contracts_by_org_and_product as ( -- pivot the max active contracts per month by product

        {% set product = ["gp", "eor", "ic", "cor", "peo", "usp"] %}

        select
            reporting_month,
            organization_id,
            {% for field in product %}
                case
                    when
                        primary_product_code = '{{ field }}'
                        then max(contracts_active_monthly) over (partition by organization_id, primary_product_code)
                end as max_contracts_active_{{ field }}_in_1m_over_lifetime
                {%- if not loop.last -%},{% endif %}
            {% endfor %}

        from contracts_by_org_and_product_monthly
    ),

    max_contracts_in_1m as ( -- get the max active contracts by product in a month over client lifetime
        select
            try_to_numeric(organization_id) as organization_id,
            {% for field in product %}
                max(max_contracts_active_{{ field }}_in_1m_over_lifetime) as max_contracts_active_{{ field }}_in_1m_over_lifetime
                {%- if not loop.last -%},{% endif %}
            {% endfor %}

        from max_contracts_by_org_and_product
        group by 1
    ),

    base_invoices as (
        {{ dbt_utils.union_relations([
            ref('int_child_invoices'),
            ref('int_payment_statements'),
            ref('int_credit_notes'),
            ref('int_refund_statements')
        ]) }}
    ),

    --------- Import Invoices ---------
    invoices as (
        select
            i.organization_id,
            i.invoice_id,
            atts.product_category,
            i.status,
            i.amount_usd,
            c.contract_type_main,
            dateadd('day', coalesce(org.count_netx_days_until_payment_due, 0), i.due_date)::date as modified_due_date,
            i.money_received_at,
            i.issued_at
        from base_invoices as i
            left join {{ ref('int_invoice_attributes') }} as atts
                on i.invoice_id = atts.invoice_id
            left join organizations as org
                on i.organization_id = org.organization_id
            left join {{ ref('int_contracts') }} as c
                on i.contract_id = c.contract_id
        where
            i.amount > 0
            and lower(atts.invoice_category) != 'deposit'
            and i.status in ('paid', 'pending', 'processing')
            and i.is_written_off = false
    ),

    credit_control as (
        select
            cc.organization_id,
            cc.invoice_id,
            cc.amount_usd::number(38, 8) as amount_usd,
            cc.invoice_category,
            cc.product_category,
            cc.days_overdue,
            cc.due_date,
            cc.is_written_off
        from {{ ref('int_cached_overdue_invoices') }} as cc
        where
            cc.is_overdue_now = true -- select current values from the history table
            and lower(cc.invoice_category) != 'deposit' -- deposits are excluded
            and lower(cc.product_category) in ('peo', 'gp', 'us_payroll', 'eor', 'contractor_payout')
            and cc.is_written_off = false
    ),

    peo_overdue as (
        select
            organization_id,
            count(invoice_id) as count_invoices_peo_outstanding,
            sum(amount_usd) as total_amount_usd_invoices_peo_outstanding,
            max(days_overdue) as count_days_peo_outstanding,
            min(due_date) as min_invoice_peo_outstanding_date
        from credit_control
        where lower(product_category) = 'peo'
        group by 1
    ),

    usp_overdue as (
        select
            organization_id,
            count(invoice_id) as count_invoices_usp_outstanding,
            sum(amount_usd) as total_amount_usd_invoices_usp_outstanding,
            max(days_overdue) as count_days_usp_outstanding,
            min(due_date) as min_invoice_usp_outstanding_date
        from credit_control
        where lower(product_category) = 'us_payroll'
        group by 1
    ),

    gp_overdue as (
        select
            organization_id,
            count(invoice_id) as count_invoices_gp_outstanding,
            sum(amount_usd) as total_amount_usd_invoices_gp_outstanding,
            max(days_overdue) as count_days_gp_outstanding,
            min(due_date) as min_invoice_gp_outstanding_date
        from credit_control
        where lower(product_category) = 'gp'
        group by 1
    ),

    ic_overdue as (
        select
            organization_id,
            count(invoice_id) as count_invoices_ic_outstanding,
            sum(amount_usd) as total_amount_usd_invoices_ic_outstanding,
            max(days_overdue) as count_days_ic_outstanding,
            min(due_date) as min_invoice_ic_outstanding_date
        from credit_control
        where lower(product_category) = 'contractor_payout'
        group by 1
    ),

    eor_overdue as (
        select
            organization_id,
            count(invoice_id) as count_invoices_eor_outstanding,
            sum(amount_usd) as total_amount_usd_invoices_eor_outstanding,
            max(days_overdue) as count_days_eor_outstanding,
            min(due_date) as min_invoice_eor_outstanding_at
        from credit_control
        where
            lower(product_category) = 'eor'
            and lower(invoice_category) = 'work'
        group by 1
    ),

    gp_pending as (
        select
            organization_id,
            count(invoice_id) as count_invoices_gp_pending,
            sum(amount_usd) as total_amount_usd_invoices_gp_pending,
            min(issued_at) as min_invoice_gp_pending_date
        from invoices
        where
            lower(product_category) = 'global payroll'
            and status = 'pending'
            and (modified_due_date > current_date or modified_due_date is null) -- exclude overdue invoices with status = pending
        group by 1
    ),

    ic_pending as (
        select
            organization_id,
            count(invoice_id) as count_invoices_ic_pending,
            sum(amount_usd) as total_amount_usd_invoices_ic_pending,
            min(issued_at) as min_invoice_ic_pending_date
        from invoices
        where
            status = 'pending'
            and contract_type_main = 'ic'
            and (modified_due_date > current_date or modified_due_date is null) -- exclude overdue invoices with status = pending
        group by 1
    ),

    --------- Import further CTEs ---------

    golden_deel as ( -- pull in the golden deel data
        select
            gd.organization_id,
            gd.total_points as golden_deel_total_points,
            gd.is_golden_organization,
            gd.is_deel_hr_adopted,
            ad.deel_hr_first_adoption_date
        from {{ ref('int_golden_deel') }} as gd
            left join {{ ref('golden_deel_max_adoption_per_org') }} as ad
                on gd.organization_id = ad.organization_id
    --todo: This data should ideally be added on org level (e.g. base_organization). Not easily achievable due to cyclical dependencies.
    ),

    nps_last_30_days as ( -- pull in nps score for the last 30 days
        select
            organization_id,
            (count_if(lower(answer_label) = 'promoter') / count(*) - count_if(lower(answer_label) = 'detractor') / count(*))
            * 100 as nps_score_last30d,
            count(*) as nps_num_responses_last30d
        from {{ ref('simplesat_hrx_nps_surveys') }}
        where created::date >= current_date - interval '29 days'
        group by 1
    ),

    cs_csat as ( -- pull in obm/csm csat for last 30 days
        select
            organization_id,
            lower(question_category) as question_category,
            lower(question_category) as question_category1, -- temp column, relevant for the pivot function below
            {{ calculate_csat_score('csat_score') }} as csat_score,
            count(csat_score) as csat_num_responses
        from {{ ref('cs_csat') }}
        where
            submitted_at::date >= current_date - interval '29 days'
            and lower(question_category) in ('csm rating', 'obm rating')
        group by all
    ),

    csat_obm_csm as ( -- pivot csm/obm csat

        select
            *,
            round((
                zeroifnull(csat_csm_score_last30d * csat_csm_num_responses_last30d)
                + zeroifnull(csat_obm_score_last30d * csat_obm_num_responses_last30d)
            )
            / (zeroifnull(csat_csm_num_responses_last30d) + zeroifnull(csat_obm_num_responses_last30d)
            ), 2) as weighted_average_csat_csm_obm_last30d
        from cs_csat
            pivot (sum(csat_score) for question_category in ('csm rating', 'obm rating'))
                as p
            pivot (sum(csat_num_responses) for question_category1 in ('csm rating', 'obm rating'))
                as p1 (
                    organization_id, csat_csm_score_last30d, csat_obm_score_last30d, csat_csm_num_responses_last30d, csat_obm_num_responses_last30d
                )
    ),

    csat_support as ( -- pull in support csat 
        select
            ticket_linked_organization_id as organization_id,
            csat_score,
            csat_inserted_at,
            last_group_category_ever
        from {{ ref('zendesk_support_deel__satisfaction_rating') }}
        where ticket_linked_organization_id is not null
    ),

    csat_l1_l2_support as ( -- calculate level 1 and level 2 csat

        select
            organization_id,
            {{ calculate_csat_score('csat_score') }} as csat_l1_support_score_last30d,
            count(csat_score) as csat_l1_support_num_responses_last30d,
            null as csat_l2_support_score_last30d,
            null as csat_l2_support_num_responses_last30d
        from csat_support
        where
            csat_score is not null
            and csat_inserted_at::date >= current_date() - interval '29 days'
            and last_group_category_ever in ('L1 Support', 'L2 Support')
        group by 1

        union all

        select
            organization_id,
            null as csat_l1_support_score_last30d,
            null as csat_l1_support_num_responses_last30d,
            {{ calculate_csat_score('csat_score') }} as csat_l2_support_score_last30d,
            count(csat_score) as csat_l2_support_num_responses_last30d
        from csat_support
        where
            csat_score is not null
            and csat_inserted_at::date >= current_date() - interval '29 days'
            and last_group_category_ever not in ('L1 Support', 'L2 Support')
        group by 1
    ),

    csat_l1_l2_final as ( -- calculate weighted average of level 1 and level 2 csat support

        select
            organization_id,
            round(sum(csat_l1_support_score_last30d), 2) as csat_l1_support_score_last30d,
            round(sum(csat_l1_support_num_responses_last30d), 2) as csat_l1_support_num_responses_last30d,
            round(sum(csat_l2_support_score_last30d), 2) as csat_l2_support_score_last30d,
            round(sum(csat_l2_support_num_responses_last30d), 2) as csat_l2_support_num_responses_last30d,
            round((
                zeroifnull(sum(csat_l1_support_score_last30d) * sum(csat_l1_support_num_responses_last30d))
                + zeroifnull(sum(csat_l2_support_score_last30d) * sum(csat_l2_support_num_responses_last30d))
            )
            / (zeroifnull(sum(csat_l1_support_num_responses_last30d)) + zeroifnull(sum(csat_l2_support_num_responses_last30d))
            ), 2) as weighted_average_csat_l1_l2_last30d

        from csat_l1_l2_support
        group by 1

    ),

    deel_engage_activation as ( -- pull in deel engage timestamps
        select -- todo: pull activation logic from a historic activity model, once developed by product
            organization_id,
            performance_enabled_at,
            learning_enabled_at,
            career_enabled_at
        from {{ ref('stg_deel_public__hr_suite_organization_configurations') }}
    ),

    gp_soft_hard_churn as ( -- pull the count of soft and hard gp entities churn per organization
        select
            organization_id,
            count_gp_entity_soft_churn,
            count_gp_entity_hard_churn
        from {{ ref('fact_gp_organization') }}
    ),

    high_growth_flag as (
        select
            organization_id,
            is_high_growth_client_3m_based_on_initial_segment,
            is_high_growth_client_6m_based_on_initial_segment,
            is_high_growth_client_12m_based_on_initial_segment
        from {{ ref('int_high_growth_monthly_activity') }}
        where
        -- minimum revenue threshold to be considered to prevent skewed results associated with lower revenue
            revenue_last_3m > 1000
        -- retrieve the last high growth flags calculated for an organization on a given month
        qualify row_number() over (
            partition by organization_id
            order by reporting_month desc
        ) = 1
    ),

    payroll_funding_reminders_list as (
        select *

        from
            {{ ref('payroll_funding_reminders__client_list_20250211') }}
    ),

    payroll_funding_reminders_dates as (
        select
            ile.organization_id,
            min(ipcsm.expected_payroll_funding_date) as first_expected_payroll_funding_date,
            min(
                case
                    when ipcsm.expected_payroll_funding_date > current_date
                        then ipcsm.expected_payroll_funding_date
                end
            ) as next_expected_payroll_funding_date

        from
            {{ ref('int_payroll_events') }} as ipe
            left join {{ ref('int_legal_entity') }} as ile
                on ipe.payroll_legal_entity_id = ile.legal_entity_id
            left join {{ ref('int_payroll_calendar_steps_mapped') }} as ipcsm
                on ipe.payroll_event_id = ipcsm.payroll_event_id

        group by 1
    ),

    org_tool_usage as (
        select
            organization_id,
            sum(reporting_usage) as total_reporting_tool_usage
        from {{ ref('rpt_cs_reporting_tool_usage') }}
        where reporting_month = date_trunc('month', current_date - interval '1 month')
        group by 1
    ),

    csm_segment as (
        select *
        from {{ ref('int_client_intelligence_account') }}
    ),

    business_unit_metrics as (
        select *
        from {{ ref('int_csm_segment') }}
    ),

    dlm_enrollment as (
        select
            assigned_organization_id as organization_uuid,
            is_dlm_enrolled,
            count(distinct id) as total_dlm_enrolled_items
        from {{ ref('fact_deel_it_items') }}
        where
            status = 'active'
            and is_dlm_enrolled
            and dlm_enrollment_date >= ((dateadd('month', -12, date_trunc('month', current_date()))))
            and organization_uuid is not null
        group by 1, 2
    ),

    deel_it as (
        select
            bho.organization_id,
            bho.organization_uuid as deel_it_organization_id,
            bho.hofy_organization_id,
            'https://admin.app.hofy.com/organizations/' || bho.hofy_organization_id || '/details' as hofy_admin_link,
            -- booleans
            dio.mdm_enabled as is_mdm_enabled,
            dio.host_agent_enabled as is_host_agent_enabled,
            dio.has_used_rentals,
            dio.service_desk_enabled as is_service_desk_enabled,
            case when dio.byod_activation_fee_amount is not null then true end as has_byod,
            case when sum(diot.paid_seats) > 1 then true end as has_deel_it_policies_outside_default,
            count(case when inv.status = 'overdue' then inv.id end) as count_deel_it_overdue_invoices
        from {{ ref('fact_deel_it_organizations') }} as dio
            left join {{ ref('int_deel_it_hofy_deel_org_mappings') }} as bho
                on dio.deel_organization_uuid = deel_it_organization_id
            left join {{ ref('dim_deel_it_organizations_tiers') }} as diot
                on bho.hofy_organization_id = diot.organization_id
            left join {{ ref('fact_deel_it_invoices') }} as inv
                on bho.hofy_organization_id = inv.organization_id
        group by all
        -- There are multiple hofy_organization_id per organization_id. Retrieve only one of them.
        qualify row_number() over (
            partition by bho.organization_id
            order by bho.hofy_organization_id desc
        ) = 1
    ),

    safeguard_migration_status as (
        select
            entity_tags.organization_id,
            max(
                case when
                    tags.name = 'sgp migrated'
                    or tags.name = 'sgp insource'
                    or tags.name = 'sgp payment'
                    then 1
                else 0 end
            ) as is_sgp
        from {{ ref('stg_deel_public__entity_tags') }} as entity_tags
            left join {{ ref('stg_deel_public__tags') }} as tags
                on entity_tags.tag_id = tags.id
        where tags.name in ('sgp migrated', 'sgp insource', 'sgp payment')
        group by 1
    ),

    success_organization as (
        select
            reporting_month,
            organization_id,
            is_churned_end_of_month,
            is_active_start_of_month,
            is_missing_churn_main_reason,
            csm_name
        from {{ ref('fact_success_organization_monthly') }}
        where reporting_month = date_trunc('month', current_date - interval '1 month')
    ),

    deel_it_churn_status as (
        select
            organization_id,
            max(case when products_churning_end_of_month = 1 then 1 else 0 end) as is_churned,
            max(case when products_churning_end_of_month = 1 then reporting_month end) as latest_churn_month
        from {{ ref('fact_organization_product_monthly') }}
        where
            primary_product_code = 'it'
            and organization_id != 'no_organization_attributed'
        group by 1
    ),

    gsc_churn_project as (
        select
            organization_id,
            case when gsc_churn_reason = 'No Churn reason identified' then true end as is_undisclosed,
            case
                when is_undisclosed then 'Disengaged Client'
                else gsc_churn_reason
            end as gsc_churn_reason,
            case
                when is_undisclosed then 'Undisclosed reason'
                else gsc_churn_sub_reason
            end as gsc_churn_sub_reason
        from {{ ref('int_workbench_gainsight_tasks') }}
    ),

    active_hris_pwac_contracts as (
        select
            p.organization_id,
            count(case when p.is_app_experience_lightweight then p.hris_profile_id end) as count_active_pwac,
            count(case when not p.is_app_experience_lightweight then p.hris_profile_id end) as count_active_non_pwac
        from {{ ref('dim_hris_profiles') }} as p
            left join organizations as org
                on p.organization_id = org.organization_id
        where
            org.is_deel_it_enabled = true
            and p.is_hris_profile_active = true
        group by 1
    ),

    renewal_date as (
        select
            organization_id,
            min(end_date) as contract_end_date
        from {{ ref('dim_contracts') }}
        group by 1
    ),

    admin_tags as (
        select
            organization_id,
            1 as has_key_logo_admin_tag
        from {{ ref('fact_admin_tags') }}
        where tag_name = 'key logo'
    ),

    -----------------------
    -----------------------

    final as (
        select

            -- IDs
            o.organization_id,
            o.organization_uuid,
            o.sf_account_id,
            o.slack_channel_id,
            deel_it.deel_it_organization_id,

            -- Strings
            o.admin_link,
            o.organization_name,
            o.sf_account_name,
            o.domain,
            o.financial_poc_full_name,
            o.financial_poc_email,
            o.churn_status,
            o.engage_billing_status,
            o.engage_apps_active_list,
            o.active_gp_country_codes_list,
            o.slack_channel_name,
            o.enabled_integrations,
            o.key_client_tier_exception,
            csm_segment.csm_segment,
            sorg.csm_name,
            gsc.gsc_churn_reason,
            gsc.gsc_churn_sub_reason,
            business_unit_metrics.expected_csm_client_segment,
            deel_it.hofy_admin_link,
            tag.has_key_logo_admin_tag,
            -- Numbers
            -- Misc
            o.org_age_in_months,
            o.churn_predicted_probability,
            o.average_ticket_sentiment,
            o.count_netx_days_until_payment_due,
            o.count_gp_entities_milestone_due_today,
            o.count_gp_entities_milestone_overdue,
            o.count_gp_entities_submission_milestone_overdue,
            o.count_gp_entities_approval_milestone_overdue,
            o.count_gp_entities_payment_receipt_milestone_overdue,
            gd.golden_deel_total_points,
            gd.is_golden_organization,
            round(nps.nps_score_last30d, 2) as nps_score_last30d,
            round(nps.nps_num_responses_last30d, 2) as nps_num_responses_last30d,
            round(csat_oc.csat_obm_score_last30d, 2) as csat_obm_score_last30d,
            round(csat_oc.csat_obm_num_responses_last30d, 2) as csat_obm_num_responses_last30d,
            round(csat_oc.csat_csm_score_last30d, 2) as csat_csm_score_last30d,
            round(csat_oc.csat_csm_num_responses_last30d, 2) as csat_csm_num_responses_last30d,
            csat_oc.weighted_average_csat_csm_obm_last30d,
            l1_l2.csat_l1_support_score_last30d,
            l1_l2.csat_l1_support_num_responses_last30d,
            l1_l2.csat_l2_support_score_last30d,
            l1_l2.csat_l2_support_num_responses_last30d,
            l1_l2.weighted_average_csat_l1_l2_last30d,
            o.slack_node,
            gp_churn.count_gp_entity_soft_churn,
            gp_churn.count_gp_entity_hard_churn,
            o.count_entities,
            otu.total_reporting_tool_usage,
            dlm.total_dlm_enrolled_items,
            o.count_eor_overdue_invoices,
            ahpc.count_active_pwac,
            ahpc.count_active_non_pwac,
            deel_it.count_deel_it_overdue_invoices,

            -- Contracts
            o.count_milestone_contracts_active as count_contracts_active_milestone,
            o.count_fixed_contracts_active as count_contracts_active_fixed,
            o.count_payg_contracts_active as count_contracts_active_payg,
            o.count_hris_contracts_active as count_contracts_active_hris,
            o.count_total_contracts_active_w_premium as count_contracts_active_w_premium,
            business_unit_metrics.count_total_contracts_active as count_contracts_active_total,
            business_unit_metrics.count_eor_contracts_active as count_contracts_active_eor,
            business_unit_metrics.count_peo_contracts_active as count_contracts_active_peo,
            business_unit_metrics.count_gp_contracts_active as count_contracts_active_gp,
            business_unit_metrics.count_usp_contracts_active as count_contracts_active_usp,
            business_unit_metrics.count_shielded_contracts_active as count_contracts_active_shield,

            coalesce(ret.count_terminations_eor_requested_last30d, 0) as count_terminations_eor_requested_last30d,
            coalesce(rit.count_terminations_ic_requested_last30d, 0) as count_terminations_ic_requested_last30d,
            coalesce(rit.count_terminations_shield_requested_last30d, 0) as count_terminations_shield_requested_last30d,
            coalesce(count_terminations_eor_requested_last30d, 0)
            + coalesce(count_terminations_ic_requested_last30d, 0)
            + coalesce(count_terminations_shield_requested_last30d, 0) as count_terminations_total_requested_last30d,
            lsmac.count_contracts_active_created_last6m,
            nws.count_contracts_payg_no_work,
            o.count_countries_five_eor,
            o.count_countries_three_eor,
            mc.max_contracts_active_ic_in_1m_over_lifetime,
            mc.max_contracts_active_eor_in_1m_over_lifetime,
            mc.max_contracts_active_gp_in_1m_over_lifetime,
            mc.max_contracts_active_cor_in_1m_over_lifetime,
            mc.max_contracts_active_peo_in_1m_over_lifetime,
            mc.max_contracts_active_usp_in_1m_over_lifetime,

            -- Revenues
            o.latest_revenue_saas_change,
            o.latest_revenue_change,
            round(o.latest_revenue_saas_diff, 2) as latest_revenue_saas_diff,
            round(o.last_month_revenue, 2) as last_month_revenue,
            round(o.last_month_revenue_saas, 2) as last_month_revenue_saas,
            round(o.last_month_revenue_non_saas, 2) as last_month_revenue_non_saas,
            round(o.last_month_revenue_saas - pmrc3.saas_revenue_previous_3months, 2) as latest_revenue_saas_3m_diff,
            round((o.last_month_revenue_saas - pmrc3.saas_revenue_previous_3months) / nullif(pmrc3.saas_revenue_previous_3months, 0), 2)
                as latest_revenue_saas_3m_change,
            round(o.last_month_revenue_saas - pmrc6.saas_revenue_previous_6months, 2) as latest_revenue_saas_6m_diff,
            round((o.last_month_revenue_saas - pmrc6.saas_revenue_previous_6months) / nullif(pmrc6.saas_revenue_previous_6months, 0), 2)
                as latest_revenue_saas_6m_change,
            round(o.total_revenue, 2) as total_revenue,
            round(o.total_revenue_eor, 2) as total_revenue_eor,
            round(o.total_revenue_contractor, 2) as total_revenue_contractor,
            round(o.total_revenue_saas, 2) as total_revenue_saas,
            round(o.total_revenue_shield, 2) as total_revenue_shield,
            round(o.total_revenue_other, 2) as total_revenue_other,
            coalesce(round(o.sum_mrr, 2), 0) as mrr,
            coalesce(round(o.sum_eor_mrr, 2), 0) as mrr_eor,
            coalesce(round(
                coalesce(o.sum_fixed_mrr, 0)
                + coalesce(o.sum_milestone_mrr, 0)
                + coalesce(o.sum_payg_mrr, 0), 2
            ), 0) as mrr_contractor,
            coalesce(round(o.sum_shield_mrr, 2), 0) as mrr_shield,
            coalesce(round(o.sum_other_mrr, 2), 0) as mrr_other,
            -- ARR
            business_unit_metrics.total_arr,
            business_unit_metrics.total_arr_saas,
            business_unit_metrics.total_arr_non_saas,
            business_unit_metrics.total_deel_it_arr_saas as deel_it_arr_saas,
            business_unit_metrics.total_saas_arr_without_deel_it as total_arr_saas_without_deel_it,
            business_unit_metrics.total_contractor_saas_arr as contractor_arr_saas,
            /*
                * These are temporary fields required by Customer Success as they assign CSMs based on an ARR SaaS revenue threshold,
                * which has changed significantly since the Deel IT integration. They are still determining the best approach for handling
                * this revenue and need to separate the Deel IT revenue from the rest of the SaaS revenue to do so.
                *
                * This fields, like total ARR revenue in the dim_organization, are only reflecting revenue values from the previous month.
                * Please note: Deel IT revenue isn't loaded until the 5th of the month, as revenue journal entries are not fully processed until that time.
                */
            round(ma.max_arr_in_usd_in_1m_over_lifetime, 2) as max_arr_in_usd_in_1m_over_lifetime,
            round(ma.max_saas_arr_in_usd_in_1m_over_lifetime, 2) as max_saas_arr_in_usd_in_1m_over_lifetime,

            -- Invoices
            eor_overdue.count_days_eor_outstanding,
            eor_overdue.count_invoices_eor_outstanding,
            eor_overdue.total_amount_usd_invoices_eor_outstanding,
            peo_overdue.count_days_peo_outstanding,
            peo_overdue.count_invoices_peo_outstanding,
            peo_overdue.total_amount_usd_invoices_peo_outstanding,
            gp_overdue.count_days_gp_outstanding,
            gp_overdue.count_invoices_gp_outstanding,
            gp_overdue.total_amount_usd_invoices_gp_outstanding,
            usp_overdue.count_days_usp_outstanding,
            usp_overdue.count_invoices_usp_outstanding,
            usp_overdue.total_amount_usd_invoices_usp_outstanding,
            gp_pending.count_invoices_gp_pending,
            gp_pending.total_amount_usd_invoices_gp_pending,
            datediff(day, gp_pending.min_invoice_gp_pending_date::date, current_date) as count_days_gp_pending,
            ic_pending.count_invoices_ic_pending,
            ic_pending.total_amount_usd_invoices_ic_pending,
            datediff(day, ic_pending.min_invoice_ic_pending_date::date, current_date) as count_days_ic_pending,
            ic_overdue.count_days_ic_outstanding,
            ic_overdue.count_invoices_ic_outstanding,
            ic_overdue.total_amount_usd_invoices_ic_outstanding,

            -- Booleans
            o.has_early_invoice_processing,
            o.has_insights_enabled,
            o.is_global_payroll_enabled,
            o.is_deel_peo_enabled,
            o.is_deel_shield_enabled,
            gd.is_deel_hr_adopted,
            o.is_deel_it_enabled,
            coalesce(deel_engage.learning_enabled_at, deel_engage.performance_enabled_at, deel_engage.career_enabled_at) is not null
                as is_deel_engage_activated,
            o.is_support_enabled,
            high_growth_flag.is_high_growth_client_3m_based_on_initial_segment,
            high_growth_flag.is_high_growth_client_6m_based_on_initial_segment,
            high_growth_flag.is_high_growth_client_12m_based_on_initial_segment,
            coalesce(pfrl.organization_id is not null, false) as is_in_payroll_funding_reminders_list,
            deel_it.is_mdm_enabled,
            deel_it.is_host_agent_enabled,
            deel_it.is_service_desk_enabled,
            deel_it.has_byod,
            deel_it.has_used_rentals,
            deel_it.has_deel_it_policies_outside_default,
            sms.is_sgp,
            sorg.is_churned_end_of_month,
            sorg.is_active_start_of_month,
            sorg.is_missing_churn_main_reason,
            case when dcs.is_churned = 1 then 'Churned' else 'Not churned' end as deel_it_churn_status,
            dlm.is_dlm_enrolled,

            -- Dates
            o.min_payment_date,
            o.max_payment_date,
            o.max_saas_revenue_date,
            o.created_date,
            o.max_discount_ic_end_at,
            o.min_integration_date,
            o.max_churn_month,
            gd.deel_hr_first_adoption_date,
            peo_overdue.min_invoice_peo_outstanding_date,
            usp_overdue.min_invoice_usp_outstanding_date,
            gp_overdue.min_invoice_gp_outstanding_date,
            gp_pending.min_invoice_gp_pending_date,
            ic_overdue.min_invoice_ic_outstanding_date,
            ic_pending.min_invoice_ic_pending_date,
            pfrd.first_expected_payroll_funding_date,
            pfrd.next_expected_payroll_funding_date,
            rwd.contract_end_date,
            o.first_due_date,

            -- Timestamps
            eor_overdue.min_invoice_eor_outstanding_at,
            o.onboarding_completed_at,
            o.churn_predicted_at,
            deel_engage.performance_enabled_at,
            deel_engage.learning_enabled_at,
            deel_engage.career_enabled_at
        from
            organizations as o
            left join previous_3_month_revenue_comparison as pmrc3
                on o.organization_id = pmrc3.organization_id
            left join previous_6_month_revenue_comparison as pmrc6
                on o.organization_id = pmrc6.organization_id
            left join rolling_eor_terminations as ret
                on o.organization_id = ret.organization_id
            left join rolling_ic_terminations as rit
                on o.organization_id = rit.organization_id
            left join last_6_month_active_contracts as lsmac
                on o.organization_id = lsmac.organization_id
            left join current_payg_no_work_submitted as nws
                on o.organization_id = nws.organization_id
            left join golden_deel as gd
                on o.organization_id = gd.organization_id
            left join nps_last_30_days as nps
                on o.organization_id = nps.organization_id
            left join csat_obm_csm as csat_oc
                on o.organization_id = csat_oc.organization_id
            left join csat_l1_l2_final as l1_l2
                on o.organization_id = l1_l2.organization_id
            left join max_contracts_in_1m as mc
                on o.organization_id = mc.organization_id
            left join max_arr_per_organization as ma
                on o.organization_id = ma.organization_id
            left join deel_engage_activation as deel_engage
                on o.organization_id = deel_engage.organization_id
            left join peo_overdue
                on o.organization_id = peo_overdue.organization_id
            left join gp_overdue
                on o.organization_id = gp_overdue.organization_id
            left join gp_pending
                on o.organization_id = gp_pending.organization_id
            left join ic_overdue
                on o.organization_id = ic_overdue.organization_id
            left join eor_overdue
                on o.organization_id = eor_overdue.organization_id
            left join ic_pending
                on o.organization_id = ic_pending.organization_id
            left join gp_soft_hard_churn as gp_churn
                on o.organization_id = gp_churn.organization_id
            left join usp_overdue
                on o.organization_id = usp_overdue.organization_id
            left join high_growth_flag
                on o.organization_id = high_growth_flag.organization_id
            left join payroll_funding_reminders_list as pfrl
                on o.organization_id = pfrl.organization_id
            left join payroll_funding_reminders_dates as pfrd
                on o.organization_id = pfrd.organization_id
            left join org_tool_usage as otu
                on o.organization_id = otu.organization_id
            left join business_unit_metrics
                on o.organization_id = business_unit_metrics.organization_id
            left join csm_segment
                on o.organization_id = csm_segment.organization_id
            left join dlm_enrollment as dlm
                on o.organization_uuid = dlm.organization_uuid
            left join safeguard_migration_status as sms
                on o.organization_id = sms.organization_id
            left join success_organization as sorg
                on o.organization_id = sorg.organization_id
            left join deel_it_churn_status as dcs
                on o.organization_id = dcs.organization_id
            left join gsc_churn_project as gsc
                on o.organization_id::text = gsc.organization_id
            left join active_hris_pwac_contracts as ahpc
                on o.organization_id = ahpc.organization_id
            left join deel_it
                on o.organization_id = deel_it.organization_id
            left join renewal_date as rwd
                on o.organization_id = rwd.organization_id
            left join admin_tags as tag
                on o.organization_id = tag.organization_id
    )

    select *
    from final

{% endsnapshot %}

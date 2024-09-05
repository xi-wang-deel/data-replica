-- int_organization_features_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core', 'product_usage']
  )
}}

with daily_organization_spine as ( -- import date / contract_id values for date spine
    select
        reporting_date,
        organization_id
    from {{ ref('int_organization_spine_daily') }}
    where organization_id != 'no_organization_attributed'
    group by all
),

deel_ai__count_deel_ai_conversations as (
    select
        created_at::date as start_date,
        created_at::date as end_date, -- measuring occurrence as instance in time
        organization_id,
        'ai' as feature_category,
        'deel_ai' as feature_name,
        'count_deel_ai_conversations' as metric_name,
        count(*) as metric_result
    from {{ ref('stg_deel_wiki__conversations') }}
    where user_category in ('client', 'worker')
    group by all
),

-- CTE for the count_quotes_w_early_invoice_enabled_90d metric
-- Only counts contracts created between 90 days prior to the reporting_date and the reporting_date itself
eor__count_quotes_w_early_invoice_enabled_90d as (

    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'eor' as feature_category,
        'eor_early_invoicing' as feature_name,
        'count_quotes_w_early_invoice_enabled_90d' as metric_name,
        count(distinct eor.eor_contract_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_eor_contracts') }} as eor
            on
                org.organization_id = eor.organization_id
                and eor.created_at::date between org.reporting_date::date - 90 and org.reporting_date::date
                and eor.is_early_invoice_enabled
    group by all

),

-- CTE for the count_quotes_used_template_90d metric
-- Only counts contracts created between 90 days prior to the reporting_date and the reporting_date itself
eor_onboarding__count_quotes_used_template_90d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'eor' as feature_category,
        'eor_onboarding_job_templates' as feature_name,
        'count_quotes_used_template_90d' as metric_name,
        count(distinct eor.eor_contract_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_eor_contracts') }} as eor
            on
                org.organization_id = eor.organization_id
                and eor.created_at::date between org.reporting_date::date - 90 and org.reporting_date::date
                and eor.is_job_scope_and_title_from_template
    group by all
),

-- CTE for the is_auto_quote_validation_passed metric
-- Only counts contracts created between 90 days prior to the reporting_date and the reporting_date itself
eor_onboarding__count_quotes_pass_validation_90d as (

    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'eor' as feature_category,
        'eor_onboarding_quote_automation' as feature_name,
        'count_quotes_pass_automation_90d' as metric_name,
        count(distinct eor.eor_contract_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_eor_contracts') }} as eor
            on
                org.organization_id = eor.organization_id
                and eor.created_at::date between org.reporting_date::date - 90 and org.reporting_date::date
                and eor.is_auto_quote_validation_passed
    group by all

),

-- CTE for the count_terminations_sign_off_in_platform_client_90d metric
-- Only counts contracts with termination docs submitted between 90 days prior to the reporting_date and the reporting_date itself
eor_terminations___count_terminations_sign_off_in_platform_client_90d as (

    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'eor' as feature_category,
        'eor_termination_documents_signed_in_platform_client' as feature_name,
        'count_terminations_sign_off_in_platform_client_90d' as metric_name,
        count(distinct t.eor_contract_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_eor_contracts') }} as eor
            on org.organization_id = eor.organization_id
        inner join {{ ref('int_eor_termination_flows') }} as t
            on
                eor.eor_contract_id = t.eor_contract_id
                and t.status = 'COMPLETED'
                and t.documents_step__confirmed_at::date between org.reporting_date::date - 90 and org.reporting_date::date
                and t.client_documents_sent_offline = true
    group by all

),

-- CTE for the count_terminations_sign_off_in_platform_employee_90d metric
-- Only counts contracts with termination docs submitted between 90 days prior to the reporting_date and the reporting_date itself
eor_terminations___count_terminations_sign_off_in_platform_employee_90d as (

    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'eor' as feature_category,
        'eor_termination_documents_signed_in_platform_employee' as feature_name,
        'count_terminations_sign_off_in_platform_employee_90d' as metric_name,
        count(distinct t.eor_contract_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_eor_contracts') }} as eor
            on org.organization_id = eor.organization_id
        inner join {{ ref('int_eor_termination_flows') }} as t
            on
                eor.eor_contract_id = t.eor_contract_id
                and t.status = 'COMPLETED'
                and t.documents_step__confirmed_at::date between org.reporting_date::date - 90 and org.reporting_date::date
                and t.employee_documents_sent_offline = true
    group by all

),

-- CTE for the cum_count_contracts_created_w_cost_calculator metric
-- Counts contracts created via the cost calculator through the org's history from 2024-08-27 (when data was made available) onwards
eor_cost_calculator___cum_count_contracts_created_w_cost_calculator as (

    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'eor' as feature_category,
        'eor_cost_calculator' as feature_name,
        'cum_count_contracts_created_w_cost_calculator' as metric_name,
        count(distinct eor.eor_contract_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_eor_contracts') }} as eor
            on
                org.organization_id = eor.organization_id
                and eor.created_at::date <= org.reporting_date::date
                and eor.origin = 'COST_CALCULATOR'
                and eor.created_at::date >= '2024-08-27' -- This is when data was made available for contract being created through cost calculator
    group by all

),

/*  one row per activity by organization and integration_category
    organization is considered to be active for the entire month by definition */
integrations__count_active_orgs as (
    select
        activity_month as start_date,
        last_day(activity_month) as end_date,  /* end of month is considered to be the last day of activity */
        organization_id,
        'integrations' as feature_category,
        'integrations_' || replace(integration_category, ' ', '_') as feature_name,
        'count_' || integration_category || '_' || feature_category || '_org' as metric_name,
        1 as metric_result
    from {{ ref('int_integration_activities_stitched') }}
    where
        is_active = true
        and integration_built_by = 'deel'
    group by all
),


/*  one row per activity by organization
    organization is considered to be active for the entire month by definition */
api__count_active_orgs as (
    select
        reporting_month as start_date,
        last_day(reporting_month) as end_date,  /* end of month is considered to be the last day of activity */
        organization_id,
        'api' as feature_category,
        'api_requests' as feature_name,
        'count_active_api_adopted_org' as metric_name,
        1 as metric_result
    from {{ ref('int_organization_api_monthly') }}
    where
        has_active_api_usage = true
        and request_type in ('direct', 'indirect')
    group by all
),

fintech__count_paid_invoices_w_billing_credits as (
    select
        created_at::date as start_date,
        created_at::date as end_date, -- measuring occurrence as instance in time
        organization_id,
        'fintech' as feature_category,
        'client_payment_billing_credits' as feature_name,
        'count_paid_invoices_w_billing_credits' as metric_name,
        count(*) as metric_result
    from {{ ref('base_invoices') }}
    where
        is_parent_invoice = true
        and status = 'paid'
        and fee_credit_applied > 0
    group by all
),

fintech__count_invoices_w_prefunded_balance as (
    select
        created_at::date as start_date,
        created_at::date as end_date, -- measuring occurrence as instance in time
        organization_id,
        'fintech' as feature_category,
        'client_payment_prefunding' as feature_name,
        'count_invoices_w_prefunded_balance' as metric_name,
        count(*) as metric_result
    from {{ ref('base_invoices') }}
    where
        status = 'paid'
        and type = 'PREPAID_FUNDING_STATEMENT'
    group by all
),

fintech__count_invoices_paid_w_netx_fee as (
    select
        i.created_at::date as start_date,
        i.created_at::date as end_date, -- measuring occurrence as instance in time
        i.organization_id,
        'fintech' as feature_category,
        'client_payment_netx_fee' as feature_name,
        'count_invoices_paid_w_netx_fee' as metric_name,
        count(*) as metric_result
    from {{ ref('stg_deel_public__service_reports') }} as sr
        left join {{ ref('base_invoices') }} as i
            on sr.invoice_id = i.invoice_id
    where
        i.status = 'paid'
        and sr.type = 'netx_fee'
    group by all
),

equity__count_hris_profiles_w_equity as (
    select
        min(first_equity_grant_at::date) as start_date,
        coalesce(max(deactivated_at::date), current_date) as end_date,
        organization_id,
        'equity' as feature_category,
        'equity_grants' as feature_name,
        'count_hris_profiles_w_equity_grant' as metric_name,
        count(distinct hris_profile_id) as metric_result
    from {{ ref('int_hris_profile_monthly') }}
    where
        total_number_of_equity_grants > 0
    group by all
),

equity__count_hris_profiles_eor_equity_enabled as (
    select
        min(activated_at::date) as start_date,
        coalesce(max(deactivated_at::date), current_date) as end_date,
        organization_id,
        'equity' as feature_category,
        'eor_equity_service' as feature_name,
        'count_hris_profiles_eor_equity_enabled' as metric_name,
        count(distinct hris_profile_id) as metric_result
    from {{ ref('int_hris_profile_monthly') }}
    where
        is_hris_profile_eor_equity_enabled_on_date = true
    group by all
),

fintech__count_orgs_w_lpf_fee as (
    select
        i.created_at::date as start_date,
        i.created_at::date as end_date, -- measuring occurrence as instance in time
        i.organization_id,
        'fintech' as feature_category,
        'client_late_payment_fee' as feature_name,
        'cnt_invoices_w_paid_lpf' as metric_name,
        count(*) as metric_result
    from {{ ref('stg_deel_public__service_reports') }} as sr
        inner join {{ ref('base_invoices') }} as i
            on sr.invoice_id = i.invoice_id
    where
        i.status = 'paid'
        and sr.type = 'finance_late_payment_fee'
    group by all
),

fintech__count_orgs_w_client_balances as (
    select
        bt.created_at::date as start_date,
        bt.created_at::date as end_date, -- measuring occurrence as instance in time
        bt.organization_id,
        'fintech' as feature_category,
        'client_w_client_balances' as feature_name,
        'cnt_client_balance_transactions' as metric_name,
        count(*) as metric_result
    from {{ ref('int_client_balance_transactions') }} as bt
    group by all
),

organization_feature_union as ( -- Union all organization feature CTE's into one table
    select *
    from deel_ai__count_deel_ai_conversations

    union all

    select *
    from eor__count_quotes_w_early_invoice_enabled_90d

    union all

    select *
    from eor_onboarding__count_quotes_used_template_90d

    union all

    select *
    from eor_onboarding__count_quotes_pass_validation_90d

    union all

    select *
    from eor_terminations___count_terminations_sign_off_in_platform_client_90d

    union all

    select *
    from eor_terminations___count_terminations_sign_off_in_platform_employee_90d

    union all

    select *
    from eor_cost_calculator___cum_count_contracts_created_w_cost_calculator

    union all

    select *
    from fintech__count_paid_invoices_w_billing_credits

    union all

    select *
    from fintech__count_invoices_w_prefunded_balance

    union all

    select *
    from fintech__count_invoices_paid_w_netx_fee

    union all

    select *
    from integrations__count_active_orgs

    union all

    select *
    from equity__count_hris_profiles_w_equity

    union all

    select *
    from equity__count_hris_profiles_eor_equity_enabled

    union all

    select *
    from api__count_active_orgs

    union all

    select *
    from fintech__count_orgs_w_lpf_fee

    union all

    select *
    from fintech__count_orgs_w_client_balances

),

final as ( -- Join daily_contract_spine to the contract features union cte
    select
        {{ dbt_utils.generate_surrogate_key(
            ['spine.reporting_date', 'spine.organization_id', 'ofu.feature_category', 'ofu.feature_name', 'ofu.metric_name']
        ) }} as unique_key,

        spine.reporting_date,
        spine.organization_id,

        ofu.feature_category,
        ofu.feature_name,
        ofu.metric_name,
        ofu.metric_result

    from daily_organization_spine as spine
        left join organization_feature_union as ofu
            on
                spine.reporting_date between ofu.start_date and ofu.end_date
                and spine.organization_id = ofu.organization_id
)

select *
from final

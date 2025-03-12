-- int_organization_features_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    snowflake_warehouse = 'TRANSFORMING_S',
    tags = ['core', 'product_data_hub'],
  )
}}

with daily_organization_spine as ( -- import date / contract_id values for date spine
    select
        reporting_date,
        organization_id
    from {{ ref('int_organization_spine_daily') }}
    where organization_id != 'no_organization_attributed'
),

deel_ai__count_deel_ai_conversations as (
    select
        conversation_initiated_at::date as start_date,
        conversation_initiated_at::date as end_date, -- measuring occurrence as instance in time
        organization_id,
        'ai' as feature_category,
        'deel_ai' as feature_name,
        'count_deel_ai_conversations' as metric_name,
        count(distinct conversation_id) as metric_result
    from {{ ref('int_deel_ai_conversation_messages') }}
    where
        user_category in ('client', 'worker')
        and organization_id is not null
        and organization_id != '0'  -- internal users excluded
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

-- CTE for the deel engage adoption metric
-- Counts if the organization had assignments
engage___count_engage_assignments_created as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'engage' as feature_category,
        'deel_engage_adoption' as feature_name,
        'count_engage_assignments' as metric_name,
        count(distinct assignments.unique_key) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('stg_deel_engage__companies') }} as companies
            on org.organization_id = companies.deel_organization_id
        left join {{ ref('int_deel_engage_assignments') }} as assignments
            on
                companies.deel_organization_id = assignments.organization_id
                and assignments.created_at::date = org.reporting_date::date
        left join {{ ref('int_organization_engage_daily') }} as engage_daily
            on
                org.organization_id = engage_daily.organization_id
                and org.reporting_date = engage_daily.reporting_date
    where engage_daily.organization_id is not null
    group by all
),

-- CTE for the deel engage enabled metric
engage___count_engage_organizations_enabled as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'engage' as feature_category,
        'deel_engage_enabled' as feature_name,
        'is_org_deel_engage_enabled' as metric_name,
        1::integer as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_organization_engage_daily') }} as engage_daily
            on
                org.organization_id = engage_daily.organization_id
                and org.reporting_date = engage_daily.reporting_date
    where engage_daily.is_deel_engage_enabled = true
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

-- CTE for the is_org_an_eor_cost_calculator_user metric
-- Only counts contracts with calculator usage between 90 days prior to the reporting_date and the reporting_date itself
eor_cost_calculator___is_org_an_eor_cost_calculator_user as (

    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'eor' as feature_category,
        'eor_cost_calculator' as feature_name,
        'is_org_an_eor_cost_calculator_user' as metric_name,
        1::integer as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_amplitude_events') }} as evt
            on
                org.organization_id = evt.organization_id
                and lower(evt.event_type) = 'eor cost calculator - start employee cost calculation'
                and evt.event_at::date between org.reporting_date::date - 90 and org.reporting_date::date
    group by all

),

-- CTE for the count_eor_active_contracts_w_custom_ea metric
eor_custom_employee_agreements___is_org_using_custom_ea as (

    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'eor' as feature_category,
        'eor_custom_employee_agreements' as feature_name,
        'is_org_using_custom_ea' as metric_name,
        1::integer as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_eor_contract_templates') }} as t
            on
                org.organization_id = t.organization_id
                and t.status = 'IN_PRODUCTION'
    group by all

),

-- CTE for the count_eor_contracts_w_ai_passport_validation metric
-- Only counts contracts with validation logs created between 90 days prior to the reporting_date and the reporting_date itself
eor_onboarding_ai_passport_validation___count_eor_contracts_w_ai_passport_validation as (

    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'eor' as feature_category,
        'eor_onboarding_ai_passport_validation' as feature_name,
        'count_eor_contracts_w_ai_passport_validation' as metric_name,
        count(distinct logs.contract_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_eor_contracts') }} as eor
            on org.organization_id = eor.organization_id
        inner join {{ ref('stg_deel_public__compliance_docs_validation_logs') }} as logs
            on
                eor.eor_employee_contract_id = logs.contract_id
                and eor.eor_type in ('affiliate', 'deel')
                and eor.is_internal = false
                and eor.is_probable_fake_quote = false
                and logs.validation_created_at::date between org.reporting_date::date - 90 and org.reporting_date::date
    group by all

),

-- CTE for the count_eor_contracts_with_time_off_requested metric
-- Only counts contracts with time-off requested between 90 days prior to the reporting_date and the reporting_date itself
eor_time_off_request___count_eor_contracts_with_time_off_requested as (

    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'eor' as feature_category,
        'eor_time_off_request' as feature_name,
        'count_eor_contracts_with_time_off_requested' as metric_name,
        count(distinct eor.eor_contract_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_eor_contracts') }} as eor
            on org.organization_id = eor.organization_id
        inner join {{ ref('time_off_requests') }} as tor
            on
                eor.worker_profile_id = tor.requestor_profile_id
                and eor.has_termination_details = false
                and eor.eor_type in ('affiliate', 'deel')
                and eor.is_internal = false
                and eor.is_probable_fake_quote = false
                and tor.created_at::date between org.reporting_date::date - 90 and org.reporting_date::date
    group by all

),

-- CTE for the is_org_an_entity_calculator_user metric
-- Only counts contracts with calculator usage between 90 days prior to the reporting_date and the reporting_date itself
eor_own_entity_calculator___is_org_an_entity_calculator_user as (

    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'eor' as feature_category,
        'eor_own_entity_calculator' as feature_name,
        'is_org_an_entity_calculator_user' as metric_name,
        1::integer as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_amplitude_events') }} as evt
            on
                org.organization_id = evt.organization_id
                and evt.page_path = '/services/hiring-tools'
                and lower(evt.product) = 'eor vs entity calculator'
                and evt.event_at::date between org.reporting_date::date - 90 and org.reporting_date::date
    group by all

),

-- CTE for the is_org_an_offboarding_cost_calculator_user metric
-- Only counts contracts with calculator usage between 90 days prior to the reporting_date and the reporting_date itself
eor_offboarding_cost_calculator___is_org_an_offboarding_cost_calculator_user as (

    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'eor' as feature_category,
        'eor_offboarding_cost_calculator' as feature_name,
        'is_org_an_offboarding_cost_calculator_user' as metric_name,
        1::integer as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_amplitude_events') }} as evt
            on
                org.organization_id = evt.organization_id
                and lower(evt.event_type) = 'offboarding calculator - calculate cost'
                and evt.event_at::date between org.reporting_date::date - 90 and org.reporting_date::date
    group by all

),

-- CTE for the is_org_a_bulk_cost_calculator_user metric
-- Only counts contracts with calculator usage between 90 days prior to the reporting_date and the reporting_date itself
eor_bulk_cost_calculator___is_org_a_bulk_cost_calculator_user as (

    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'eor' as feature_category,
        'eor_bulk_cost_calculator' as feature_name,
        'is_org_a_bulk_cost_calculator_user' as metric_name,
        1::integer as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_amplitude_events') }} as evt
            on
                org.organization_id = evt.organization_id
                and lower(evt.event_type) = 'eor cost calculator - start multi employee cost calculation'
                and evt.event_at::date between org.reporting_date::date - 90 and org.reporting_date::date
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
        org.reporting_date as start_date,
        org.reporting_date as end_date, -- measuring occurrence as instance in time
        org.organization_id,
        'fintech' as feature_category,
        'client_payment_billing_credits' as feature_name,
        'count_paid_invoices_w_billing_credits' as metric_name,
        count(*) as metric_result
    from daily_organization_spine as org
        left join {{ ref('int_payment_statements') }} as ps
            on
                org.organization_id = ps.organization_id
                -- we want to be able to count occurences in the last 30 days to be able to report on monthly
                and ps.created_at::date between org.reporting_date::date - 30 and org.reporting_date::date
    where
        ps.status = 'paid'
        and ps.fee_credit_applied > 0
    group by all
),

fintech__count_invoices_w_prefunded_balance as (
    select
        org.reporting_date as start_date,
        org.reporting_date as end_date, -- measuring occurrence as instance in time
        org.organization_id,
        'fintech' as feature_category,
        'client_payment_prefunding' as feature_name,
        'count_invoices_w_prefunded_balance' as metric_name,
        count(*) as metric_result
    from daily_organization_spine as org
        left join {{ ref('int_child_invoices') }} as ci
            on
                org.organization_id = ci.organization_id
                and ci.created_at::date between org.reporting_date::date - 30 and org.reporting_date::date
    where
        ci.status = 'paid'
        and ci.type = 'PREPAID_FUNDING_STATEMENT'
    group by all
),

fintech__count_invoices_paid_w_netx_fee as (
    select
        org.reporting_date as start_date,
        org.reporting_date as end_date, -- measuring occurrence as instance in time
        org.organization_id,
        'fintech' as feature_category,
        'client_payment_netx_fee' as feature_name,
        'count_invoices_paid_w_netx_fee' as metric_name,
        count(*) as metric_result
    from daily_organization_spine as org
        left join (
                {{ dbt_utils.union_relations([
                    ref('int_child_invoices'),
                    ref('int_payment_statements'),
                    ref('int_refund_statements'),
                    ref('int_credit_notes')
                ]) }}
        ) as i
            on
                org.organization_id = i.organization_id
                and i.created_at::date between org.reporting_date::date - 30 and org.reporting_date::date
        left join {{ ref('stg_deel_public__service_reports') }} as sr
            on i.invoice_id = sr.invoice_id
    where
        i.status = 'paid'
        and sr.type = 'netx_fee'
    group by all
),

hr__count_time_off_recipients_180d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_time_off' as feature_name,
        'count_time_off_recipients_180d' as metric_name,
        count(distinct time_offs.recipient_profile_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('time_off_requests') }} as time_offs
            on
                org.organization_id = time_offs.organization_id
                and date_trunc(day, time_offs.created_at) between org.reporting_date::date - 180 and org.reporting_date::date

    group by all
),

hr__count_time_off_recipients_180d_no_syncs as (
    select
        time_off.start_date,
        time_off.end_date,
        time_off.organization_id,
        time_off.feature_category,
        time_off.feature_name,
        time_off.metric_name,
        case when exists (
            select 1
            from {{ ref('int_integration_syncs_unioned') }} as syncs
            where
                syncs.organization_id = time_off.organization_id
                and date_trunc(day, syncs.sync_created_at)
                between time_off.end_date - 90 and time_off.end_date
                and syncs.sync_item in ('gp_time_off', 'time_off')
        ) then 0 else time_off.metric_result end as metric_result
    from hr__count_time_off_recipients_180d as time_off
),

hr__count_time_off_uses_30d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_time_off_usage' as feature_name,
        'count_time_off_uses_30d' as metric_name,
        count(distinct time_offs.event_id) as metric_result -- Double-check if this is correct
    from daily_organization_spine as org
        inner join
            ( -- combining the created and updated time off events for each organization
                -- requested time off requests
                select
                    profiles.organization_id,
                    time_offs.requested_at as event_date,
                    time_offs.time_off_id as event_id
                from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
                    left join {{ ref('stg_deel_time_off__profiles') }} as profiles
                        on time_offs.requester_profile_id = profiles.time_off_profile_id

                union all

                -- approved & rejected time off requests
                select
                    profiles.organization_id as organization_id,
                    time_offs.updated_at::date as event_date,
                    time_offs.time_off_id as event_id
                from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
                    left join {{ ref('stg_deel_time_off__profiles') }} as profiles
                        on time_offs.requester_profile_id = profiles.time_off_profile_id
                where lower(time_offs.status) in ('approved', 'rejected')

                union all

                -- created time off policies
                select
                    p.organization_id,
                    p.created_at as event_date,
                    p.policy_id as event_id
                from {{ ref('stg_deel_time_off__policies') }} as p
                where policy_origin_type = 'CLIENT'

                union all

                -- updated time off policies
                select
                    p.organization_id,
                    p.updated_at as event_date,
                    p.policy_id as event_id

                from {{ ref('stg_deel_time_off__policies') }} as p
                where policy_origin_type = 'CLIENT'

            ) as time_offs
            on
                org.organization_id = time_offs.organization_id
                and date_trunc(day, time_offs.event_date) between org.reporting_date::date - 30 and org.reporting_date::date
    group by all
),

hr__count_mass_edits_30d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_mass_editing' as feature_name,
        'count_mass_edits_30d' as metric_name,
        count(distinct mer.mass_edit_request_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('stg_deel_hr__mass_edit_requests') }} as mer
            on
                org.organization_id = mer.organization_id
                and date_trunc(day, mer.created_at) between org.reporting_date::date - 30 and org.reporting_date::date
    group by all
),

hr__count_workflows_30d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_workflows_engagement' as feature_name,
        'count_workflows_30d' as metric_name,
        count(distinct hw.workflow_id) as metric_result
    from daily_organization_spine as org
        inner join (
            select
                hris_workflows.organization_id as organization_id,
                hris_workflows.created_at::date as event_date,
                hris_workflows.hris_workflow_id as workflow_id
            from {{ ref('stg_deel_public__hris_workflows') }} as hris_workflows

            union all

            select
                hris_workflows.organization_id as organization_id,
                workflow_histories.execution_date::date as event_date,
                workflow_histories.hris_workflow_execution_id as workflow_id
            from {{ ref('stg_deel_public__hris_workflows') }} as hris_workflows
                inner join {{ ref('stg_deel_public__hris_workflow_histories') }} as workflow_histories
                    on
                        hris_workflows.hris_workflow_id = workflow_histories.hris_workflow_id
                        and workflow_histories.status = 'SUCCESS'
        ) as hw
            on
                org.organization_id = hw.organization_id
                and date_trunc(day, hw.event_date) between org.reporting_date::date - 30 and org.reporting_date::date
    group by all
),

hr__count_active_workflows as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_workflows_adoption' as feature_name,
        'count_active_workflows' as metric_name,
        count(distinct hws.id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('deel_public__hris_workflows_snapshot') }} as hws
            on
                hws.organization_id::varchar = org.organization_id
                and org.reporting_date between date(hws.dbt_valid_from) and coalesce(date(hws.dbt_valid_to), current_date)
    where hws.is_active
    group by all
),

hr__count_direct_employees_onboarded_30d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_direct_employee_onboarding' as feature_name,
        'count_direct_employees_onboarded_30d' as metric_name,
        count(distinct c.contract_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_contracts') }} as c
            on
                org.organization_id = c.organization_id
                and c.contract_type_main = 'hris'
                and date_trunc(day, c.activated_at) between org.reporting_date::date - 30 and org.reporting_date::date
    group by all
),

hr__count_direct_employees_offboarded_30d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_direct_employee_offboarding' as feature_name,
        'count_direct_employees_offboarded_30d' as metric_name,
        count(distinct c.contract_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_contracts') }} as c
            on
                org.organization_id = c.organization_id
                and c.contract_type_main = 'hris'
                and date_trunc(day, c.deactivated_at) between org.reporting_date::date - 30 and org.reporting_date::date
    group by all
),

hr__count_direct_employees_logins_30d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_direct_employee_logins' as feature_name,
        'count_direct_employee_logins_30d' as metric_name,
        count(events.profile_event_id) as metric_result
    from {{ ref('stg_deel_public__profile_events') }} as events
        inner join {{ ref('stg_deel_public__profile') }} as profile
            on events.profile_id = profile.profile_id
        inner join {{ ref('base_profile_organization_mapping') }} as mapping
            on profile.profile_id = mapping.profile_id
        inner join daily_organization_spine as org
            on
                mapping.organization_id = org.organization_id
                and events.created_at::date between org.reporting_date::date - 30 and org.reporting_date::date
    where
        events.type = 'login'
        and profile.profile_type = 'hris_direct_employee'
    group by all
),

hr__count_dashboard_usage_30d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_dashboards' as feature_name,
        'count_dashboard_usage_30d' as metric_name,
        count(distinct events.event_id) as metric_result
    from daily_organization_spine as org
        inner join (
            select
                coalesce(org.organization_id, events.organization_id)::number as organization_id,
                events.event_uuid as event_id,
                events.event_at::date as event_date
            from {{ ref('int_amplitude_events') }} as events
                left join {{ ref('stg_deel_public__organizations') }} as org
                    on events.organization_uuid = org.organization_uuid
            where
                ((
                    contains(lower(events.page_url), 'analytics')
                    and not contains(lower(events.page_url), 'reports')
                )
                or contains(lower(events.page_url), 'dashboards'))
                and events.page_domain = 'app.deel.com' -- there are also dashboards in admin
                and events.is_deel_internal = false
                and events.combined_profile_id is not null
        ) as events
            on
                org.organization_id = events.organization_id
                and date_trunc(day, events.event_date) between org.reporting_date::date - 30 and org.reporting_date::date
    group by all
),

hr__count_custom_reports_30d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_custom_reports' as feature_name,
        'count_custom_reports_30d' as metric_name,
        count(distinct reports.data_id) as metric_result
    from daily_organization_spine as org
        inner join
            ( -- combining FE metrics (views and downloads) with BE metrics (created and updated) for custom data reports
            -- created reports
                select
                    profile.last_organization_id as organization_id,
                    custom_data.created_at::date as event_date,
                    custom_data.custom_data_reports_id::varchar as data_id
                from {{ ref('stg_deel_public__custom_data_reports') }} as custom_data
                    inner join {{ ref('stg_deel_public__profile') }} as profile
                        on custom_data.profile_id = profile.profile_id

                union all

                -- views and downloads
                select
                    coalesce(org.organization_id, events.organization_id)::number as organization_id,
                    events.event_at::date as event_date,
                    events.event_uuid as event_id
                from {{ ref('int_amplitude_events') }} as events
                    left join {{ ref('stg_deel_public__organizations') }} as org
                        on events.organization_uuid = org.organization_uuid
                where
                    lower(events.event_action) in ('view as a report', 'download report')
                    and events.page_domain = 'app.deel.com'
                    and events.is_deel_internal = false

                union all

                -- page views
                select
                    coalesce(org.organization_id, events.organization_id)::number as organization_id,
                    events.event_at::date as event_date,
                    events.event_uuid as event_id
                from {{ ref('int_amplitude_events') }} as events
                    left join {{ ref('stg_deel_public__organizations') }} as org
                        on events.organization_uuid = org.organization_uuid
                where
                    contains(lower(events.page_url), 'analytics/reports')
                    and events.page_domain = 'app.deel.com'
                    and events.is_deel_internal = false
            ) as reports
            on
                org.organization_id = reports.organization_id
                and date_trunc(day, reports.event_date) between org.reporting_date::date - 30 and org.reporting_date::date
    group by all
),

hr__count_org_chart_relationships_30d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_org_chart_relationships' as feature_name,
        'count_org_chart_uses_30d' as metric_name,
        count(distinct events.event_id) as metric_result
    from daily_organization_spine as org
        inner join
            (
                --create org structures
                select
                    organization_id as organization_id,
                    created_at::date as event_date,
                    hris_org_structure_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_org_structures') }}
                where org_structure_type = 'DEFAULT' -- get only the ones that the org actually used as activity

                union all

                -- assigned a position - usage of org structures
                select
                    hos.organization_id as organization_id,
                    hp.created_at::date as event_date,
                    hp.hris_position_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_positions') }} as hp
                    inner join {{ ref('stg_deel_public__hris_teams') }} as ht
                        on hp.hris_team_id = ht.hris_team_id
                    inner join {{ ref('stg_deel_public__hris_org_structures') }} as hos
                        on ht.hris_org_structure_id = hos.hris_org_structure_id

                union all

                --create a relationships
                select
                    organization_id as organization_id,
                    created_at::date as event_date,
                    hris_relationship_type_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_relationship_types') }}
                where is_default = false -- get only the ones that the org actually used as activity

                union all

                -- usage of relationships
                select
                    organization_id as organization_id,
                    created_at::date as event_date,
                    hris_relationship_id::varchar as event_id
                from {{ ref('int_deel_hr__hris_relationships') }}

                union all

                --usage of org chart - original query
                select
                    profiles.last_organization_id as organization_id,
                    events.event_at::date as event_date,
                    events.event_uuid as event_id
                from {{ ref('int_amplitude_events') }} as events
                    inner join {{ ref('int_profile') }} as profiles
                        on events.profile_id = profiles.profile_id
                where
                    contains(events.page_url, 'organization-chart')
                    and events.is_deel_internal = false
            ) as events
            on
                org.organization_id = events.organization_id
                and date_trunc(day, events.event_date) between org.reporting_date::date - 30 and org.reporting_date::date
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
        org.reporting_date as start_date,
        org.reporting_date as end_date, -- measuring occurrence as instance in time
        org.organization_id,
        'fintech' as feature_category,
        'client_late_payment_fee' as feature_name,
        'cnt_invoices_w_paid_lpf' as metric_name,
        count(*) as metric_result
    from daily_organization_spine as org
        inner join (
                {{ dbt_utils.union_relations([
                    ref('int_child_invoices'),
                    ref('int_payment_statements'),
                    ref('int_refund_statements'),
                    ref('int_credit_notes')
                ]) }}
        ) as i
            on
                org.organization_id = i.organization_id
                and i.created_at::date between org.reporting_date::date - 30 and org.reporting_date::date
        left join {{ ref('stg_deel_public__service_reports') }} as sr
            on i.invoice_id = sr.invoice_id
    where
        i.status = 'paid'
        and sr.type = 'finance_late_payment_fee'
    group by all
),

fintech__count_orgs_w_client_balances as (
    select
        org.reporting_date as start_date,
        org.reporting_date as end_date, -- measuring occurrence as instance in time
        org.organization_id,
        'fintech' as feature_category,
        'client_w_client_balances' as feature_name,
        'cnt_client_balance_transactions' as metric_name,
        count(*) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_client_balance_transactions') }} as bt
            on
                org.organization_id = bt.organization_id
                and bt.created_at::date between org.reporting_date::date - 30 and org.reporting_date::date
    group by all
),

fintech__count_orgs_w_pull_payment_method as (
    select
        org.reporting_date as start_date,
        org.reporting_date as end_date, -- measuring occurrence as instance in time
        org.organization_id,
        'fintech' as feature_category,
        'client_w_pull_payment_method' as feature_name,
        'cnt_client_pull_payment_org' as metric_name,
        1 as metric_result
    from daily_organization_spine as org
        left join {{ ref('int_payment_statements') }} as ps
            on
                org.organization_id = ps.organization_id
                and ps.paid_at::date between org.reporting_date::date - 30 and org.reporting_date::date
    where
        ps.status = 'paid'
        and ps.payment_method_type = 'pull'
    group by all
),

fintech__count_orgs_w_push_payment_method as (
    select
        org.reporting_date as start_date,
        org.reporting_date as end_date, -- measuring occurrence as instance in time
        org.organization_id,
        'fintech' as feature_category,
        'client_w_push_payment_method' as feature_name,
        'cnt_client_push_payment_org' as metric_name,
        1 as metric_result
    from daily_organization_spine as org
        left join {{ ref('int_payment_statements') }} as ps
            on
                org.organization_id = ps.organization_id
                and ps.paid_at::date between org.reporting_date::date - 30 and org.reporting_date::date
    where
        ps.status = 'paid'
        and ps.payment_method_type = 'push'
    group by all
),

contractors__count_orgs_w_mass_line_item_uploads_30_d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'contractors' as feature_category,
        'mass_line_item_uploads' as feature_name,
        'count_orgs_w_mass_line_item_uploads_30d' as metric_name,
        1 as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_profile') }} as p
            on org.organization_id = p.last_organization_id
        inner join {{ ref('stg_deel_public__async_tasks') }} as at
            on
                p.profile_id = at.profile_id
                and date_trunc(day, at.created_at) between org.reporting_date::date - 30 and org.reporting_date::date
                and at.task_type = 'IC_CSV_UPLOADS'
    group by all
),

contracts__count_orgs_w_multiple_signatories_toggle as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'contracts' as feature_category,
        'contracts_multiple_signatories_enablement' as feature_name,
        'count_orgs_w_multiple_signatories_toggle' as metric_name,
        1 as metric_result
    from daily_organization_spine as org
        inner join {{ ref('stg_deel_public__organizations') }} as p
            on org.organization_id = p.organization_id
    where lower(p.multiple_signatures) in ('required', 'optional')
    group by all
),

on__background_checks_types_last_3_contracts as (
-- CTE for all different contract types adoption only taking into account eligible contracts
    select
        bgc_spine.date as start_date,
        bgc_spine.date as end_date,
        bgc_spine.organization_id,
        'onboarding' as feature_category,
        bgc_spine.bgc_name as feature_name,
        concat('count_contracts_w_bgc_', bgc_spine.bgc_name, '_last_3_contracts') as metric_name,
        count(distinct case when bgc_spine.has_background_check then bgc_spine.contract_oid end) as metric_result
    from {{ ref('int_background_checks_daily_adoption') }} as bgc_spine
    where bgc_spine.bgc_name != 'background_checks'
    group by 1, 2, 3, 4, 5, 6
),

on__background_checks_last_3_contracts as (
-- CTE for BGC feature overall adoption (including all types)
    select
        bgc_spine.date as start_date,
        bgc_spine.date as end_date,
        bgc_spine.organization_id,
        'onboarding' as feature_category,
        'background_checks' as feature_name,
        concat('count_contracts_w_bgc_last_3_contracts') as metric_name,
        count(distinct case when bgc_spine.has_background_check then bgc_spine.contract_oid end) as metric_result
    from {{ ref('int_background_checks_daily_adoption') }} as bgc_spine
    where bgc_spine.bgc_name = 'background_checks'
    group by 1, 2, 3, 4, 5, 6
),

hr__count_orgs_w_deel_hr_setup_date as (
    select
        min(reporting_date) as start_date,
        current_date as end_date,
        organization_id,
        'hr' as feature_category,
        'deel_hr_setup' as feature_name,
        'count_orgs_w_deel_hr_setup_date' as metric_name,
        count(distinct organization_id) as metric_result
    from {{ ref('int_deel_hr_activation_setup') }}
    where has_setup_moment_on_date and reporting_date is not null
    group by all
),

peo__is_peo_autopayroll_activated as (
    select
        min(flows.created_at)::date as start_date,
        current_date as end_date,
        flows.organization_id,
        'peo' as feature_category,
        'peo_autopayroll' as feature_name,
        'is_peo_autopayroll_activated' as metric_name,
        1 as metric_result
    from {{ ref('stg_deel_public__hris_workflows') }} as flows
        inner join {{ ref('int_product_activations') }} as pa
            on flows.organization_id = pa.organization_id
        left join {{ ref('deel_hr_hris_workflow_actions') }} as act
            on flows.hris_workflow_id = act.hris_workflow_id
    where
        flows.is_active
        and pa.is_deel_peo_enabled
        and lower(act.action_display_name) = 'automate payroll'
    group by all

),

fintech__automated_payments as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'fintech' as feature_category,
        'client_payment_automated_payments' as feature_name,
        'count_orgs_w_automated_payments' as metric_name,
        -- we only want to count those orgs with non pull methods
        iff(boolor_agg(abc.payment_method_type = 'pull') = true, 1, 0) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_auto_billing_configurations') }} as abc
            on
                org.reporting_date >= abc.created_at and org.reporting_date <= coalesce(abc.deleted_at, current_date)
                and org.organization_id = abc.organization_id
    group by all
),

fintech__automated_billing as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'fintech' as feature_category,
        'client_payment_automated_billing' as feature_name,
        'count_orgs_w_automated_billing' as metric_name,
        -- we only want to count those orgs with non pull methods
        iff(boolor_agg(abc.payment_method_type != 'pull') = true, 1, 0) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_auto_billing_configurations') }} as abc
            on
                org.reporting_date >= abc.created_at and org.reporting_date <= coalesce(abc.deleted_at, current_date)
                and org.organization_id = abc.organization_id
    group by all
),

temp_hr__count_time_off_uses as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_time_off_usage' as feature_name,
        'count_time_off_uses' as metric_name,
        count(distinct time_offs.event_id) as metric_result -- Double-check if this is correct
    from daily_organization_spine as org
        inner join
            ( -- combining the created and updated time off events for each organization
                -- requested time off requests
                select
                    profiles.organization_id,
                    time_offs.requested_at as event_date,
                    time_offs.time_off_id as event_id
                from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
                    left join {{ ref('stg_deel_time_off__profiles') }} as profiles
                        on time_offs.requester_profile_id = profiles.time_off_profile_id

                union all

                -- approved & rejected time off requests
                select
                    profiles.organization_id as organization_id,
                    time_offs.updated_at::date as event_date,
                    time_offs.time_off_id as event_id
                from {{ ref('stg_deel_time_off__time_offs') }} as time_offs
                    left join {{ ref('stg_deel_time_off__profiles') }} as profiles
                        on time_offs.requester_profile_id = profiles.time_off_profile_id
                where lower(time_offs.status) in ('approved', 'rejected')

                union all

                -- created time off policies
                select
                    p.organization_id,
                    p.created_at as event_date,
                    p.policy_id as event_id
                from {{ ref('stg_deel_time_off__policies') }} as p
                where policy_origin_type = 'CLIENT'

                union all

                -- updated time off policies
                select
                    p.organization_id,
                    p.updated_at as event_date,
                    p.policy_id as event_id

                from {{ ref('stg_deel_time_off__policies') }} as p
                where policy_origin_type = 'CLIENT'

            ) as time_offs
            on
                org.organization_id = time_offs.organization_id
                and date_trunc(day, time_offs.event_date) = org.reporting_date::date
    group by all
),

temp_hr__count_mass_edits as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_mass_editing' as feature_name,
        'count_mass_edits' as metric_name,
        count(distinct mer.mass_edit_request_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('stg_deel_hr__mass_edit_requests') }} as mer
            on
                org.organization_id = mer.organization_id
                and date_trunc(day, mer.created_at) = org.reporting_date::date
    group by all
),

temp_hr__count_workflows as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_workflows_engagement' as feature_name,
        'count_workflows' as metric_name,
        count(distinct hw.workflow_id) as metric_result
    from daily_organization_spine as org
        inner join (
            select
                hris_workflows.organization_id as organization_id,
                hris_workflows.created_at::date as event_date,
                hris_workflows.hris_workflow_id as workflow_id
            from {{ ref('stg_deel_public__hris_workflows') }} as hris_workflows

            union all

            select
                hris_workflows.organization_id as organization_id,
                workflow_histories.execution_date::date as event_date,
                workflow_histories.hris_workflow_execution_id as workflow_id
            from {{ ref('stg_deel_public__hris_workflows') }} as hris_workflows
                inner join {{ ref('stg_deel_public__hris_workflow_histories') }} as workflow_histories
                    on
                        hris_workflows.hris_workflow_id = workflow_histories.hris_workflow_id
                        and workflow_histories.status = 'SUCCESS'
        ) as hw
            on
                org.organization_id = hw.organization_id
                and date_trunc(day, hw.event_date) = org.reporting_date::date
    group by all
),

temp_hr__count_direct_employees_onboarded as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_direct_employee_onboarding' as feature_name,
        'count_direct_employees_onboarded' as metric_name,
        count(distinct c.contract_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_contracts') }} as c
            on
                org.organization_id = c.organization_id
                and c.contract_type_main = 'hris'
                and date_trunc(day, c.activated_at) = org.reporting_date::date
    group by all
),

temp_hr__count_direct_employees_offboarded as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_direct_employee_offboarding' as feature_name,
        'count_direct_employees_offboarded' as metric_name,
        count(distinct c.contract_id) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_contracts') }} as c
            on
                org.organization_id = c.organization_id
                and c.contract_type_main = 'hris'
                and date_trunc(day, c.deactivated_at) = org.reporting_date::date
    group by all
),

temp_hr__count_direct_employees_logins as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_direct_employee_logins' as feature_name,
        'count_direct_employee_logins' as metric_name,
        count(events.profile_event_id) as metric_result
    from {{ ref('stg_deel_public__profile_events') }} as events
        inner join {{ ref('stg_deel_public__profile') }} as profile
            on events.profile_id = profile.profile_id
        inner join {{ ref('base_profile_organization_mapping') }} as mapping
            on profile.profile_id = mapping.profile_id
        inner join daily_organization_spine as org
            on
                mapping.organization_id = org.organization_id
                and events.created_at::date = org.reporting_date::date
    where
        events.type = 'login'
        and profile.profile_type = 'hris_direct_employee'
    group by all
),

temp_hr__count_dashboard_usage as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_dashboards' as feature_name,
        'count_dashboard_usage' as metric_name,
        count(distinct events.event_id) as metric_result
    from daily_organization_spine as org
        inner join (
            select
                coalesce(org.organization_id, events.organization_id)::number as organization_id,
                events.event_uuid as event_id,
                events.event_at::date as event_date
            from {{ ref('int_amplitude_events') }} as events
                left join {{ ref('stg_deel_public__organizations') }} as org
                    on org.organization_uuid = events.organization_uuid
            where
                ((
                    contains(lower(events.page_url), 'analytics')
                    and not contains(lower(events.page_url), 'reports')
                )
                or contains(lower(events.page_url), 'dashboards'))
                and events.page_domain = 'app.deel.com' -- there are also dashboards in admin
                and events.is_deel_internal = false
                and events.combined_profile_id is not null
        ) as events
            on
                org.organization_id = events.organization_id
                and date_trunc(day, events.event_date) = org.reporting_date::date
    group by all
),

temp_hr__count_custom_reports as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_custom_reports' as feature_name,
        'count_custom_reports' as metric_name,
        count(distinct reports.data_id) as metric_result
    from daily_organization_spine as org
        inner join
            ( -- combining FE metrics (views and downloads) with BE metrics (created and updated) for custom data reports
            -- created reports
                select
                    profile.last_organization_id as organization_id,
                    custom_data.created_at::date as event_date,
                    custom_data.custom_data_reports_id::varchar as data_id
                from {{ ref('stg_deel_public__custom_data_reports') }} as custom_data
                    inner join {{ ref('stg_deel_public__profile') }} as profile
                        on custom_data.profile_id = profile.profile_id

                union all

                -- views and downloads
                select
                    coalesce(org.organization_id, events.organization_id)::number as organization_id,
                    events.event_at::date as event_date,
                    events.event_uuid as event_id
                from {{ ref('int_amplitude_events') }} as events
                    left join {{ ref('stg_deel_public__organizations') }} as org
                        on events.organization_uuid = org.organization_uuid
                where
                    lower(events.event_action) in ('view as a report', 'download report')
                    and events.page_domain = 'app.deel.com'
                    and events.is_deel_internal = false

                union all

                -- page views
                select
                    coalesce(org.organization_id, events.organization_id)::number as organization_id,
                    events.event_at::date as event_date,
                    events.event_uuid as event_id
                from {{ ref('int_amplitude_events') }} as events
                    left join {{ ref('stg_deel_public__organizations') }} as org
                        on events.organization_uuid = org.organization_uuid
                where
                    contains(lower(events.page_url), 'analytics/reports')
                    and events.page_domain = 'app.deel.com'
                    and events.is_deel_internal = false
            ) as reports
            on
                org.organization_id = reports.organization_id
                and date_trunc(day, reports.event_date) = org.reporting_date::date
    group by all
),

temp_hr__count_org_chart_relationships as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_org_chart_relationships' as feature_name,
        'count_org_chart_uses' as metric_name,
        count(distinct events.event_id) as metric_result
    from daily_organization_spine as org
        inner join
            (
                --create org structures
                select
                    organization_id as organization_id,
                    created_at::date as event_date,
                    hris_org_structure_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_org_structures') }}
                where org_structure_type = 'DEFAULT' -- get only the ones that the org actually used as activity

                union all

                -- assigned a position - usage of org structures
                select
                    hos.organization_id as organization_id,
                    hp.created_at::date as event_date,
                    hp.hris_position_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_positions') }} as hp
                    inner join {{ ref('stg_deel_public__hris_teams') }} as ht
                        on hp.hris_team_id = ht.hris_team_id
                    inner join {{ ref('stg_deel_public__hris_org_structures') }} as hos
                        on ht.hris_org_structure_id = hos.hris_org_structure_id

                union all

                --create a relationships
                select
                    organization_id as organization_id,
                    created_at::date as event_date,
                    hris_relationship_type_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_relationship_types') }}
                where is_default = false -- get only the ones that the org actually used as activity

                union all

                -- usage of relationships
                select
                    organization_id as organization_id,
                    created_at::date as event_date,
                    hris_relationship_id::varchar as event_id
                from {{ ref('int_deel_hr__hris_relationships') }}

                union all

                --usage of org chart - original query
                select
                    profiles.last_organization_id as organization_id,
                    events.event_at::date as event_date,
                    events.event_uuid as event_id
                from {{ ref('int_amplitude_events') }} as events
                    inner join {{ ref('int_profile') }} as profiles
                        on events.profile_id = profiles.profile_id
                where
                    contains(events.page_url, 'organization-chart')
                    and events.is_deel_internal = false
            ) as events
            on
                org.organization_id = events.organization_id
                and date_trunc(day, events.event_date) = org.reporting_date::date
    group by all
),

temp_hr__count_custom_fields_usage as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'temp_hr_habit_calculation' as feature_category,
        'temp_deel_hr_custom_fields_usage' as feature_name,
        'count_custom_fields_used' as metric_name,
        count(custom_fields.custom_field_id) as metric_result
    from daily_organization_spine as org
        inner join
            (-- created custom fields
                select
                    cf.organization_id,
                    cf.created_at as event_date,
                    cf.custom_field_id
                from {{ ref('stg_deel_public__custom_fields') }} as cf

                union all

                -- updated custom fields
                select
                    cf.organization_id,
                    cf.updated_at as event_date,
                    cf.custom_field_id
                from {{ ref('stg_deel_public__custom_fields') }} as cf
                where created_at != updated_at

            ) as custom_fields
            on
                org.organization_id = custom_fields.organization_id
                and custom_fields.event_date::date = org.reporting_date::date
    group by all
),

hr__count_org_structure_usage_30d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_org_structure_usage' as feature_name,
        'count_org_structure_uses_30d' as metric_name,
        count(distinct events.event_id) as metric_result
    from daily_organization_spine as org
        inner join
            (
                --create org structures that are not default
                select
                    organization_id as organization_id,
                    created_at::date as event_date,
                    hris_org_structure_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_org_structures') }}
                where org_structure_type != 'DEPARTMENT'

                union all

                --create teams that are not default
                select
                    hos.organization_id as organization_id,
                    ht.created_at::date as event_date,
                    ht.hris_team_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_org_structures') }} as hos
                    inner join {{ ref('stg_deel_public__hris_teams') }} as ht
                        on hos.hris_org_structure_id = ht.hris_org_structure_id
                where hos.org_structure_type != 'DEPARTMENT'

                union all

                --create relationships that are not default
                select
                    organization_id as organization_id,
                    created_at::date as event_date,
                    hris_relationship_type_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_relationship_types') }}
                where is_default = false -- get only the ones that the org actually used as activity

                union all

                --create teams that are not default
                select
                    hos.organization_id as organization_id,
                    ht.updated_at::date as event_date,
                    ht.hris_team_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_org_structures') }} as hos
                    inner join {{ ref('stg_deel_public__hris_teams') }} as ht
                        on hos.hris_org_structure_id = ht.hris_org_structure_id
                where ht.created_at::date != ht.updated_at::date

                union all

                --update relationships
                select
                    organization_id as organization_id,
                    updated_at::date as event_date,
                    hris_relationship_type_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_relationship_types') }}
                where created_at::date != updated_at::date

                union all
                -- assigned a position - usage of org structures
                select
                    hos.organization_id as organization_id,
                    hp.created_at::date as event_date,
                    hp.hris_position_id::varchar as event_id
                from {{ ref('stg_deel_public__hris_positions') }} as hp
                    inner join {{ ref('stg_deel_public__hris_teams') }} as ht
                        on hp.hris_team_id = ht.hris_team_id
                    inner join {{ ref('stg_deel_public__hris_org_structures') }} as hos
                        on ht.hris_org_structure_id = hos.hris_org_structure_id
                where not hp.is_supportive

                union all

                -- assign a worker relationships
                select
                    organization_id as organization_id,
                    created_at::date as event_date,
                    hris_relationship_id::varchar as event_id
                from {{ ref('int_deel_hr__hris_relationships') }}

            ) as events
            on
                org.organization_id = events.organization_id
                and date_trunc(day, events.event_date) between org.reporting_date::date - 30 and org.reporting_date::date
    group by all
),

hr__count_org_chart_usage_90d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_org_chart_usage' as feature_name,
        'count_org_chart_key_actions_90d' as metric_name,
        sum(events.count_key_actions_events) as metric_result
    from daily_organization_spine as org
        inner join {{ ref('int_deel_hr__profile_org_chart_events_daily') }} as events
            on
                org.organization_id = events.organization_id
                and events.event_date between org.reporting_date::date - 90 and org.reporting_date::date
    where events.count_key_actions_events > 0
    group by all
),

hr__count_activation_list_completed_steps as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_features_discovery' as feature_name,
        'count_discovery_steps_completed' as metric_name,
        count(case when steps.status = 'DONE' then steps.step_id end) as metric_result
    from {{ ref('stg_deel_onboarding__products') }} as products
        left join {{ ref('stg_deel_onboarding__active_products') }} as active_products
            on
                products.product_id = active_products.product_id
        inner join
            ( -- orgs start to see activation list from when they complete the deel hr onboarding
                select
                    c.entity_id,
                    c.completed_at::date as deel_hr_onboarding_completed_date
                from {{ ref('stg_deel_onboarding__products') }} as p
                    inner join {{ ref('stg_deel_onboarding__active_products') }} as ap
                        on
                            p.product_id = ap.product_id
                    inner join {{ ref('stg_deel_onboarding__checklists') }} as c
                        on
                            ap.active_product_id = c.active_product_id
                where
                    p.product_slug = 'hris'
                    and c.completed_at is not null
            ) as enabled_orgs
            on
                active_products.entity_id = enabled_orgs.entity_id
        left join {{ ref('stg_deel_onboarding__checklists') }} as checklists
            on
                active_products.active_product_id = checklists.active_product_id
        left join {{ ref('stg_deel_onboarding__entities') }} as entity
            on
                checklists.entity_id = entity.entity_id
        left join {{ ref('stg_deel_onboarding__steps') }} as steps
            on
                checklists.checklist_id = steps.checklist_id
        left join daily_organization_spine as org
            on
                entity.external_id = org.organization_id
                and coalesce(steps.completed_at, enabled_orgs.deel_hr_onboarding_completed_date) <= org.reporting_date::date
    where
        products.product_slug = 'hris_activation_list'
    group by all
),

hr__time_tracking_usage_30d as (
    select
        org.reporting_date::date as start_date,
        org.reporting_date::date as end_date,
        org.organization_id,
        'hr' as feature_category,
        'deel_hr_time_tracking' as feature_name,
        'count_time_tracking_shifts_submitted_30d' as metric_name,
        count(tt.shift_id) as metric_result
    from {{ ref('int_deel_time_tracking_new') }} as tt
        left join {{ ref('int_legal_entity') }} as le
            on
                tt.contract_legal_entity_id = le.legal_entity_id
        inner join daily_organization_spine as org
            on
                org.organization_id = le.organization_id
                and tt.shift_created_at::date between org.reporting_date::date - 30 and org.reporting_date::date
    where tt.shift_id is not null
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
    from eor_cost_calculator___is_org_an_eor_cost_calculator_user

    union all

    select *
    from eor_custom_employee_agreements___is_org_using_custom_ea

    union all

    select *
    from eor_onboarding_ai_passport_validation___count_eor_contracts_w_ai_passport_validation

    union all

    select *
    from eor_time_off_request___count_eor_contracts_with_time_off_requested

    union all

    select *
    from eor_own_entity_calculator___is_org_an_entity_calculator_user

    union all

    select *
    from eor_offboarding_cost_calculator___is_org_an_offboarding_cost_calculator_user

    union all

    select *
    from eor_bulk_cost_calculator___is_org_a_bulk_cost_calculator_user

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
    from fintech__count_orgs_w_lpf_fee

    union all

    select *
    from fintech__count_orgs_w_client_balances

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
    from hr__count_time_off_recipients_180d_no_syncs

    union all

    select *
    from hr__count_time_off_uses_30d

    union all

    select *
    from hr__count_mass_edits_30d

    union all

    select *
    from hr__count_workflows_30d

    union all

    select *
    from hr__count_active_workflows

    union all

    select *
    from hr__count_direct_employees_onboarded_30d

    union all

    select *
    from hr__count_direct_employees_offboarded_30d

    union all

    select *
    from hr__count_direct_employees_logins_30d

    union all

    select *
    from hr__count_dashboard_usage_30d

    union all

    select *
    from hr__count_custom_reports_30d

    union all

    select *
    from hr__count_org_chart_relationships_30d

    union all

    select *
    from api__count_active_orgs

    union all

    select *
    from engage___count_engage_organizations_enabled

    union all

    select *
    from engage___count_engage_assignments_created

    union all

    select *
    from fintech__count_orgs_w_push_payment_method

    union all

    select *
    from fintech__count_orgs_w_pull_payment_method

    union all

    select *
    from contractors__count_orgs_w_mass_line_item_uploads_30_d

    union all

    select *
    from on__background_checks_types_last_3_contracts

    union all

    select *
    from on__background_checks_last_3_contracts

    union all

    select *
    from hr__count_orgs_w_deel_hr_setup_date

    union all

    select *
    from peo__is_peo_autopayroll_activated

    union all

    select *
    from fintech__automated_payments

    union all

    select *
    from fintech__automated_billing

    union all

    select *
    from temp_hr__count_time_off_uses

    union all

    select *
    from temp_hr__count_mass_edits

    union all

    select *
    from temp_hr__count_workflows

    union all

    select *
    from temp_hr__count_direct_employees_onboarded

    union all

    select *
    from temp_hr__count_direct_employees_offboarded

    union all

    select *
    from temp_hr__count_direct_employees_logins

    union all

    select *
    from temp_hr__count_dashboard_usage

    union all

    select *
    from temp_hr__count_custom_reports

    union all

    select *
    from temp_hr__count_org_chart_relationships

    union all

    select *
    from temp_hr__count_custom_fields_usage

    union all

    select *
    from hr__count_org_structure_usage_30d

    union all

    select *
    from hr__count_org_chart_usage_90d

    union all
    select *
    from contracts__count_orgs_w_multiple_signatories_toggle

    union all
    select *
    from hr__count_activation_list_completed_steps

    union all
    select *
    from hr__time_tracking_usage_30d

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

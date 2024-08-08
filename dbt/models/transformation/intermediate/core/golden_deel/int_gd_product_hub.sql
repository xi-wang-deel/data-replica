--int_gd_product_hub.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    unique_key = 'organization_id',
    tags = ['hourly', 'product'],
) }}

with active_contracts as (
    select
        contract.contract_id,
        contract.contract_oid,
        contract.hris_profile_id,
        contract.contract_type_main,
        contract.contract_type_group,
        contract.team_id,
        contract.organization_id,
        contract.is_shielded,
        eor_contract.eor_contract_id
    from {{ ref('int_contracts') }} as contract
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor_contract
            on contract.contract_id = eor_contract.contract_id
    where contract.is_active_now = true
),

-----------------------------------------
-- PRODUCTS
-----------------------------------------

products_per_organization as (
    select
    -- MAIN ORGANIZATION DETAILS
        org.organization_id,
        org.legal_company_name_clean,
        org.organization_admin_emails,
        org.company_size_segment,
        org.company_segment,
        org.account_csm_segment,
        org.csm,
        org.csm_journey,
        org.industry,
        org.is_churn as is_organization_churned,

        -- PRODUCT ADOPTION
        org.count_total_contracts_active as total_active_contracts,

        --EOR
        org.count_eor_contracts_active as active_eor_contracts,
        active_eor_contracts > 0 as has_product_eor_adopted,
        -- Future: first adoption date
        -- Future: TTV - time to adopt (from onboarding_check_list_completed_at to first adoption date)


        --IC Milestone
        org.count_milestone_contracts_active as active_ic_milestone_contracts,
        active_ic_milestone_contracts > 0 as has_product_ic_milestone_adopted,
        -- Future: first adoption date
        -- Future: TTV - time to adopt (from onboarding_check_list_completed_at to first adoption date)

        --IC Fixed
        org.count_fixed_contracts_active as active_ic_fixed_contracts,
        active_ic_fixed_contracts > 0 as has_product_ic_fixed_adopted,
        -- Future: first adoption date
        -- Future: TTV - time to adopt (from onboarding_check_list_completed_at to first adoption date)

        --IC Pay as you go
        org.count_payg_contracts_active as active_ic_payg_contracts,
        active_ic_payg_contracts > 0 as has_product_ic_payg_adopted,
        -- Future: first adoption date
        -- Future: TTV - time to adopt (from onboarding_check_list_completed_at to first adoption date)

        --IC Shield
        org.count_shielded_contracts_active as active_ic_shielded_contracts,
        active_ic_shielded_contracts > 0 as has_product_ic_shielded_adopted,
        -- Future: first adoption date
        -- Future: TTV - time to adopt (from onboarding_check_list_completed_at to first adoption date)

        --GP
        org.count_gp_contracts_active as active_gp_contracts,
        active_gp_contracts > 0 as has_product_gp_adopted,
        -- Future: first adoption date
        -- Future: TTV - time to adopt (from onboarding_check_list_completed_at to first adoption date)

        --HRIS
        org.count_hris_contracts_active as active_hris_contracts,
        active_hris_contracts > 0 as has_product_hris_adopted,
        -- Future: first adoption date
        -- Future: TTV - time to adopt (from onboarding_check_list_completed_at to first adoption date)

        --PEO
        org.count_peo_contracts_active as active_peo_contracts,
        active_peo_contracts > 0 as has_product_peo_adopted,
        -- Future: first adoption date
        -- Future: TTV - time to adopt (from onboarding_check_list_completed_at to first adoption date)

        --EOR with mobility
        org.count_eor_contracts_active_with_mobility as active_eor_contracts_with_mobility,
        active_eor_contracts_with_mobility > 0 as has_product_eor_mobility_adopted,
        -- Future: first adoption date
        -- Future: TTV - time to adopt (from onboarding_check_list_completed_at to first adoption date)

        --IC Milestone / Payg / Fixed
        org.count_milestone_contracts_active + org.count_fixed_contracts_active + org.count_payg_contracts_active as active_ic_contracts,
        active_ic_contracts > 0 as has_product_ic_adopted,
        -- Future: first adoption date
        -- Future: TTV - time to adopt (from onboarding_check_list_completed_at to first adoption date)

        --Premium
        org.count_total_contracts_active_w_premium as active_contracts_with_premium,
        active_contracts_with_premium > 0 as has_product_contracts_with_premium_adopted,
        -- Future: first adoption date
        -- Future: TTV - time to adopt (from onboarding_check_list_completed_at to first adoption date)

        --EOR hourly
        org.count_hourly_eor_contracts_active as active_hourly_eor_contracts,
        active_hourly_eor_contracts > 0 as has_product_hourly_eor_adopted,
        -- Future: first adoption date
        -- Future: TTV - time to adopt (from onboarding_check_list_completed_at to first adoption date)

        --Deel Engage
        org.is_deel_engage_enabled,
        org.is_deel_engage_enabled = true as has_integration_deel_engage_adopted,
        -- Future: first adoption date
        -- Future: TTV - time to adopt (from onboarding_check_list_completed_at to first adoption date)

        --Deel Entities
        org.count_entities,
        org.count_entities >= 2 as has_product_multiple_entities_adopted
    -- Future: first adoption date
    -- Future: TTV - time to adopt (from onboarding_check_list_completed_at to first adoption date)


    from {{ ref('dim_organization') }} as org
),

-----------------------------------------
-- INTEGRATIONS
-----------------------------------------
integrations_per_org as (
    select
        organization_id::int as organization_id,
        count(distinct case when integration_category = 'ats' then integration_id end) as count_active_ats_integrations,
        count(distinct case when integration_category = 'accounting' then integration_id end) as count_active_bookkeeping_integrations,
        count(distinct case when integration_category = 'calendar' then integration_id end) as count_active_calendar_integrations,
        count(distinct case when integration_category = 'company communications' then integration_id end)
            as count_active_company_communications_integrations,
        count(distinct case when integration_category = 'expense management' then integration_id end) as count_active_expense_management_integrations,
        count(distinct case when integration_category = 'hris' then integration_id end) as count_active_hris_integrations,
        count(distinct case when integration_category = 'sso' then integration_id end) as count_active_sso_integrations,
        count(distinct case when integration_category = 'equity' then integration_id end) as count_active_equity_integrations,
        count(distinct case when integration_category = 'time tracking' then integration_id end) as count_active_time_tracking_integrations

    from {{ ref('int_integrations_base') }}
    where
        is_activated = true
    group by 1
),

api_per_org as (
    select organization_id
    from {{ ref('fact_api_org_monthly_activity') }}
    where
        activity_month = date_trunc('month', current_date() - interval '2 day') -- Applied 2 day lag due to issues with refreshing in the beginning of the month
        and (is_org_subscribed_to_webhook = true or is_org_actively_using_api = true)
    group by 1
),

-------------------------------------------
-- FEATURES TRACKED ON ORGANIZATION LEVEL
-------------------------------------------

---- WORKFLOWS
workflows_per_org as (
    select
        organization_id,
        count(distinct hris_workflow_id) as total_active_workflows
    from {{ ref('stg_deel_public__hris_workflows') }}
    where is_active = true
    group by 1
),


---- ORG_CHART
org_chart_and_deel_hr_per_org as (
    select
        organization_id,
        org_chart_threshold_reached_date is not null as is_org_chart_adopted,
        setup_date is not null as is_deel_hr_adopted
    from {{ ref('deel_hr_activation') }}
),

---- ROLES
roles_cte1 as (
    select
        profile_id,
        organization_id,
        'team_role' as role_type,
        role
    from {{ ref('dim_team_profiles') }}
    group by 1, 2, 3, 4

    union all

    select
        profile_id,
        organization_id,
        'org_role' as role_type,
        role
    from {{ ref('dim_organization_profiles') }}
    group by 1, 2, 3, 4
),

roles_cte2 as (
    select
        organization_id,
        profile_id,
        listagg(iff(role_type = 'org_role', role, null), ',') as org_roles,
        listagg(iff(role_type = 'team_role', role, null), ',') as team_roles,
        org_roles ilike '%ORGANIZATION_ADMIN%' as is_org_admin,
        team_roles ilike '%ADMIN%' and org_roles not ilike '%ORGANIZATION_ADMIN%' as is_team_admin,
        org_roles not ilike '%ORGANIZATION_ADMIN%' and team_roles not ilike '%ADMIN%' as is_other_non_admin_role
    from
        roles_cte1
    group by 1, 2
),

roles_per_org as (
    select
        organization_id,
        count(distinct case when is_org_admin = true then profile_id end) as profiles_with_org_admin_role,
        count(distinct case when is_team_admin = true then profile_id end) as profiles_with_team_admin_role,
        count(distinct case when is_other_non_admin_role = true then profile_id end) as profiles_with_non_admin_role
    from
        roles_cte2
    group by 1
),

-- CUSTOM FIELDS
custom_fields as (
    select
        org.organization_id,
        org.count_total_contracts_active,
        count(distinct c.contract_id) as active_workers_using_custom_fields_with_value,
        active_workers_using_custom_fields_with_value / org.count_total_contracts_active as percentage_active_workers_with_custom_field_value
    from
        {{ ref('deel_hr_custom_field_usage') }} as cf
        inner join {{ ref('int_contracts') }} as c
            on c.is_active_now = true and (cf.hris_profile_id = c.hris_profile_id or cf.contract_id = c.contract_id)
        inner join {{ ref('dim_organization') }} as org
            on c.organization_id = org.organization_id
    where
        cf.field_value is not null
    group by 1, 2
),

-- EQUITY
equity_per_org as (
    select distinct organization_id
    from {{ ref('stg_deel_public__equity_enabled_organizations') }}
    where is_enabled = true
),

--DEEL AI
deel_ai_per_org as (
    select
        organization_id,
        count(distinct case
            when current_date() < created_at + interval '30 days' then conversation_id
        end) as conversations_last_30_days,
        count(distinct case
            when current_date() < created_at + interval '90 days' then conversation_id
        end) as conversations_last_90_days
    from {{ ref('stg_deel_wiki__conversations') }}
    where user_type = 'DEEL_USER'
    group by 1
),

-- ENGAGEMENT: REFERRALS
referrals_per_org as (
    select
        p.last_organization_id as organization_id,
        count(r.referrals_id) as count_made_referrals,
        count(case when r.status = 'DONE' then r.referrals_id end) as count_closed_referrals
    from {{ ref('fact_referral_invitations') }} as r
        left join {{ ref('stg_deel_public__profile') }} as p on r.inviter_profile_id = p.profile_id
    where
        r.status != 'INVALID'
        and r.inviter_type = 'client'
        and r.demo_date >= current_timestamp() - interval '6 months'
    group by 1
),

-- ENGAGEMENT: VP + FINANCE & VP + HR
stakeholder_seniority_level_per_org as (
    select
        organization_id,
        max(stakeholder_seniority_level_finance) as stakeholder_seniority_level_finance,
        max(stakeholder_seniority_level_hr) as stakeholder_seniority_level_hr
    from {{ ref('stg_gainsight_deel__company') }}
    group by 1
),

-- PEO Auto-payroll
peo_auto_payroll_per_org as (
    select distinct organization.organization_id
    from {{ ref('deel_hr_workflows') }} as deel_hr_workflows
        inner join {{ ref('dim_organization') }} as organization
            on deel_hr_workflows.organization_id = organization.organization_id
        left join {{ ref('deel_hr_hris_workflow_actions') }} as deel_hr_hris_workflow_actions
            on deel_hr_workflows.hris_workflow_id = deel_hr_hris_workflow_actions.hris_workflow_id
    where
        deel_hr_workflows.is_active
        and organization.is_deel_peo_enabled
        and deel_hr_hris_workflow_actions.action_display_name = 'Automate payroll'
),

-----------------------------------------
-- FEATURES TRACKED ON CONTRACT LEVEL
-----------------------------------------

---- EQUIPMENT
equipments_per_contract as (
    select
        any_equipment_contract_id as contract_id,
        count(distinct any_equipment_id) as number_of_equipments

    from {{ ref('int_equipment_activity') }}
    where date = current_date() - interval '1 day'
    group by 1
),

---- AUTOPAY
autopay_per_team as (
    select
        team.team_id,
        team.is_auto_pay_enabled
    from
        {{ ref('base_team') }} as team
    where
        team.is_auto_pay_enabled = true
),

---- DOCUMENTS
documents_engagement as (
    -- submissions
    select
        profile_id,
        datediff(day, updated_at, current_date()) as days_since_last_engagement
    from {{ ref('stg_deel_public__worker_document_submissions') }}

    union all
    -- signatures
    select
        profile_id,
        datediff(day, sign_date_time, current_date()) as days_since_last_engagement
    from {{ ref('stg_deel_public__worker_document_signatures') }}

    union all
    -- acknowledgements
    select
        profile_id,
        datediff(day, acknowledgement_date_time, current_date()) as days_since_last_engagement
    from {{ ref('stg_deel_public__worker_document_acknowledgements') }}
),

documents_engagement_per_contract as (
    select
        coalesce(ec.contract_id, c.contract_id) as contract_id,
        count(distinct coalesce(ec.contract_id, c.contract_id)) as count_of_docs_engagements
    from {{ ref('stg_deel_public__profile') }} as p
        left join {{ ref('stg_deel_public__contract') }} as c
            on p.profile_id = c.contractor_profile_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec
            on c.contract_id = ec.employee_contract_id and c.contract_type = 'employee'
        inner join documents_engagement as de
            on p.profile_id = de.profile_id and de.days_since_last_engagement <= 180
    group by 1
),

-- TRAVEL INSURANCE
travel_insurance_per_profile as (
    select
        hris_profile_id,
        count(distinct travel_insurance_id) as count_travel_insurances
    from {{ ref('stg_deel_public__travel_insurances') }}
    where
        status in ('PENDING', 'ACTIVE')
        and pricing_plan != 'FREE' -- exclude all free plans that we offer with mobility
    group by 1
),

-- EXPENSES
expenses_per_contract as (
    select
        eor_contract_id,
        count(distinct adjustment_request_id) as count_expenses
    from {{ ref('int_eor_adjustment_requests') }}
    where
        payroll_report_column_system_name = 'EXPENSE'
        and created_at >= current_date() - interval '3 months'
    group by 1
),

-- EQUITY
equity_per_contract as (
    select
        contract_id,
        count(distinct equity_id) as count_equities
    from {{ ref('int_equities_with_contracts') }}
    where contract_type_main is not null
    group by 1
),

-- TIME OFF
time_off_per_contract as (
    select
        coalesce(ec.contract_id, fc.contract_id) as contract_id,
        count(distinct toff.time_off_id) as count_time_off_requests
    from {{ ref('time_off_requests') }} as toff
        inner join {{ ref('stg_deel_public__contract') }} as fc on toff.requestor_profile_id = fc.contractor_profile_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as ec on fc.contract_id = ec.employee_contract_id
    group by 1
),

-- BACKGROUND CHECK
background_checks_per_contract as (
    select contract_oid
    from {{ ref('stg_deel_verifications__background_checks') }}
    where created_at >= current_date() - interval '6 months'
    group by 1

),

-- BENEFITS
enrolled_benefits_per_contract as (
    select contract_id
    from {{ ref('int_ba_benefits') }}
    where
        status = 'ENROLLED'
        and deleted_at is null
    group by 1
),

-- MISCLASSIFICATION ASSESSMENTS
misclassification_assessments_per_profile as (
    select hris_profile_id
    from {{ ref('stg_deel_public__worker_misclassification_assessments') }}
    where created_at >= current_date() - interval '12 months'
    group by 1
),

-----------------------------------------
-- AGGREGATES
-----------------------------------------
aggregate_contract_features_to_organization_level as (
    select
    -- MAIN INFO
        ac.organization_id,

        -- equipment - all contract types
        count(case when epc.contract_id is not null then ac.contract_id end) as active_contracts_with_equipment,

        -- autopay - only IC contracts
        count(case when apt.is_auto_pay_enabled = true then ac.contract_id end) as active_contracts_with_autopay,

        -- documents - all contract types
        count(case when dpc.count_of_docs_engagements > 0 then ac.contract_id end) as active_contracts_with_documents,

        -- travel insurance - only EOR and IC Shield without mobility
        count(case when tipp.count_travel_insurances > 0 then ac.contract_id end) as active_contracts_with_travel_insurance,

        -- background checks - all contract types
        count(case when bcpc.contract_oid is not null then ac.contract_id end) as active_contracts_with_background_check,

        -- expenses - only EOR contracts
        count(case when expc.count_expenses > 0 then ac.contract_id end) as active_contracts_with_expenses,

        -- equity - all contract types
        count(case when eqpc.count_equities > 0 then ac.contract_id end) as active_contracts_with_equity,

        -- time off - all contract types
        count(case when topc.count_time_off_requests > 0 then ac.contract_id end) as active_contracts_with_time_off,

        -- benefits - only EOR contracts
        count(case when ebpc.contract_id is not null then ac.contract_id end) as active_contracts_with_benefits,

        -- misclassification assessment - only IC contracts
        count(case when mapp.hris_profile_id is not null then ac.contract_id end) as active_contracts_with_misclassification_assessment

    from active_contracts as ac
        left join equipments_per_contract as epc
            on ac.contract_id = epc.contract_id
        left join autopay_per_team as apt
            on ac.team_id = apt.team_id and ac.contract_type_main in ('ic', 'eor') -- Only IC and EOR
        left join documents_engagement_per_contract as dpc
            on ac.contract_id = dpc.contract_id
        left join travel_insurance_per_profile as tipp
            on
                ac.hris_profile_id = tipp.hris_profile_id
                and (ac.contract_type_main = 'eor' or (ac.contract_type_main = 'ic' and ac.is_shielded = true)) -- Only EOR or IC shielded contracts
        left join expenses_per_contract as expc
            on ac.eor_contract_id = expc.eor_contract_id
        left join equity_per_contract as eqpc
            on ac.contract_id = eqpc.contract_id
        left join time_off_per_contract as topc
            on ac.contract_id = topc.contract_id and ac.contract_type_main != 'ic' -- All except IC
        left join background_checks_per_contract as bcpc
            on ac.contract_oid = bcpc.contract_oid
        left join enrolled_benefits_per_contract as ebpc
            on ac.contract_id = ebpc.contract_id and ac.contract_type_main = 'eor' -- Only EOR
        left join misclassification_assessments_per_profile as mapp
            on ac.hris_profile_id = mapp.hris_profile_id and ac.contract_type_main = 'ic' -- Only IC
    group by 1
),

aggregates as (
    select
    -- MAIN INFO
        org.organization_id,
        org.legal_company_name_clean,
        org.organization_admin_emails,
        org.company_size_segment,
        org.company_segment,
        org.account_csm_segment,
        org.csm,
        org.csm_journey,
        org.industry,
        org.is_organization_churned,
        org.total_active_contracts,
        org.active_eor_contracts,
        org.active_ic_milestone_contracts,
        org.active_ic_fixed_contracts,
        org.active_ic_payg_contracts,
        org.active_ic_shielded_contracts,
        org.active_gp_contracts,
        org.active_hris_contracts,
        org.active_peo_contracts,
        org.active_eor_contracts_with_mobility,
        org.active_ic_contracts,
        org.active_contracts_with_premium,
        org.active_hourly_eor_contracts,
        org.is_deel_engage_enabled,
        org.count_entities,
        org.has_product_eor_adopted,
        org.has_product_ic_milestone_adopted,
        org.has_product_ic_fixed_adopted,
        org.has_product_ic_payg_adopted,
        org.has_product_ic_shielded_adopted,
        org.has_product_gp_adopted,
        org.has_product_hris_adopted,
        org.has_product_peo_adopted,
        org.has_product_eor_mobility_adopted,
        org.has_product_ic_adopted,
        org.has_product_contracts_with_premium_adopted,
        org.has_product_hourly_eor_adopted,
        org.has_product_multiple_entities_adopted,

        --INTEGRATIONS
        ipo.count_active_ats_integrations,
        ipo.count_active_bookkeeping_integrations,
        ipo.count_active_calendar_integrations,
        ipo.count_active_company_communications_integrations,
        ipo.count_active_expense_management_integrations,
        ipo.count_active_hris_integrations,
        ipo.count_active_sso_integrations,
        ipo.count_active_equity_integrations,
        ipo.count_active_time_tracking_integrations,
        ipo.count_active_ats_integrations > 0 as has_integration_ats_adopted,
        ipo.count_active_bookkeeping_integrations > 0 as has_integration_bookkeeping_adopted,
        ipo.count_active_calendar_integrations > 0 as has_integration_calendar_adopted,
        ipo.count_active_company_communications_integrations > 0 as has_integration_company_communications_adopted,
        ipo.count_active_expense_management_integrations > 0 as has_integration_expense_management_adopted,
        ipo.count_active_hris_integrations > 0 as has_integration_hris_adopted,
        ipo.count_active_sso_integrations > 0 as has_integration_sso_adopted,
        ipo.count_active_equity_integrations > 0 as has_integration_equity_adopted,
        ipo.count_active_time_tracking_integrations > 0 as has_integration_time_tracking_adopted,
        api.organization_id is not null as has_integration_api_adopted,
        iff(api.organization_id is not null, true, false) as is_api_integration_adopted,
        org.has_integration_deel_engage_adopted,

        -- ORG LEVEL FEATURES
        -- workflows
        coalesce(wpo.total_active_workflows, 0) as total_active_workflows_per_org,
        'active workflows per org; no_adoption =0; early_adoption <2; adopted  >=2' as workflows_threshold_definition,
        case
            when total_active_workflows_per_org = 0 then 'no_adoption'
            when total_active_workflows_per_org < 2 then 'early_adoption'
            when total_active_workflows_per_org >= 2 then 'adopted'
        end as workflows_usage_level,
        workflows_usage_level = 'adopted' as has_feature_workflows_adopted,

        -- org_chart
        ocdh.is_org_chart_adopted as is_org_chart_adopted,
        '% active workers with direct manager assigned; definition comes from deel_hr_activation; no_adoption <85%; adopted >=85%'
            as org_chart_threshold_definition,
        case
            when is_org_chart_adopted = true then 'adopted'
            else 'no_adoption'
        end as org_chart_usage_level,
        org_chart_usage_level = 'adopted' as has_feature_org_chart_adopted,

        -- deel_hr
        ocdh.is_deel_hr_adopted as is_deel_hr_adopted,
        '% active workers added to deel HR; definition comes from deel_hr_activation; no_adoption <100%; adopted =100%'
            as deel_hr_threshold_definition,
        case
            when is_deel_hr_adopted = true then 'adopted'
            else 'no_adoption'
        end as deel_hr_usage_level,
        deel_hr_usage_level = 'adopted' as has_feature_deel_hr_adopted,

        -- roles
        coalesce(rpo.profiles_with_org_admin_role, 0) as profiles_with_org_admin_role,
        coalesce(rpo.profiles_with_team_admin_role, 0) as profiles_with_team_admin_role,
        coalesce(rpo.profiles_with_non_admin_role, 0) as profiles_with_non_admin_role,
        'adopted: 2+ non_admin roles assigned' as roles_threshold_definition,
        case
            when profiles_with_non_admin_role >= 2 then 'adopted'
            else 'no_adoption'
        end as roles_usage_level,
        roles_usage_level = 'adopted' as has_feature_roles_adopted,

        -- custom field
        coalesce(cf.percentage_active_workers_with_custom_field_value, 0) as pct_active_workers_with_custom_field_value,
        coalesce(cf.active_workers_using_custom_fields_with_value, 0) as active_workers_using_custom_fields_with_value,
        '% of active workers with at least one custom field value applied; no_adoption =0%; early_adoption <10%; adopted >=10%'
            as custom_field_threshold_definition,
        case
            when pct_active_workers_with_custom_field_value = 0 then 'no_adoption'
            when pct_active_workers_with_custom_field_value < 0.1 then 'early_adoption'
            when pct_active_workers_with_custom_field_value >= 0.1 then 'adopted'
        end as custom_field_usage_level,
        custom_field_usage_level = 'adopted' as has_feature_custom_field_adopted,

        -- Deel AI
        coalesce(dapo.conversations_last_30_days, 0) as deel_ai_conversations_last_30_days,
        coalesce(dapo.conversations_last_90_days, 0) as deel_ai_conversations_last_90_days,
        'number of unique conversations with Deel AI; adopted = at least 5 conversations in the last 30 days or 15 conversations '
        || ' in the last 90 days; early_adoption = at least one conversation in the last 90 days; no_adoption = 0 conversations'
            as deel_ai_threshold_definition,
        case
            when deel_ai_conversations_last_30_days >= 5 or deel_ai_conversations_last_90_days >= 15 then 'adopted'
            when deel_ai_conversations_last_90_days >= 1 then 'early_adoption'
            when deel_ai_conversations_last_90_days = 0 then 'no_adoption'
        end as deel_ai_usage_level,
        deel_ai_usage_level = 'adopted' as has_feature_deel_ai_adopted,

        -- Referrals
        coalesce(refpo.count_made_referrals, 0) as count_made_referrals,
        coalesce(refpo.count_closed_referrals, 0) as count_closed_referrals,
        'number of valid referrals made by client profile; adopted = at least 1 referral made in the last 6 months'
        || '; no_adoption = 0 referrals made in the last 6 months'
            as referral_made_definition,
        'number of successfully closed referrals made by client profile; adopted = at least 1 successfully closed referral in the last 6 months'
        || '; no_adoption = 0 successfully closed referrals in the last 6 months'
            as referral_closed_definition,
        case
            when refpo.count_made_referrals >= 1 then 'adopted'
            else 'no_adoption'
        end as referral_made_usage_level,
        referral_made_usage_level = 'adopted' as has_engagement_referral_made_adopted,
        case
            when refpo.count_closed_referrals >= 1 then 'adopted'
            else 'no_adoption'
        end as referral_closed_usage_level,
        referral_closed_usage_level = 'adopted' as has_engagement_referral_closed_adopted,

        -- Client stakeholder seniority levels
        sslpo.stakeholder_seniority_level_finance,
        sslpo.stakeholder_seniority_level_hr,
        'Finance sponsor seniority level in Gainsights; adopted = score 4 or 5 (VP+); no_adoption = score below 4 or missing'
            as stakeholder_seniority_level_finance_definition,
        'HR sponsor seniority level in Gainsights; adopted = score 4 or 5 (VP+); no_adoption = score below 4 or missing'
            as stakeholder_seniority_level_hr_definition,
        case
            when sslpo.stakeholder_seniority_level_finance in (4, 5) then 'adopted'
            else 'no_adoption'
        end as stakeholder_seniority_level_finance_usage_level,
        stakeholder_seniority_level_finance_usage_level = 'adopted' as has_engagement_seniority_level_finance_adopted,
        case
            when sslpo.stakeholder_seniority_level_hr in (4, 5) then 'adopted'
            else 'no_adoption'
        end as stakeholder_seniority_level_hr_usage_level,
        stakeholder_seniority_level_hr_usage_level = 'adopted' as has_engagement_seniority_level_hr_adopted,

        -- peo_auto_poyroll
        peoap.organization_id is not null as is_peo_autopayroll_adopted,
        'feature enabled on organization level; no_adoption: not anabled; adopted: enabled'
            as peo_autopayroll_threshold_definition,
        case
            when is_peo_autopayroll_adopted = true then 'adopted'
            else 'no_adoption'
        end as peo_autopayroll_usage_level,
        peo_autopayroll_usage_level = 'adopted' as has_feature_peo_autopayroll_adopted,

        -- CONTRACT LEVEL FEATURES
        -- equipment - all contract types
        acl.active_contracts_with_equipment,
        coalesce(acl.active_contracts_with_equipment / nullif(org.total_active_contracts, 0), 0) as pct_active_contracts_with_equipment,
        '% of active contracts with at least one equipment; no_adoption = 0%; early_adoption <10%; adopted >=10%' as equipment_threshold_definition,
        case
            when pct_active_contracts_with_equipment = 0 then 'no_adoption'
            when pct_active_contracts_with_equipment < 0.1 then 'early_adoption'
            when pct_active_contracts_with_equipment >= 0.1 then 'adopted'
        end as equipment_usage_level,
        equipment_usage_level = 'adopted' as has_feature_equipment_adopted,

        -- autopay - only IC and EOR contracts
        acl.active_contracts_with_autopay,
        coalesce(acl.active_contracts_with_autopay / nullif(org.active_ic_contracts + org.active_eor_contracts, 0), 0)
            as pct_active_contracts_with_autopay,
        '% of active contracts (IC and EOR) with at least one invoice paid with automation; no_adoption = 0%; early_adoption <30%; adopted >=30%'
            as autopay_threshold_definition,
        case
            when pct_active_contracts_with_autopay = 0 then 'no_adoption'
            when pct_active_contracts_with_autopay < 0.3 then 'early_adoption'
            when pct_active_contracts_with_autopay >= 0.3 then 'adopted'
        end as autopay_usage_level,
        autopay_usage_level = 'adopted' as has_feature_autopay_adopted,

        -- documents - all contract types
        acl.active_contracts_with_documents,
        coalesce(acl.active_contracts_with_documents / nullif(org.total_active_contracts, 0), 0) as pct_active_contracts_with_documents,
        '% of active contracts with document engagement (submission, signature, acknowledgement) in last 180 days; '
        || '       no_adoption = 0%; early_adoption <2%; adopted >=2%'
            as documents_threshold_definition,
        case
            when pct_active_contracts_with_documents = 0 then 'no_adoption'
            when pct_active_contracts_with_documents < 0.02 then 'early_adoption'
            when pct_active_contracts_with_documents >= 0.02 then 'adopted'
        end as documents_usage_level,
        documents_usage_level = 'adopted' as has_feature_documents_adopted,

        -- travel insurance - only EOR and IC shielded contracts
        acl.active_contracts_with_travel_insurance,
        coalesce(acl.active_contracts_with_travel_insurance / nullif(org.active_eor_contracts + org.active_ic_shielded_contracts, 0), 0)
            as pct_active_contracts_with_travel_insurance,
        '% of active contracts with travel insurance; no_adoption = 0%; early_adoption <5%; adopted >=5%' as travel_insurance_threshold_definition,
        case
            when pct_active_contracts_with_travel_insurance = 0 then 'no_adoption'
            when pct_active_contracts_with_travel_insurance < 0.05 then 'early_adoption'
            when pct_active_contracts_with_travel_insurance >= 0.05 then 'adopted'
        end as travel_insurance_usage_level,
        travel_insurance_usage_level = 'adopted' as has_feature_travel_insurance_adopted,

        -- background checks - all contract types
        acl.active_contracts_with_background_check,
        'number of active contracts with performed background check in the last 6 months; no_adoption = 0; adopted >0'
            as background_check_threshold_definition,
        case
            when acl.active_contracts_with_background_check > 0 then 'adopted'
            else 'no_adoption'
        end as background_check_usage_level,
        background_check_usage_level = 'adopted' as has_feature_background_check_adopted,

        -- expenses - EOR
        acl.active_contracts_with_expenses,
        coalesce(acl.active_contracts_with_expenses / nullif(org.active_eor_contracts, 0), 0) as pct_active_contracts_with_expenses,
        '% of active contracts with expense in last 3 months; no_adoption 0%; early_adoption <30%; adopted >=30%' as expenses_threshold_definition,
        case
            when pct_active_contracts_with_expenses = 0 then 'no_adoption'
            when pct_active_contracts_with_expenses < 0.3 then 'early_adoption'
            when pct_active_contracts_with_expenses >= 0.3 then 'adopted'
        end as expenses_usage_level,
        expenses_usage_level = 'adopted' as has_feature_expenses_adopted,

        -- equity - all
        acl.active_contracts_with_equity,
        coalesce(acl.active_contracts_with_equity / nullif(org.total_active_contracts, 0), 0) as pct_active_contracts_with_equity,
        '% of active contracts with equity tracked (granted or offered); no_adoption 0%; early_adoption <5%; adopted >=5%'
            as equity_threshold_definition,
        case
            when epo.organization_id is not null then 'adopted'
            when pct_active_contracts_with_equity = 0 then 'no_adoption'
            when pct_active_contracts_with_equity < 0.05 then 'early_adoption'
            when pct_active_contracts_with_equity >= 0.05 then 'adopted'
        end as equity_usage_level,
        equity_usage_level = 'adopted' as has_feature_equity_adopted,

        -- time off - all
        acl.active_contracts_with_time_off,
        coalesce(acl.active_contracts_with_time_off / nullif(org.total_active_contracts - org.active_ic_contracts, 0), 0)
            as pct_active_contracts_with_time_off,
        '% of active contracts (all except IC) with time off requests submitted; no_adoption 0%; early_adoption <20%; adopted >=20%'
            as time_off_threshold_definition,
        case
            when pct_active_contracts_with_time_off = 0 then 'no_adoption'
            when pct_active_contracts_with_time_off < 0.2 then 'early_adoption'
            when pct_active_contracts_with_time_off >= 0.2 then 'adopted'
        end as time_off_usage_level,
        time_off_usage_level = 'adopted' as has_feature_time_off_adopted,

        -- benefits - EOR
        acl.active_contracts_with_benefits,
        coalesce(acl.active_contracts_with_benefits / nullif(org.active_eor_contracts, 0), 0) as pct_active_contracts_with_benefits,
        '% of active contracts (EOR) with active benefits enrollment; no_adoption 0 contracts; early_adoption less than 3 contracts '
        || 'enrolled when active EOR contracts >= 5; adopted (at least 1 or 3) contracts enrolled when active EOR contracts (< 5 or >=5)'
            as benefits_threshold_definition,
        case
            when acl.active_contracts_with_benefits = 0 then 'no_adoption'
            when org.active_eor_contracts >= 5 and acl.active_contracts_with_benefits < 3 then 'early_adoption'
            when org.active_eor_contracts >= 5 and acl.active_contracts_with_benefits >= 3 then 'adopted'
            when org.active_eor_contracts < 5 and acl.active_contracts_with_benefits >= 1 then 'adopted'
        end as benefits_usage_level,
        benefits_usage_level = 'adopted' as has_feature_benefits_adopted,

        -- misclassification assessment - IC
        acl.active_contracts_with_misclassification_assessment,
        coalesce(acl.active_contracts_with_misclassification_assessment / nullif(org.active_ic_contracts, 0), 0)
            as pct_active_contracts_with_misclassification_assessment,
        '% of active contracts (IC) with misclassification assessment in the last 12 months; no_adoption 0%; early_adoption <10%; adopted >=10%'
            as misclassification_assessment_threshold_definition,
        case
            when pct_active_contracts_with_misclassification_assessment = 0 then 'no_adoption'
            when pct_active_contracts_with_misclassification_assessment < 0.1 then 'early_adoption'
            when pct_active_contracts_with_misclassification_assessment >= 0.1 then 'adopted'
        end as misclassification_assessment_usage_level,
        misclassification_assessment_usage_level = 'adopted' as has_feature_misclassification_assessment_adopted

    from products_per_organization as org

        -- PER ORG CTEs
        left join integrations_per_org as ipo
            on org.organization_id = ipo.organization_id
        left join workflows_per_org as wpo
            on org.organization_id = wpo.organization_id
        left join org_chart_and_deel_hr_per_org as ocdh
            on org.organization_id = ocdh.organization_id
        left join roles_per_org as rpo
            on org.organization_id = rpo.organization_id
        left join custom_fields as cf
            on org.organization_id = cf.organization_id
        left join equity_per_org as epo
            on org.organization_id = epo.organization_id
        left join deel_ai_per_org as dapo
            on org.organization_id = dapo.organization_id
        left join referrals_per_org as refpo
            on org.organization_id = refpo.organization_id
        left join stakeholder_seniority_level_per_org as sslpo
            on org.organization_id = sslpo.organization_id
        left join api_per_org as api
            on org.organization_id = api.organization_id
        left join peo_auto_payroll_per_org as peoap
            on org.organization_id = peoap.organization_id

        -- PER CONTRACT CTEs
        left join aggregate_contract_features_to_organization_level as acl
            on org.organization_id = acl.organization_id
),

final as (

    select
    -- IDs
        organization_id,

        -- Strings
        legal_company_name_clean,
        organization_admin_emails,
        company_size_segment,
        company_segment,
        account_csm_segment,
        industry,
        csm,
        csm_journey,

        workflows_usage_level,
        org_chart_usage_level,
        deel_hr_usage_level,
        roles_usage_level,
        equipment_usage_level,
        autopay_usage_level,
        documents_usage_level,
        travel_insurance_usage_level,
        background_check_usage_level,
        expenses_usage_level,
        equity_usage_level,
        time_off_usage_level,
        custom_field_usage_level,
        benefits_usage_level,
        misclassification_assessment_usage_level,
        deel_ai_usage_level,
        referral_made_usage_level,
        referral_closed_usage_level,
        stakeholder_seniority_level_finance_usage_level,
        stakeholder_seniority_level_hr_usage_level,
        peo_autopayroll_usage_level,

        workflows_threshold_definition,
        org_chart_threshold_definition,
        deel_hr_threshold_definition,
        roles_threshold_definition,
        equipment_threshold_definition,
        autopay_threshold_definition,
        documents_threshold_definition,
        travel_insurance_threshold_definition,
        background_check_threshold_definition,
        expenses_threshold_definition,
        equity_threshold_definition,
        time_off_threshold_definition,
        custom_field_threshold_definition,
        benefits_threshold_definition,
        misclassification_assessment_threshold_definition,
        deel_ai_threshold_definition,
        referral_made_definition,
        referral_closed_definition,
        stakeholder_seniority_level_finance_definition,
        stakeholder_seniority_level_hr_definition,
        peo_autopayroll_threshold_definition,

        -- Numerics
        active_ic_contracts,
        active_gp_contracts,
        active_hris_contracts,
        active_eor_contracts,
        active_peo_contracts,
        active_ic_milestone_contracts,
        active_ic_fixed_contracts,
        active_ic_payg_contracts,
        active_ic_shielded_contracts,
        total_active_contracts,
        active_eor_contracts_with_mobility,
        active_contracts_with_premium,
        active_hourly_eor_contracts,
        count_entities,
        count_made_referrals,
        count_closed_referrals,

        count_active_ats_integrations,
        count_active_bookkeeping_integrations,
        count_active_calendar_integrations,
        count_active_company_communications_integrations,
        count_active_expense_management_integrations,
        count_active_hris_integrations,
        count_active_sso_integrations,
        count_active_equity_integrations,
        count_active_time_tracking_integrations,

        total_active_workflows_per_org,
        active_contracts_with_equipment,
        active_contracts_with_autopay,
        active_contracts_with_documents,
        active_contracts_with_travel_insurance,
        active_contracts_with_background_check,
        active_contracts_with_expenses,
        active_contracts_with_equity,
        active_contracts_with_time_off,
        profiles_with_org_admin_role,
        profiles_with_team_admin_role,
        profiles_with_non_admin_role,
        active_workers_using_custom_fields_with_value,
        active_contracts_with_benefits,
        active_contracts_with_misclassification_assessment,
        deel_ai_conversations_last_30_days,
        deel_ai_conversations_last_90_days,

        pct_active_contracts_with_equipment,
        pct_active_contracts_with_autopay,
        pct_active_contracts_with_documents,
        pct_active_contracts_with_travel_insurance,
        pct_active_contracts_with_expenses,
        pct_active_contracts_with_equity,
        pct_active_contracts_with_time_off,
        pct_active_workers_with_custom_field_value,
        pct_active_contracts_with_benefits,
        pct_active_contracts_with_misclassification_assessment,

        -- Booleans
        --         has_feature_workflows_adopted,
        --         has_feature_org_chart_adopted,
        --         has_feature_deel_hr_adopted,
        --         has_feature_roles_adopted,
        --         has_feature_custom_field_adopted,
        --         has_feature_deel_ai_adopted,
        --         has_engagement_referral_made_adopted,
        --         has_engagement_referral_closed_adopted,
        --         has_engagement_seniority_level_finance_adopted,
        --         has_engagement_seniority_level_hr_adopted,
        --         has_feature_equipment_adopted,
        --         has_feature_autopay_adopted,
        --         has_feature_documents_adopted,
        --         has_feature_travel_insurance_adopted,
        --         has_feature_background_check_adopted,
        --         has_feature_expenses_adopted,
        --         has_feature_equity_adopted,
        --         has_feature_time_off_adopted,
        --         has_feature_benefits_adopted,
        --         has_feature_misclassification_assessment_adopted,
        --         has_product_eor_adopted,
        --         has_product_ic_milestone_adopted,
        --         has_product_ic_fixed_adopted,
        --         has_product_ic_payg_adopted,
        --         has_product_ic_shielded_adopted,
        --         has_product_gp_adopted,
        --         has_product_hris_adopted,
        --         has_product_peo_adopted,
        --         has_product_eor_mobility_adopted,
        --         has_product_ic_adopted,
        --         has_product_contracts_with_premium_adopted,
        --         has_product_hourly_eor_adopted,
        --         has_product_multiple_entities_adopted,
        --         has_integration_ats_adopted,
        --         has_integration_bookkeeping_adopted,
        --         has_integration_calendar_adopted,
        --         has_integration_company_communications_adopted,
        --         has_integration_expense_management_adopted,
        --         has_integration_hris_adopted,
        --         has_integration_sso_adopted,
        --         has_integration_api_adopted,
        --         has_integration_deel_engage_adopted,
        --         has_feature_peo_autopayroll_adopted,

        is_organization_churned,
        is_org_chart_adopted,
        is_deel_hr_adopted,
        is_deel_engage_enabled,
        is_api_integration_adopted,
        is_peo_autopayroll_adopted

    from aggregates
)

select *
from final

include: "../base/fact_organization_product_features_usage_monthly.view.lkml"

view: +fact_organization_product_features_usage_monthly {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Maciej Szturo' ;;
## Created date:06/24/24;;
## Description: 'Refined model fact_organization_product_features_usage_monthly. Model is the SSOT for all product data on Organization level
##               and it aims to standardize reporting across all products and ensure unified naming conventions for metrics.';

#}


########################
#------PARAMETERS------#
########################

#{

  parameter: product_item_selector {
    label: "Parameter: Product Item to track"
    allowed_value: {label: "Product: EOR Contracts" value: "eor_contracts"}
    allowed_value: {label: "Product: EOR Hourly Contracts" value: "eor_hourly_contracts"}
    allowed_value: {label: "Product: EOR Contracts with mobility" value: "eor_mobility_contracts"}
    allowed_value: {label: "Product: GP Contracts" value: "gp_contracts"}
    allowed_value: {label: "Product: IC Contracts" value: "ic_contracts"}
    allowed_value: {label: "Product: IC Shielded Contracts" value: "ic_shielded_contracts"}
    allowed_value: {label: "Product: PEO Contracts" value: "peo_contracts"}
    allowed_value: {label: "Product: HRIS Contracts" value: "hris_contracts"}
    allowed_value: {label: "Product: CMOD Contracts" value: "cmod_contracts"}
    allowed_value: {label: "Feature: EOR Expenses" value: "eor_expenses"}
    allowed_value: {label: "Feature: EOR Benefits" value: "eor_benefits"}
    allowed_value: {label: "Feature: EOR Early Invoicing" value: "eor_early_invoicing"}
    allowed_value: {label: "Feature: EOR Onboarding Job Templates" value: "eor_onboarding_job_templates"}
    allowed_value: {label: "Feature: EOR Onboarding Quote Automation" value: "eor_onboarding_quote_automation"}
    allowed_value: {label: "Feature: EOR Termination Docs Signed in platform - client" value: "eor_termination_documents_signed_in_platform_client"}
    allowed_value: {label: "Feature: EOR Termination Docs Signed in platform - employee" value: "eor_termination_documents_signed_in_platform_employee"}
    allowed_value: {label: "Feature: Deel AI" value: "deel_ai"}
    allowed_value: {label: "Feature: Deel API" value: "api_requests"}
    allowed_value: {label: "Feature: Client payment automated payments" value: "client_payment_automated_payments"}
    allowed_value: {label: "Feature: Client payment automated billing" value: "client_payment_automated_billing"}
    allowed_value: {label: "Feature: Client payment billing credits" value: "client_payment_billing_credits"}
    allowed_value: {label: "Feature: Client payment prefunding" value: "client_payment_prefunding"}
    allowed_value: {label: "Feature: Client payment NetX fee" value: "client_payment_netx_fee"}
    allowed_value: {label: "Integrations: Accounting" value: "integrations_accounting"}
    allowed_value: {label: "Integrations: ATS" value: "integrations_ats"}
    allowed_value: {label: "Integrations: Calendar" value: "integrations_calendar"}
    allowed_value: {label: "Integrations: Company Comms" value: "integrations_company_communications"}
    allowed_value: {label: "Integrations: Equity" value: "integrations_equity"}
    allowed_value: {label: "Integrations: Expense Management" value: "integrations_expense_management"}
    allowed_value: {label: "Integrations: HRIS" value: "integrations_hris"}
    allowed_value: {label: "Integrations: Internal" value: "integrations_internal"}
    allowed_value: {label: "Integrations: SSO" value: "integrations_sso"}
    allowed_value: {label: "Feature: Provided Equipment" value: "contracts_provided_equipment"}
    allowed_value: {label: "Feature: Travel Insurance" value: "contracts_travel_insurance"}
    allowed_value: {label: "Feature: Hofy Equipment" value: "contracts_hofy_equipment"}
    allowed_value: {label: "Feature: Equity Grants" value: "equity_grants"}
    allowed_value: {label: "Feature: EOR Equity Service" value: "eor_equity_service"}
    allowed_value: {label: "Feature: WeWork" value: "contracts_wework"}
    allowed_value: {label: "Feature: Misclassification Assessment" value: "misclassification_assessment"}
    allowed_value: {label: "Feature: EOR Cost Calculator" value: "eor_cost_calculator"}
    allowed_value: {label: "Feature: Deel Advance" value: "deel_advance"}
    allowed_value: {label: "Feature: Background Checks" value: "background_checks"}
    allowed_value: {label: "Feature: Client Balances" value: "client_balances"}
    allowed_value: {label: "Feature: Client Late Payment Fee" value: "client_late_payment_fee"}
    allowed_value: {label: "Feature: GP Expenses" value: "gp_expenses"}
    allowed_value: {label: "Feature: Deel HR Custom Reports" value: "deel_hr_custom_reports"}
    allowed_value: {label: "Feature: Deel HR Dashboards" value: "deel_hr_dashboards"}
    allowed_value: {label: "Feature: Deel HR Direct Employee Onboarding" value: "deel_hr_direct_employee_onboarding"}
    allowed_value: {label: "Feature: Deel HR Direct Employee Offboarding" value: "deel_hr_direct_employee_offboarding"}
    allowed_value: {label: "Feature: Deel HR Direct Employee Logins" value: "deel_hr_direct_employee_logins"}
    allowed_value: {label: "Feature: Deel HR Mass Editing" value: "deel_hr_mass_editing"}
    allowed_value: {label: "Feature: Deel HR Org Chart Relationships" value: "deel_hr_org_chart_relationships"}
    allowed_value: {label: "Feature: Deel HR Org Chart Usage" value: "deel_hr_org_chart_usage"}
    allowed_value: {label: "Feature: Deel HR Org Chart Adoption" value: "deel_hr_org_chart_adoption"}
    allowed_value: {label: "Feature: Deel HR Org Structure and Worker Relationships Usage" value: "deel_hr_org_structure_usage"}
    allowed_value: {label: "Feature: Deel HR Org Structure and Worker Relationships Adoption" value: "deel_hr_org_structure_adoption"}
    allowed_value: {label: "Feature: Deel HR Time Off" value: "deel_hr_time_off"}
    allowed_value: {label: "Feature: Deel HR Time Off usage" value: "deel_hr_time_off_usage"}
    allowed_value: {label: "Feature: Deel HR Time Tracking usage" value: "deel_hr_time_tracking"}
    allowed_value: {label: "Feature: Deel HR Workflows Engagement" value: "deel_hr_workflows_engagement"}
    allowed_value: {label: "Feature: Deel HR Workflows Adoption" value: "deel_hr_workflows_adoption"}
    allowed_value: {label: "Feature: Deel HR Features Discovery" value: "deel_hr_features_discovery"}
    allowed_value: {label: "Feature: Mass Line Item Uploads" value: "mass_line_item_uploads"}
    allowed_value: {label: "Feature: Client with pull payment method" value: "client_w_pull_payment_method"}
    allowed_value: {label: "Feature: Client with push payment method" value: "client_w_push_payment_method"}
    allowed_value: {label: "Feature: Deel Card" value: "deel_card"}
    allowed_value: {label: "Feature: PEO Autopayroll" value: "peo_autopayroll"}
    allowed_value: {label: "BGC: Deel Basic" value: "bgc_deel_basic"}
    allowed_value: {label: "BGC: Deel Basic Plus" value: "bgc_deel_basic_plus"}
    allowed_value: {label: "BGC: Deel International" value: "bgc_deel_international"}
    allowed_value: {label: "BGC: Deel International Plus" value: "bgc_deel_international_plus"}
    allowed_value: {label: "BGC: Request Credential Verification" value: "bgc_request_credential_verification"}
    allowed_value: {label: "BGC: Request Criminal Record Check" value: "bgc_request_criminal_record_check"}
    allowed_value: {label: "BGC: Request Education Verification" value: "bgc_request_education_verification"}
    allowed_value: {label: "BGC: Request Employment Verification" value: "bgc_request_employment_verification"}
    allowed_value: {label: "BGC: Request International Criminal Record Check" value: "bgc_request_international_criminal_record_check"}
    allowed_value: {label: "BGC: Request Softcheck" value: "bgc_request_softcheck"}
    allowed_value: {label: "BGC: Request Us Criminal Record Check Tier 1" value: "bgc_request_us_criminal_record_check_tier_1"}
    allowed_value: {label: "BGC: Request Us Criminal Record Check Tier 3" value: "bgc_request_us_criminal_record_check_tier_3"}
    allowed_value: {label: "Feature: Custom Fields" value: "deel_hr_custom_fields"}
    allowed_value: {label: "Product: Deel HR setup" value: "deel_hr_setup"}
    allowed_value: {label: "Feature: Documents Engagement" value: "documents_engagement"}
    allowed_value: {label: "Feature: Early Withdrawals" value: "early_withdrawals"}
    allowed_value: {label: "Product: Total Contracts" value: "total_contracts"}
    allowed_value: {label: "Feature: EOR Time Off Request" value: "eor_time_off_request"}
    allowed_value: {label: "Feature: EOR Own Entity Calculator" value: "eor_own_entity_calculator"}
    allowed_value: {label: "Feature: EOR Onboarding AI Passport Validation" value: "eor_onboarding_ai_passport_validation"}
    allowed_value: {label: "Feature: EOR Offboarding Cost Calculator" value: "eor_offboarding_cost_calculator"}
    allowed_value: {label: "Feature: EOR Offboarding Tools" value: "eor_offboarding_tools_adoption"}
    allowed_value: {label: "Feature: EOR Custom Employee Agreements" value: "eor_custom_employee_agreements"}
    allowed_value: {label: "Feature: EOR Benefit - Pension" value: "eor_benefits_pension"}
    allowed_value: {label: "Feature: EOR Benefit - Mental Health" value: "eor_benefits_mental_health"}
    allowed_value: {label: "Feature: EOR Benefit - Meal Voucher" value: "eor_benefits_meal_voucher"}
    allowed_value: {label: "Feature: EOR Benefit - Life Insurance" value: "eor_benefits_life_insurance"}
    allowed_value: {label: "Feature: EOR Benefit - Healthcare" value: "eor_benefits_healthcare"}
    allowed_value: {label: "Feature: Roles" value: "roles"}
    allowed_value: {label: "Feature: EOR Bulk Cost Calculator" value: "eor_bulk_cost_calculator"}
    allowed_value: {label: "Feature: Deel ATS Enablement" value: "deel_ats_enablement"}
    allowed_value: {label: "Feature: Deel ATS Adoption" value: "deel_ats_adoption"}
    allowed_value: {label: "Feature: Deel Engage Enablement" value: "deel_engage_enabled"}
    allowed_value: {label: "Feature: Deel Engage Adoption" value: "deel_engage_adoption"}
    allowed_value: {label: "Feature: Deel Engage Activation" value: "deel_engage_activation"}
    allowed_value: {label: "Feature: Deel Engage Career Module Enablement" value: "deel_engage_career_enablement"}
    allowed_value: {label: "Feature: Deel Engage Learning Module Enablement" value: "deel_engage_learning_enablement"}
    allowed_value: {label: "Feature: Deel Engage Performance Module Enablement" value: "deel_engage_performance_enablement"}
    allowed_value: {label: "Feature: Deel Engage Survey Module Enablement" value: "deel_engage_survey_enablement"}
    allowed_value: {label: "Feature: IC Health Insurance" value: "contracts_ic_health_insurance"}
    allowed_value: {label: "Feature: Earned Wage Access" value: "earned_wage_access"}
    allowed_value: {label: "Feature: Compliance CDD" value: "compliance_cdd"}
    allowed_value: {label: "Feature: Documents - Custom Documents" value: "documents_custom_documents"}
    allowed_value: {label: "Feature: Documents - DPA" value: "documents_dpa"}
    allowed_value: {label: "Feature: Documents - Entity Documents" value: "documents_entity_documents"}
    allowed_value: {label: "Feature: Documents - NDA" value: "documents_nda"}
    allowed_value: {label: "Feature: Documents - Secure Vault" value: "documents_secure_vault"}
    allowed_value: {label: "Feature: Documents - Client Secure Vault" value: "documents_client_secure_vault"}
    allowed_value: {label: "Feature: Documents - Worker Secure Vault" value: "documents_worker_secure_vault"}
    allowed_value: {label: "Feature: Mobile App" value: "mobile_app"}
    allowed_value: {label: "Feature: Mobile App - Clients" value: "mobile_app_clients"}
    allowed_value: {label: "Feature: Mobile App - Workers" value: "mobile_app_workers"}
    allowed_value: {label: "Feature: Mobile App - MFA" value: "mobile_app_mfa"}
    allowed_value: {label: "Feature: Offboarding - Custom Terminations" value: "offboarding_custom_terminations"}
    allowed_value: {label: "Feature: Offboarding - Termination Letters" value: "offboarding_termination_letters"}
    allowed_value: {label: "Feature: Onboarding - Custom Onboarding" value: "onboarding_custom_onboarding"}
    allowed_value: {label: "Feature: Onboarding - Mass Onboarding" value: "onboarding_mass_onboarding"}
    allowed_value: {label: "Feature: Verifications Certn" value: "verification_certn"}
    allowed_value: {label: "Feature: Verifications i9" value: "verifications_i9"}
    allowed_value: {label: "All features" value: "all"}
    description: "Use this parameter to select a product item to track."
  }

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      reporting_month,
      organization_id,
      feature_name,
      feature_category,
      output_metric,
      output_metric_name_clean
    ]
  }

#}

###########################
#----CUSTOM DIMENSIONS----#
###########################

  dimension: feature_name_clean {
    type: string
    sql:
        case
          when ${feature_name} = 'eor_contracts' then 'Product: EOR Contracts'
          when ${feature_name} = 'eor_hourly_contracts' then 'Product: EOR Hourly Contracts'
          when ${feature_name} = 'eor_mobility_contracts' then 'Product: EOR Contracts with mobility'
          when ${feature_name} = 'gp_contracts' then 'Product: GP Contracts'
          when ${feature_name} = 'ic_contracts' then 'Product: IC Contracts'
          when ${feature_name} = 'ic_shielded_contracts' then 'Product: IC Shielded Contracts'
          when ${feature_name} = 'peo_contracts' then 'Product: PEO Contracts'
          when ${feature_name} = 'hris_contracts' then 'Product: HRIS Contracts'
          when ${feature_name} = 'cmod_contracts' then 'Product: CMOD Contracts'
          when ${feature_name} = 'eor_expenses' then 'Feature: EOR Expenses'
          when ${feature_name} = 'eor_benefits' then 'Feature: EOR Benefits'
          when ${feature_name} = 'eor_early_invoicing' then 'Feature: EOR Early Invoicing'
          when ${feature_name} = 'eor_onboarding_job_templates' then 'Feature: EOR Onboarding Job Templates'
          when ${feature_name} = 'eor_onboarding_quote_automation' then 'Feature: EOR Onboarding Quote Automation'
          when ${feature_name} = 'eor_termination_documents_signed_in_platform_client' then 'Feature: EOR Termination Docs Signed in platform - client'
          when ${feature_name} = 'eor_termination_documents_signed_in_platform_employee' then 'Feature: EOR Termination Docs Signed in platform - employee'
          when ${feature_name} = 'deel_ai' then 'Feature: Deel AI'
          when ${feature_name} = 'api_requests' then 'Feature: Deel API'
          when ${feature_name} = 'client_payment_automated_payments' then 'Feature: Client payment automated payments'
          when ${feature_name} = 'client_payment_automated_billing' then 'Feature: Client payment automated billing'
          when ${feature_name} = 'client_payment_billing_credits' then 'Feature: Client payment billing credits'
          when ${feature_name} = 'client_payment_prefunding' then 'Feature: Client payment prefunding'
          when ${feature_name} = 'client_payment_netx_fee' then 'Feature: Client payment NetX fee'
          when ${feature_name} = 'integrations_accounting' then 'Integrations: Accounting'
          when ${feature_name} = 'integrations_ats' then 'Integrations: ATS'
          when ${feature_name} = 'integrations_calendar' then 'Integrations: Calendar'
          when ${feature_name} = 'integrations_company_communications' then 'Integrations: Company Comms'
          when ${feature_name} = 'integrations_equity' then 'Integrations: Equity'
          when ${feature_name} = 'integrations_expense_management' then 'Integrations: Expense Management'
          when ${feature_name} = 'integrations_hris' then 'Integrations: HRIS'
          when ${feature_name} = 'integrations_internal' then 'Integrations: Internal'
          when ${feature_name} = 'integrations_sso' then 'Integrations: SSO'
          when ${feature_name} = 'contracts_provided_equipment' then 'Feature: Provided Equipment'
          when ${feature_name} = 'contracts_travel_insurance' then 'Feature: Travel Insurance'
          when ${feature_name} = 'contracts_hofy_equipment' then 'Feature: Hofy Equipment'
          when ${feature_name} = 'equity_grants' then 'Feature: Equity Grants'
          when ${feature_name} = 'eor_equity_service' then 'Feature: EOR Equity Service'
          when ${feature_name} = 'contracts_wework' then 'Feature: WeWork'
          when ${feature_name} = 'misclassification_assessment' then 'Feature: Misclassification Assessment'
          when ${feature_name} = 'eor_cost_calculator' then 'Feature: EOR Cost Calculator'
          when ${feature_name} = 'deel_advance' then 'Feature: Deel Advance'
          when ${feature_name} = 'background_checks' then 'Feature: Background Checks'
          when ${feature_name} = 'client_balances' then 'Feature: Client Balances'
          when ${feature_name} = 'client_late_payment_fee' then 'Feature: Client Late Payment Fee'
          when ${feature_name} = 'gp_expenses' then 'Feature: GP Expenses'
          when ${feature_name} = 'deel_hr_custom_reports' then 'Feature: Deel HR Custom Reports'
          when ${feature_name} = 'deel_hr_dashboards' then 'Feature: Deel HR Dashboards'
          when ${feature_name} = 'deel_hr_direct_employee_onboarding' then 'Feature: Deel HR Direct Employee Onboarding'
          when ${feature_name} = 'deel_hr_direct_employee_offboarding' then 'Feature: Deel HR Direct Employee Offboarding'
          when ${feature_name} = 'deel_hr_direct_employee_logins' then 'Feature: Deel HR Direct Employee Logins'
          when ${feature_name} = 'deel_hr_mass_editing' then 'Feature: Deel HR Mass Editing'
          when ${feature_name} = 'deel_hr_org_chart_relationships' then 'Feature: Deel HR Org Chart Relationships'
          when ${feature_name} = 'deel_hr_org_chart_usage' then 'Feature: Deel HR Org Chart Usage'
          when ${feature_name} = 'deel_hr_org_chart_adoption' then 'Feature: Deel HR Org Chart Adoption'
          when ${feature_name} = 'deel_hr_org_structure_usage' then 'Feature: Deel HR Org Structure and Worker Relationships Usage'
          when ${feature_name} = 'deel_hr_org_structure_adoption' then 'Feature: Deel HR Org Structure and Worker Relationships Adoption'
          when ${feature_name} = 'deel_hr_time_off' then 'Feature: Deel HR Time Off'
          when ${feature_name} = 'deel_hr_time_off_usage' then 'Feature: Deel HR Time Off usage'
          when ${feature_name} = 'deel_hr_time_tracking' then 'Feature: Deel HR Time Tracking usage'
          when ${feature_name} = 'deel_hr_workflows_engagement' then 'Feature: Deel HR Workflows Engagement'
          when ${feature_name} = 'deel_hr_workflows_adoption' then 'Feature: Deel HR Workflows Adoption'
          when ${feature_name} = 'deel_hr_features_discovery' then 'Feature: Deel HR Features Discovery'
          when ${feature_name} = 'mass_line_item_uploads' then 'Feature: Mass Line Item Uploads'
          when ${feature_name} = 'client_w_pull_payment_method' then 'Feature: Client with pull payment method'
          when ${feature_name} = 'client_w_push_payment_method' then 'Feature: Client with push payment method'
          when ${feature_name} = 'deel_card' then 'Feature: Deel Card'
          when ${feature_name} = 'peo_autopayroll' then 'Feature: PEO Autopayroll'
          when ${feature_name} = 'bgc_deel_basic' then 'BGC: Deel Basic'
          when ${feature_name} = 'bgc_deel_basic_plus' then 'BGC: Deel Basic Plus'
          when ${feature_name} = 'bgc_deel_international' then 'BGC: Deel International'
          when ${feature_name} = 'bgc_deel_international_plus' then 'BGC: Deel International Plus'
          when ${feature_name} = 'bgc_request_credential_verification' then 'BGC: Request Credential Verification'
          when ${feature_name} = 'bgc_request_criminal_record_check' then 'BGC: Request Criminal Record Check'
          when ${feature_name} = 'bgc_request_education_verification' then 'BGC: Request Education Verification'
          when ${feature_name} = 'bgc_request_employment_verification' then 'BGC: Request Employment Verification'
          when ${feature_name} = 'bgc_request_international_criminal_record_check' then 'BGC: Request International Criminal Record Check'
          when ${feature_name} = 'bgc_request_softcheck' then 'BGC: Request Softcheck'
          when ${feature_name} = 'bgc_request_us_criminal_record_check_tier_1' then 'BGC: Request Us Criminal Record Check Tier 1'
          when ${feature_name} = 'bgc_request_us_criminal_record_check_tier_3' then 'BGC: Request Us Criminal Record Check Tier 3'
          when ${feature_name} = 'deel_hr_custom_fields' then 'Feature: Deel HR Custom Fields'
          when ${feature_name} = 'deel_hr' and ${metric_category} = 'enablement' then 'Product: Deel HR Setup'
          when ${feature_name} = 'deel_hr' and ${metric_category} = 'adoption' then 'Product: Deel HR Aha'
          when ${feature_name} = 'deel_hr' and ${metric_category} = 'activation' then 'Product: Deel HR Habit'
          when ${feature_name} = 'documents_engagement' then 'Feature: Documents Engagement'
          when ${feature_name} = 'early_withdrawals' then 'Feature: Early Withdrawals'
          when ${feature_name} = 'total_contracts' then 'Product: Total Contracts'
          when ${feature_name} = 'eor_time_off_request' then 'Feature: EOR Time Off Request'
          when ${feature_name} = 'eor_own_entity_calculator' then 'Feature: EOR Own Entity Calculator'
          when ${feature_name} = 'eor_onboarding_ai_passport_validation' then 'Feature: EOR Onboarding AI Passport Validation'
          when ${feature_name} = 'eor_offboarding_cost_calculator' then 'Feature: EOR Offboarding Cost Calculator'
          when ${feature_name} = 'eor_offboarding_tools_adoption' then 'Feature: EOR Offboarding Tools'
          when ${feature_name} = 'eor_custom_employee_agreements' then 'Feature: EOR Custom Employee Agreements'
          when ${feature_name} = 'eor_benefits_pension' then 'Feature: EOR Benefit - Pension'
          when ${feature_name} = 'eor_benefits_mental_health' then 'Feature: EOR Benefit - Mental Health'
          when ${feature_name} = 'eor_benefits_meal_voucher' then 'Feature: EOR Benefit - Meal Voucher'
          when ${feature_name} = 'eor_benefits_life_insurance' then 'Feature: EOR Benefit - Life Insurance'
          when ${feature_name} = 'eor_benefits_healthcare' then 'Feature: EOR Benefit - Healthcare'
          when ${feature_name} = 'roles' then 'Feature: Roles'
          when ${feature_name} = 'eor_bulk_cost_calculator' then 'Feature: EOR Bulk Cost Calculator'
          when ${feature_name} = 'deel_ats_enablement' then 'Feature: Deel ATS Enablement'
          when ${feature_name} = 'deel_ats_adoption' then 'Feature: Deel ATS Adoption'
          when ${feature_name} = 'deel_engage_enabled' then 'Feature: Deel Engage Enablement'
          when ${feature_name} = 'deel_engage_adoption' then 'Feature: Deel Engage Adoption'
          when ${feature_name} = 'deel_engage_activation' then 'Feature: Deel Engage Activation'
          when ${feature_name} = 'deel_engage_career_enablement' then 'Feature: Deel Engage Career Module Enablement'
          when ${feature_name} = 'deel_engage_learning_enablement' then 'Feature: Deel Engage Learning Module Enablement'
          when ${feature_name} = 'deel_engage_performance_enablement' then 'Feature: Deel Engage Performance Module Enablement'
          when ${feature_name} = 'deel_engage_survey_enablement' then 'Feature: Deel Engage Survey Module Enablement'
          when ${feature_name} = 'contracts_ic_health_insurance' then 'Feature: IC Health Insurance'
          when ${feature_name} = 'earned_wage_access' then 'Feature: Earned Wage Access'
          when ${feature_name} = 'compliance_cdd' then 'Feature: Compliance CDD'
          when ${feature_name} = 'documents_custom_documents' then 'Feature: Documents - Custom Documents'
          when ${feature_name} = 'documents_dpa' then 'Feature: Documents - DPA'
          when ${feature_name} = 'documents_entity_documents' then 'Feature: Documents - Entity Documents'
          when ${feature_name} = 'documents_nda' then 'Feature: Documents - NDA'
          when ${feature_name} = 'documents_secure_vault' then 'Feature: Documents - Secure Vault'
          when ${feature_name} = 'documents_client_secure_vault' then 'Feature: Documents - Client Secure Vault'
          when ${feature_name} = 'documents_worker_secure_vault' then 'Feature: Documents - Worker Secure Vault'
          when ${feature_name} = 'mobile_app' then 'Feature: Mobile App'
          when ${feature_name} = 'mobile_app_clients' then 'Feature: Mobile App - Clients'
          when ${feature_name} = 'mobile_app_workers' then 'Feature: Mobile App - Workers'
          when ${feature_name} = 'mobile_app_mfa' then 'Feature: Mobile App - MFA'
          when ${feature_name} = 'offboarding_custom_terminations' then 'Feature: Offboarding - Custom Terminations'
          when ${feature_name} = 'offboarding_termination_letters' then 'Feature: Offboarding - Termination Letters'
          when ${feature_name} = 'onboarding_custom_onboarding' then 'Feature: Onboarding - Custom Onboarding'
          when ${feature_name} = 'onboarding_mass_onboarding' then 'Feature: Onboarding - Mass Onboarding'
          when ${feature_name} = 'verification_certn' then 'Feature: Verifications Certn'
          when ${feature_name} = 'verifications_i9' then 'Feature: Verifications i9'
          else ${feature_name}
        end ;;
    description: "Clean version of an feature name with indication whether it is feature, product or integration."
  }

  dimension: output_metric_name_clean {
    type: string
    group_label: "Output metric dimensions"
    sql:
        case
          when ${output_metric_name} = 'pct_active_eor_contracts' then '% active EOR contracts'
          when ${output_metric_name} = 'pct_active_eor_hourly_contracts' then '% active EOR hourly contracts'
          when ${output_metric_name} = 'pct_active_eor_mobility_contracts' then '% active EOR contracts with mobility'
          when ${output_metric_name} = 'pct_active_gp_contracts' then '% active GP contracts'
          when ${output_metric_name} = 'pct_active_ic_contracts' then '% active IC contracts'
          when ${output_metric_name} = 'pct_active_ic_shielded_contracts' then '% active IC shielded contracts'
          when ${output_metric_name} = 'pct_active_peo_contracts' then '% active PEO contracts'
          when ${output_metric_name} = 'pct_active_hris_contracts' then '% active HRIS contracts'
          when ${output_metric_name} = 'pct_active_cmod_contracts' then '% active CMOD contracts'
          when ${output_metric_name} = 'pct_active_eor_contracts_w_expenses' then '% active EOR contracts with expenses'
          when ${output_metric_name} = 'pct_active_eor_contracts_w_benefits' then '% active EOR contracts with benefits'
          when ${output_metric_name} = 'pct_quotes_w_early_invoice_enabled_90d' then '% EOR quotes with early invoice enabled - last 90 days'
          when ${output_metric_name} = 'pct_quotes_used_template_90d' then '% EOR quotes with template used - last 90 days'
          when ${output_metric_name} = 'pct_quotes_pass_automation_90d' then '% EOR quotes passed through automation - last 90 days'
          when ${output_metric_name} = 'pct_terminations_sign_off_in_platform_client_90d' then '% EOR terminations with client sign off in platform - last 90 days'
          when ${output_metric_name} = 'pct_terminations_sign_off_in_platform_employee_90d' then '% EOR terminations with employee sign off in platform - last 90 days'
          when ${output_metric_name} = 'pct_orgs_paid_via_billing_credits' then '% orgs paid via billing credits'
          when ${output_metric_name} = 'pct_orgs_w_prefunded_balance' then '% orgs with prefunded balance'
          when ${output_metric_name} = 'pct_orgs_w_paid_netx_fee' then '% orgs with paid NetX fee'
          when ${output_metric_name} = 'pct_orgs_w_automated_payments' then '% active orgs with autopay enabled'
          when ${output_metric_name} = 'pct_orgs_w_autobilling' then '% active orgs with autobilling enabled'
          when ${output_metric_name} = 'pct_orgs_has_deel_ai_conversation_last_30_days' then '% orgs has Deel AI conversation - last 30 days'
          when ${output_metric_name} = 'pct_orgs_adopted_api' then '% orgs using Deel API'
          when ${output_metric_name} = 'pct_orgs_using_integrations_accounting' then '% orgs using Accounting Integrations'
          when ${output_metric_name} = 'pct_orgs_using_integrations_ats' then '% orgs using ATS Integrations'
          when ${output_metric_name} = 'pct_orgs_using_integrations_calendar' then '% orgs using Calendar Integrations'
          when ${output_metric_name} = 'pct_orgs_using_integrations_company_communications' then '% orgs using Company Comms Integrations'
          when ${output_metric_name} = 'pct_orgs_using_integrations_equity' then '% orgs using Equity Integrations'
          when ${output_metric_name} = 'pct_orgs_using_integrations_expense_management' then '% orgs using Expense Management Integrations'
          when ${output_metric_name} = 'pct_orgs_using_integrations_hris' then '% orgs using HRIS Integrations'
          when ${output_metric_name} = 'pct_orgs_using_integrations_internal' then '% orgs using Internal (Deel-owned) Integrations'
          when ${output_metric_name} = 'pct_orgs_using_integrations_sso' then '% orgs using SSO Integrations'
          when ${output_metric_name} = 'pct_active_contracts_with_provided_equipment' then '% active contracts with provided equipment'
          when ${output_metric_name} = 'pct_active_contracts_with_hofy_equipment' then '% active contracts with hofy equipment'
          when ${output_metric_name} = 'pct_active_contracts_with_travel_insurance' then '% active contracts with travel insurance'
          when ${output_metric_name} = 'pct_active_contracts_with_wework' then '% active contracts with WeWork'
          when ${output_metric_name} = 'pct_active_hris_profiles_w_equity' then '% active HRIS profiles with equity grant'
          when ${output_metric_name} = 'pct_active_hris_profiles_eor_equity_enabled' then '% active HRIS profiles with EOR equity enabled'
          when ${output_metric_name} = 'pct_hris_profiles_w_misclassification_assessment_365d' then '% active HRIS profiles with misclassification assessment - last 365 days'
          when ${output_metric_name} = 'has_org_created_eor_contract_w_cost_calculator' then 'Has org created EOR contract with cost calculator'
          when ${output_metric_name} = 'pct_ic_profiles_w_ongoing_approved_advance' then '% active IC profiles with ongoing approved advance'
          when ${output_metric_name} = 'pct_contracts_w_background_check_365d' then '% contracts with background check in the last 365 days'
          when ${output_metric_name} = 'cnt_orgs_w_client_balance' then 'Count orgs with client balance'
          when ${output_metric_name} = 'cnt_orgs_w_paid_late_payment_fee' then 'Count orgs with paid late payment fee'
          when ${output_metric_name} = 'pct_active_gp_contracts_w_expenses' then '% active GP contracts with expenses'
          when ${output_metric_name} = 'count_custom_reports_30d' then 'Count custom reports - last 30 days'
          when ${output_metric_name} = 'count_dashboard_usage_30d' then 'Count dashboard usage - last 30 days'
          when ${output_metric_name} = 'count_direct_employees_onboarded_30d' then 'Count direct employees onboarded - last 30 days'
          when ${output_metric_name} = 'count_direct_employees_offboarded_30d' then 'Count direct employees offboarded - last 30 days'
          when ${output_metric_name} = 'count_direct_employee_logins_30d' then 'Count direct employees logins - last 30 days'
          when ${output_metric_name} = 'count_mass_edits_30d' then 'Count mass edits - last 30 days'
          when ${output_metric_name} = 'count_org_chart_uses_30d' then 'Count org chart and org structures uses - last 30 days'
          when ${output_metric_name} = 'count_org_chart_key_actions_90d' then 'Count of actions in the Org Chart - last 90 days'
          when ${output_metric_name} = 'pct_workers_w_org_chart_key_actions_30d' then '% Active workers with actions in the Org Chart - last 180 days'
          when ${output_metric_name} = 'count_org_structure_uses_30d' then 'Count of Org Structure uses (creation and assignments) - last 30 days'
          when ${output_metric_name} = 'pct_workers_w_org_structure_or_relation_assigned' then '% Active workers with a worker relationship or an org structure assigned'
          when ${output_metric_name} = 'pct_active_workers_requested_time_off_180d' then '% Active workers requested time off - last 180 days'
          when ${output_metric_name} = 'count_time_off_uses_30d' then 'Count time off uses - last 30 days'
          when ${output_metric_name} = 'count_workflows_30d' then 'Count workflows - last 30 days'
          when ${output_metric_name} = 'count_active_workflows' then 'Count active workflows'
          when ${output_metric_name} = 'count_discovery_steps_completed' then 'Count HRIS product discovery actions completed'
          when ${output_metric_name} = 'pct_ic_orgs_with_mass_line_item_uploads_30_days' then '% IC Orgs with mass line item uploads - last 30 days'
          when ${output_metric_name} = 'pct_orgs_w_pull_payment_method' then '% Orgs with pull payment method'
          when ${output_metric_name} = 'pct_orgs_w_push_payment_method' then '% Orgs with push payment method'
          when ${output_metric_name} = 'pct_ic_profiles_w_approved_pos_tx_transaction' then '% IC Profiles with approved pos TX transaction'
          when ${output_metric_name} = 'count_contracts_w_bgc_deel_basic_last_3_contracts' then 'Count contracts with BGC Deel Basic - out of last 3 contracts'
          when ${output_metric_name} = 'count_contracts_w_bgc_deel_basic_plus_last_3_contracts' then 'Count contracts with BGC Deel Basic Plus - out of last 3 contracts'
          when ${output_metric_name} = 'count_contracts_w_bgc_deel_international_last_3_contracts' then 'Count contracts with BGC Deel International - out of last 3 contracts'
          when ${output_metric_name} = 'count_contracts_w_bgc_deel_international_plus_last_3_contracts' then 'Count contracts with BGC Deel International Plus- out of last 3 contracts'
          when ${output_metric_name} = 'count_contracts_w_bgc_request_credential_verification_last_3_contracts' then 'Count contracts with BGC request for credential verification - out of last 3 contracts'
          when ${output_metric_name} = 'count_contracts_w_bgc_request_criminal_record_check_last_3_contracts' then 'Count contracts with BGC request for criminal record check - out of last 3 contracts'
          when ${output_metric_name} = 'count_contracts_w_bgc_request_education_verification_last_3_contracts' then 'Count contracts with BGC request for education verification - out of last 3 contracts'
          when ${output_metric_name} = 'count_contracts_w_bgc_request_employment_verification_last_3_contracts' then 'Count contracts with BGC request for employment verification - out of last 3 contracts'
          when ${output_metric_name} = 'count_contracts_w_bgc_request_international_criminal_record_check_last_3_contracts' then 'Count contracts with BGC request for international criminal record check - out of last 3 contracts'
          when ${output_metric_name} = 'count_contracts_w_bgc_request_softcheck_last_3_contracts' then 'Count contracts with BGC request for soft check - out of last 3 contracts'
          when ${output_metric_name} = 'count_contracts_w_bgc_request_us_criminal_record_check_tier_1_last_3_contracts' then 'Count contracts with BGC request for US criminal record check (Tier 1) - out of last 3 contracts'
          when ${output_metric_name} = 'count_contracts_w_bgc_request_us_criminal_record_check_tier_3_last_3_contracts' then 'Count contracts with BGC request for US criminal record check (Tier 3) - out of last 3 contracts'
          when ${output_metric_name} = 'pct_workers_using_custom_fields_w_value' then '% of workers using custom fields with a value'
          when ${output_metric_name} = 'pct_orgs_w_deel_hr_setup_date' then '% of organizations with Deel HR setup date'
          when ${output_metric_name} = 'pct_profiles_w_documents_engagements_last_180d' then '% of profiles with documents in engagements in the last 180 days'
          when ${output_metric_name} = 'pct_count_ic_profiles_used_early_withdrawal' then '% of IC profiles used for early withdrawal'
          when ${output_metric_name} = 'count_contracts_w_bgc_last_3_contracts' then 'Count contracts with BGC in the last 3 contracts'
          when ${output_metric_name} = 'is_peo_autopayroll_activated' then 'Is PEO autopayroll activated'
          when ${output_metric_name} = 'total_contracts_active' then 'Count total contracts active'
          when ${output_metric_name} = 'pct_eor_contracts_with_time_off_requested' then '% EOR contracts with time off requested'
          when ${output_metric_name} = 'is_org_using_entity_calculator' then 'Is Org using entity calculator?'
          when ${output_metric_name} = 'pct_eor_contracts_with_ai_validation_passport_90d' then '% EOR contracts with AI validation passport - last 90 days'
          when ${output_metric_name} = 'is_org_an_offboarding_cost_calculator_user' then 'Is Org an offboarding cost calculator user?'
          when ${output_metric_name} = 'is_org_using_custom_ea' then 'Is Org using custom EA?'
          when ${output_metric_name} = 'pct_active_eor_contracts_w_pension_benefit' then '% EOR contracts enrolled to pension benefit'
          when ${output_metric_name} = 'pct_active_eor_contracts_w_mental_health_benefit' then '% EOR contracts enrolled to mental health benefit'
          when ${output_metric_name} = 'pct_active_eor_contracts_w_meal_voucher_benefit' then '% EOR contracts enrolled to meal voucher benefit'
          when ${output_metric_name} = 'pct_active_eor_contracts_w_life_insurance_benefit' then '% EOR contracts enrolled to life insurance benefit'
          when ${output_metric_name} = 'pct_active_eor_contracts_w_healthcare_benefit' then '% EOR contracts enrolled to healthcare benefit'
          when ${output_metric_name} = 'pct_profiles_w_non_admin_roles_assigned' then '% Profiles with non admin roles assigned'
          when ${output_metric_name} = 'is_org_a_bulk_cost_calculator_user' then 'Is Org a bulk cost calculator user'
          when ${output_metric_name} = 'is_org_deel_engage_enabled' then 'Is Org deel engage enabled'
          when ${output_metric_name} = 'count_deel_engage_assignments_last_90_days' then 'Count deel engage assignments last 90 days'
          when ${output_metric_name} = 'pct_active_ic_contracts_with_health_insurance' then '% Active IC contracts with health insurance'
          when ${output_metric_name} = 'count_time_tracking_shifts_submitted_30d' then 'Count of time tracking shifts submitted last 30 days'
          when ${output_metric_name} = 'count_dates_offboarding_features_used_30d' then 'Count of organizations that used offboarding tools'
          when ${output_metric_name} = 'pct_count_employees_used_earned_wage_access' then '% employees that used Earned Wage Access'
          when ${output_metric_name} = 'cdd_processed_entities' then 'Count of entities with at least 1 completed CDD'
          when ${output_metric_name} = 'count_sv_files' then 'Count of files uploaded to the Secure Vault'
          when ${output_metric_name} = 'count_client_sv_files' then 'Count of files uploaded to the Client Secure Vault'
          when ${output_metric_name} = 'count_worker_sv_files' then 'Count of files uploaded to the Worker Secure Vault'
          when ${output_metric_name} = 'number_custom_documents' then 'Count of created custom documents'
          when ${output_metric_name} = 'number_dpas_created' then 'Count of created DPA custom documents'
          when ${output_metric_name} = 'number_ndas_created' then 'Count of created NDA custom documents'
          when ${output_metric_name} = 'number_documents_submitted' then 'Count of submitted documents using Registration (Entity Documents)'
          when ${output_metric_name} = 'count_client_mobile_app_users_last_30d' then 'Count of Client profiles logged into the Mobile App in the last month'
          when ${output_metric_name} = 'count_worker_mobile_app_users_last_30d' then 'Count of Worker profiles logged into the Mobile App in the last month'
          when ${output_metric_name} = 'count_mobile_app_users_last_30d' then 'Count of profiles logged into the Mobile App in the last month'
          when ${output_metric_name} = 'number_termination_reasons' then 'Count of termination reasons created'
          when ${output_metric_name} = 'number_termination_letters' then 'Count of termination letters created'
          when ${output_metric_name} = 'count_workers_custom_step' then 'Count of organizations with a custom onboarding step completed'
          when ${output_metric_name} = 'number_contracts_created_using_mass_onboarding' then 'Count of contracts created by Mass Onboarding'
          when ${output_metric_name} = 'has_certn_account' then 'Has the Org created a Certn account?'
          when ${output_metric_name} = 'active_i9_contracts' then 'Count of active US contracts with i9 completed'
          else ${output_metric_name}
        end ;;
    description: "Clean version of an output metric name."
  }

  dimension: is_feature_name_filter_applied {
    type: yesno
    hidden: yes
    sql: {% parameter product_item_selector %} = ${feature_name} or {% parameter product_item_selector %} = 'all' ;;
    description: "Flag that indicates whether product_item_selector is in use. This flag prevents from incorrect aggregations of the data as we cannot mix different product items."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_product_items_tracked {
    type: count_distinct
    sql: ${feature_name} ;;
    description: "Count product items tracked in the model"
  }

  measure: count_orgs_adopted {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    filters: [is_adopted: "yes", is_feature_name_filter_applied: "yes"]
    description: "Count organizations with a product item adopted. Works only with a product item selected."
  }

  measure: count_orgs_eligible {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    filters: [is_feature_name_filter_applied: "yes"]
    description: "Count organizations eligible to adopt a product item. Works only with a product item selected."
  }

  measure: percentage_orgs_adopted {
    type: number
    label: "% Orgs Adopted"
    sql: ${count_orgs_adopted} / nullif(${count_orgs_eligible}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percentage of organizations with selected product item adopted. Formula: count_orgs_adopted / count_orgs_eligible."
  }

  measure: avg_output_metric {
    type: average
    label: "AVG Output Metric"
    sql: ${output_metric} ;;
    drill_fields: [detail*]
    filters: [is_feature_name_filter_applied: "yes"]
    description: "AVG output metric. An output metric is a KPI that drives the adoption of a given product item. Use output_metric_name in order to find out what is the metric name."
    value_format: "[<1]0.0%;0.0"
  }

  measure: avg_time_to_adopt_days {
    type: string
    label: "AVG Time to adopt [days]"
    sql: 'WIP' ;;
    drill_fields: [detail*]
    description: "Measure work in progress - will be added in future."
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}

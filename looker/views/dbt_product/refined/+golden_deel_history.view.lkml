include: "/looker/views/dbt_product/base/golden_deel_history.view.lkml"
view: +golden_deel_history {

##################
#---VIEW ADMIN---#
##################

## Owner:'MACIEJ_SZTURO' ;;
## Created date:12/02/2024;;
## Updated date:15/02/2024;;
## Description: This refined view for model that aims to track historical changes in Golden Deel model.


##################
#---PARAMETERS---#
##################

#{

  parameter: day_number {
    label: "Parameter: Day Number"
    type: string
    default_value: "1"
    allowed_value: {value: "1"}
    allowed_value: {value: "2"}
    allowed_value: {value: "3"}
    allowed_value: {value: "4"}
    allowed_value: {value: "5"}
    allowed_value: {value: "6"}
    allowed_value: {value: "7"}
    allowed_value: {value: "8"}
    allowed_value: {value: "9"}
    allowed_value: {value: "10"}
    allowed_value: {value: "11"}
    allowed_value: {value: "12"}
    allowed_value: {value: "13"}
    allowed_value: {value: "14"}
    allowed_value: {value: "15"}
    allowed_value: {value: "16"}
    allowed_value: {value: "17"}
    allowed_value: {value: "18"}
    allowed_value: {value: "19"}
    allowed_value: {value: "20"}
    allowed_value: {value: "21"}
    allowed_value: {value: "22"}
    allowed_value: {value: "23"}
    allowed_value: {value: "24"}
    allowed_value: {value: "25"}
    allowed_value: {value: "26"}
    allowed_value: {value: "27"}
    allowed_value: {value: "28"}
    allowed_value: {value: "29"}
    allowed_value: {value: "30"}
    allowed_value: {value: "31"}
  }

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Day" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    default_value: "Week"
  }

  parameter: golden_deel_item_parameter {
    type: string
    label: "Parameter: Item to track"
    allowed_value: { value: "Feature: Autopay" }
    allowed_value: { value: "Feature: Workflows" }
    allowed_value: { value: "Feature: Org Chart" }
    allowed_value: { value: "Feature: Deel HR" }
    allowed_value: { value: "Feature: Roles" }
    allowed_value: { value: "Feature: Equipment" }
    allowed_value: { value: "Feature: Documents" }
    allowed_value: { value: "Feature: Travel Insurance" }
    allowed_value: { value: "Feature: Background Check" }
    allowed_value: { value: "Feature: Expenses" }
    allowed_value: { value: "Feature: Equity" }
    allowed_value: { value: "Feature: Time Off" }
    allowed_value: { value: "Feature: Custom Field" }
    allowed_value: { value: "Feature: Benefits" }
    allowed_value: { value: "Feature: Misclassification Assessment" }
    allowed_value: { value: "Feature: Deel AI" }

    allowed_value: { value: "Engagement: Referrals Made" }
    allowed_value: { value: "Engagement: Referrals Closed" }
    allowed_value: { value: "Engagement: VP+ HR" }
    allowed_value: { value: "Engagement: VP+ Finance" }

    allowed_value: { value: "Product: IC" }
    allowed_value: { value: "Product: IC Shield" }
    allowed_value: { value: "Product: EOR" }
    allowed_value: { value: "Product: PEO" }
    allowed_value: { value: "Product: GP" }
    allowed_value: { value: "Product: EOR hourly" }
    allowed_value: { value: "Product: EOR mobility" }
    allowed_value: { value: "Product: Multiple Entities" }

    allowed_value: { value: "Integration: SSO" }
    allowed_value: { value: "Integration: ATS" }
    allowed_value: { value: "Integration: Bookkeeping" }
    allowed_value: { value: "Integration: Calendar" }
    allowed_value: { value: "Integration: Company Comms" }
    allowed_value: { value: "Integration: Expense Management" }
    allowed_value: { value: "Integration: HRIS" }
    allowed_value: { value: "Integration: Deel Engage" }
    allowed_value: { value: "Integration: API" }
    allowed_value: { value: "Integration: Equity" }
    allowed_value: { value: "Integration: Time Tracking" }
  }

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      organization_id,
      legal_company_name_clean,
      csm,
      organizations.csm_email,
      is_golden_organization,
      total_points,
      product_points,
      integration_points,
      feature_points
    ]
  }

  set: org_feature_usage_level_details {
    fields: [
      organization_id,
      legal_company_name_clean,
      csm,
      is_golden_organization,
      autopay_usage_level,
      pct_active_contracts_with_autopay,
      workflows_usage_level,
      total_active_workflows_per_org,
      equipment_usage_level,
      pct_active_contracts_with_equipment,
      documents_usage_level,
      pct_active_contracts_with_documents,
      org_chart_usage_level,
      is_org_chart_adopted,
      background_check_usage_level,
      active_contracts_with_background_check,
      expenses_usage_level,
      pct_active_contracts_with_expenses,
      deel_hr_usage_level,
      is_deel_hr_adopted,
      roles_usage_level,
      profiles_with_org_admin_role,
      profiles_with_team_admin_role,
      profiles_with_non_admin_role,
      travel_insurance_usage_level,
      pct_active_contracts_with_travel_insurance,
      equity_usage_level,
      pct_active_contracts_with_equity,
      time_off_usage_level,
      pct_active_contracts_with_time_off,
      custom_field_usage_level,
      pct_active_workers_with_custom_field_value,
      benefits_usage_level,
      active_contracts_with_benefits,
      misclassification_assessment_usage_level,
      pct_active_contracts_with_misclassification_assessment,
      deel_ai_usage_level,
      count_made_referrals,
      referral_made_usage_level,
      count_closed_referrals,
      referral_closed_usage_level
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: dynamic_timeframe_observed {
    type: string
    sql:
        case
          when {% parameter timeframe_picker %} = 'Day' then ${observed_at_date}
          when {% parameter timeframe_picker %} = 'Week' then ${observed_at_week}
          when {% parameter timeframe_picker %} = 'Month' then ${observed_at_month}
        end ;;
  }

  dimension: golden_deel_item {
    type: number
    sql:
        case
          when {% parameter golden_deel_item_parameter %} = 'Feature: Autopay' then ${points_feature_autopay}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Workflows' then ${points_feature_workflows}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Org Chart' then ${points_feature_org_chart}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel HR' then ${points_feature_deel_hr}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Roles' then ${points_feature_roles}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equipment' then ${points_feature_equipment}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Documents' then ${points_feature_documents}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Travel Insurance' then ${points_feature_travel_insurance}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Background Check' then ${points_feature_background_check}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Expenses' then ${points_feature_expenses}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equity' then ${points_feature_equity}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Time Off' then ${points_feature_time_off}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Custom Field' then ${points_feature_custom_field}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Benefits' then ${points_feature_benefits}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Misclassification Assessment' then ${points_feature_misclassification_assessment}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel AI' then ${points_feature_deel_ai}

          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Made' then ${points_engagement_referral_made}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Closed' then ${points_engagement_referral_closed}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ HR' then ${points_engagement_stakeholder_seniority_hr}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ Finance' then ${points_engagement_stakeholder_seniority_finance}

          when {% parameter golden_deel_item_parameter %} = 'Product: IC' then ${points_product_ic}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC Shield' then ${points_product_ic_shielded}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR' then ${points_product_eor}
          when {% parameter golden_deel_item_parameter %} = 'Product: PEO' then ${points_product_peo}
          when {% parameter golden_deel_item_parameter %} = 'Product: GP' then ${points_product_gp}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR hourly' then ${points_product_hourly_eor}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR mobility' then ${points_product_eor_with_mobility}
          when {% parameter golden_deel_item_parameter %} = 'Product: Multiple Entities' then ${points_product_org_entities}

          when {% parameter golden_deel_item_parameter %} = 'Integration: SSO' then ${points_integration_sso}
          when {% parameter golden_deel_item_parameter %} = 'Integration: ATS' then ${points_integration_ats}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Bookkeeping' then ${points_integration_bookkeeping}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Calendar' then ${points_integration_calendar}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Company Comms' then ${points_integration_company_communications}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Expense Management' then ${points_integration_expense_management}
          when {% parameter golden_deel_item_parameter %} = 'Integration: HRIS' then ${points_integration_hris}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Deel Engage' then ${points_integration_deel_engage}
          when {% parameter golden_deel_item_parameter %} = 'Integration: API' then ${points_integration_api}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Equity' then ${points_integration_equity}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Time Tracking' then ${points_integration_time_tracking}
        end ;;
    description: "Dimension controlled by parameter golden_deel_item_parameter. After selecting Golden Deel item (product/feature/integration) this dimension will result with points grated for a given item over time."
  }


  dimension: is_org_churned_adopter {
    type: yesno
    sql:
        case
          when {% parameter golden_deel_item_parameter %} = 'Feature: Autopay' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_autopay_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Autopay' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_autopay_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Autopay' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_autopay_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Workflows' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_workflows_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Workflows' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_workflows_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Workflows' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_workflows_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Org Chart' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_org_chart_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Org Chart' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_org_chart_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Org Chart' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_org_chart_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel HR' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_deel_hr_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel HR' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_deel_hr_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel HR' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_deel_hr_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Roles' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_roles_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Roles' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_roles_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Roles' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_roles_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equipment' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_equipment_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equipment' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_equipment_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equipment' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_equipment_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Documents' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_documents_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Documents' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_documents_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Documents' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_documents_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Travel Insurance' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_travel_insurance_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Travel Insurance' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_travel_insurance_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Travel Insurance' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_travel_insurance_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Background Check' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_background_check_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Background Check' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_background_check_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Background Check' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_background_check_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Expenses' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_expenses_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Expenses' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_expenses_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Expenses' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_expenses_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equity' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_equity_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equity' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_equity_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equity' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_equity_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Time Off' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_time_off_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Time Off' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_time_off_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Time Off' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_time_off_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Custom Field' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_custom_field_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Custom Field' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_custom_field_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Custom Field' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_custom_field_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Benefits' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_benefits_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Benefits' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_benefits_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Benefits' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_benefits_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Misclassification Assessment' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_misclassification_assessment_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Misclassification Assessment' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_misclassification_assessment_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Misclassification Assessment' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_misclassification_assessment_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel AI' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_feature_deel_ai_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel AI' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_feature_deel_ai_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel AI' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_feature_deel_ai_month}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Made' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_engagement_referral_made_day}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Made' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_engagement_referral_made_week}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Made' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_engagement_referral_made_month}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Closed' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_engagement_referral_closed_day}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Closed' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_engagement_referral_closed_week}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Closed' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_engagement_referral_closed_month}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ HR' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_engagement_stakeholder_seniority_hr_day}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ HR' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_engagement_stakeholder_seniority_hr_week}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ HR' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_engagement_stakeholder_seniority_hr_month}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ Finance' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_engagement_stakeholder_seniority_finance_day}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ Finance' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_engagement_stakeholder_seniority_finance_week}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ Finance' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_engagement_stakeholder_seniority_finance_month}

          when {% parameter golden_deel_item_parameter %} = 'Product: IC' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_product_ic_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_product_ic_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_product_ic_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC Shield' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_product_ic_shielded_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC Shield' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_product_ic_shielded_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC Shield' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_product_ic_shielded_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_product_eor_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_product_eor_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_product_eor_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: PEO' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_product_peo_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: PEO' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_product_peo_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: PEO' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_product_peo_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: GP' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_product_gp_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: GP' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_product_gp_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: GP' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_product_gp_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR hourly' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_product_hourly_eor_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR hourly' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_product_hourly_eor_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR hourly' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_product_hourly_eor_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR mobility' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_product_eor_with_mobility_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR mobility' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_product_eor_with_mobility_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR mobility' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_product_eor_with_mobility_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: Multiple Entities' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_product_org_entities_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: Multiple Entities' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_product_org_entities_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: Multiple Entities' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_product_org_entities_month}

          when {% parameter golden_deel_item_parameter %} = 'Integration: SSO' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_integration_sso_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: SSO' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_integration_sso_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: SSO' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_integration_sso_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: ATS' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_integration_ats_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: ATS' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_integration_ats_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: ATS' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_integration_ats_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Bookkeeping' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_integration_bookkeeping_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Bookkeeping' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_integration_bookkeeping_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Bookkeeping' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_integration_bookkeeping_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Calendar' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_integration_calendar_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Calendar' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_integration_calendar_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Calendar' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_integration_calendar_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Company Comms' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_integration_company_communications_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Company Comms' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_integration_company_communications_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Company Comms' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_integration_company_communications_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Expense Management' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_integration_expense_management_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Expense Management' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_integration_expense_management_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Expense Management' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_integration_expense_management_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: HRIS' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_integration_hris_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: HRIS' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_integration_hris_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: HRIS' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_integration_hris_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Deel Engage' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_integration_deel_engage_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Deel Engage' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_integration_deel_engage_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Deel Engage' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_integration_deel_engage_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: API' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_integration_api_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: API' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_integration_api_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: API' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_integration_api_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Equity' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_integration_equity_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Equity' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_integration_equity_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Equity' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_integration_equity_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Time Tracking' and {% parameter timeframe_picker %} = 'Day' then ${is_org_churned_adopter_of_integration_time_tracking_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Time Tracking' and {% parameter timeframe_picker %} = 'Week' then ${is_org_churned_adopter_of_integration_time_tracking_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Time Tracking' and {% parameter timeframe_picker %} = 'Month' then ${is_org_churned_adopter_of_integration_time_tracking_month}
     end ;;
  }

  dimension: is_org_new_adopter {
    type: yesno
    sql:
        case
          when {% parameter golden_deel_item_parameter %} = 'Feature: Autopay' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_autopay_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Autopay' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_autopay_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Autopay' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_autopay_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Workflows' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_workflows_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Workflows' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_workflows_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Workflows' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_workflows_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Org Chart' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_org_chart_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Org Chart' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_org_chart_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Org Chart' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_org_chart_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel HR' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_deel_hr_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel HR' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_deel_hr_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel HR' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_deel_hr_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Roles' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_roles_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Roles' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_roles_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Roles' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_roles_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equipment' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_equipment_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equipment' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_equipment_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equipment' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_equipment_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Documents' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_documents_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Documents' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_documents_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Documents' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_documents_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Travel Insurance' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_travel_insurance_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Travel Insurance' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_travel_insurance_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Travel Insurance' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_travel_insurance_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Background Check' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_background_check_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Background Check' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_background_check_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Background Check' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_background_check_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Expenses' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_expenses_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Expenses' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_expenses_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Expenses' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_expenses_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equity' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_equity_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equity' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_equity_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equity' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_equity_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Time Off' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_time_off_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Time Off' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_time_off_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Time Off' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_time_off_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Custom Field' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_custom_field_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Custom Field' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_custom_field_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Custom Field' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_custom_field_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Benefits' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_benefits_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Benefits' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_benefits_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Benefits' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_benefits_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Misclassification Assessment' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_misclassification_assessment_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Misclassification Assessment' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_misclassification_assessment_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Misclassification Assessment' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_misclassification_assessment_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel AI' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_feature_deel_ai_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel AI' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_feature_deel_ai_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel AI' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_feature_deel_ai_month}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Made' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_engagement_referral_made_day}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Made' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_engagement_referral_made_week}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Made' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_engagement_referral_made_month}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Closed' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_engagement_referral_closed_day}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Closed' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_engagement_referral_closed_week}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Closed' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_engagement_referral_closed_month}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ HR' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_engagement_stakeholder_seniority_hr_day}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ HR' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_engagement_stakeholder_seniority_hr_week}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ HR' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_engagement_stakeholder_seniority_hr_month}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ Finance' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_engagement_stakeholder_seniority_finance_day}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ Finance' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_engagement_stakeholder_seniority_finance_week}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ Finance' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_engagement_stakeholder_seniority_finance_month}

          when {% parameter golden_deel_item_parameter %} = 'Product: IC' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_product_ic_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_product_ic_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_product_ic_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC Shield' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_product_ic_shielded_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC Shield' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_product_ic_shielded_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC Shield' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_product_ic_shielded_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_product_eor_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_product_eor_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_product_eor_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: PEO' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_product_peo_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: PEO' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_product_peo_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: PEO' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_product_peo_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: GP' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_product_gp_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: GP' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_product_gp_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: GP' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_product_gp_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR hourly' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_product_hourly_eor_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR hourly' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_product_hourly_eor_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR hourly' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_product_hourly_eor_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR mobility' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_product_eor_with_mobility_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR mobility' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_product_eor_with_mobility_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR mobility' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_product_eor_with_mobility_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: Multiple Entities' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_product_org_entities_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: Multiple Entities' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_product_org_entities_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: Multiple Entities' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_product_org_entities_month}

          when {% parameter golden_deel_item_parameter %} = 'Integration: SSO' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_integration_sso_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: SSO' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_integration_sso_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: SSO' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_integration_sso_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: ATS' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_integration_ats_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: ATS' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_integration_ats_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: ATS' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_integration_ats_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Bookkeeping' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_integration_bookkeeping_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Bookkeeping' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_integration_bookkeeping_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Bookkeeping' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_integration_bookkeeping_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Calendar' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_integration_calendar_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Calendar' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_integration_calendar_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Calendar' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_integration_calendar_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Company Comms' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_integration_company_communications_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Company Comms' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_integration_company_communications_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Company Comms' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_integration_company_communications_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Expense Management' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_integration_expense_management_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Expense Management' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_integration_expense_management_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Expense Management' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_integration_expense_management_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: HRIS' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_integration_hris_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: HRIS' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_integration_hris_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: HRIS' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_integration_hris_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Deel Engage' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_integration_deel_engage_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Deel Engage' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_integration_deel_engage_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Deel Engage' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_integration_deel_engage_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: API' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_integration_api_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: API' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_integration_api_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: API' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_integration_api_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Equity' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_integration_equity_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Equity' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_integration_equity_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Equity' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_integration_equity_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Time Tracking' and {% parameter timeframe_picker %} = 'Day' then ${is_org_new_adopter_of_integration_time_tracking_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Time Tracking' and {% parameter timeframe_picker %} = 'Week' then ${is_org_new_adopter_of_integration_time_tracking_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Time Tracking' and {% parameter timeframe_picker %} = 'Month' then ${is_org_new_adopter_of_integration_time_tracking_month}
      end ;;
  }

  dimension: is_org_ongoing_adopter {
    type: yesno
    sql:
        case
          when {% parameter golden_deel_item_parameter %} = 'Feature: Autopay' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_autopay_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Autopay' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_autopay_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Autopay' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_autopay_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Workflows' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_workflows_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Workflows' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_workflows_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Workflows' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_workflows_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Org Chart' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_org_chart_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Org Chart' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_org_chart_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Org Chart' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_org_chart_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel HR' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_deel_hr_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel HR' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_deel_hr_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel HR' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_deel_hr_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Roles' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_roles_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Roles' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_roles_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Roles' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_roles_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equipment' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_equipment_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equipment' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_equipment_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equipment' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_equipment_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Documents' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_documents_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Documents' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_documents_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Documents' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_documents_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Travel Insurance' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_travel_insurance_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Travel Insurance' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_travel_insurance_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Travel Insurance' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_travel_insurance_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Background Check' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_background_check_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Background Check' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_background_check_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Background Check' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_background_check_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Expenses' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_expenses_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Expenses' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_expenses_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Expenses' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_expenses_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equity' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_equity_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equity' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_equity_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Equity' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_equity_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Time Off' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_time_off_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Time Off' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_time_off_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Time Off' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_time_off_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Custom Field' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_custom_field_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Custom Field' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_custom_field_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Custom Field' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_custom_field_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Benefits' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_benefits_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Benefits' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_benefits_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Benefits' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_benefits_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Misclassification Assessment' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_misclassification_assessment_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Misclassification Assessment' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_misclassification_assessment_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Misclassification Assessment' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_misclassification_assessment_month}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel AI' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_feature_deel_ai_day}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel AI' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_feature_deel_ai_week}
          when {% parameter golden_deel_item_parameter %} = 'Feature: Deel AI' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_feature_deel_ai_month}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Made' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_engagement_referral_made_day}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Made' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_engagement_referral_made_week}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Made' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_engagement_referral_made_month}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Closed' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_engagement_referral_closed_day}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Closed' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_engagement_referral_closed_week}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: Referrals Closed' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_engagement_referral_closed_month}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ HR' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_engagement_stakeholder_seniority_hr_day}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ HR' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_engagement_stakeholder_seniority_hr_week}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ HR' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_engagement_stakeholder_seniority_hr_month}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ Finance' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_engagement_stakeholder_seniority_finance_day}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ Finance' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_engagement_stakeholder_seniority_finance_week}
          when {% parameter golden_deel_item_parameter %} = 'Engagement: VP+ Finance' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_engagement_stakeholder_seniority_finance_month}


          when {% parameter golden_deel_item_parameter %} = 'Product: IC' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_product_ic_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_product_ic_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_product_ic_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC Shield' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_product_ic_shielded_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC Shield' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_product_ic_shielded_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: IC Shield' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_product_ic_shielded_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_product_eor_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_product_eor_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_product_eor_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: PEO' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_product_peo_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: PEO' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_product_peo_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: PEO' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_product_peo_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: GP' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_product_gp_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: GP' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_product_gp_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: GP' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_product_gp_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR hourly' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_product_hourly_eor_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR hourly' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_product_hourly_eor_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR hourly' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_product_hourly_eor_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR mobility' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_product_eor_with_mobility_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR mobility' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_product_eor_with_mobility_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: EOR mobility' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_product_eor_with_mobility_month}
          when {% parameter golden_deel_item_parameter %} = 'Product: Multiple Entities' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_product_org_entities_day}
          when {% parameter golden_deel_item_parameter %} = 'Product: Multiple Entities' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_product_org_entities_week}
          when {% parameter golden_deel_item_parameter %} = 'Product: Multiple Entities' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_product_org_entities_month}

          when {% parameter golden_deel_item_parameter %} = 'Integration: SSO' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_integration_sso_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: SSO' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_integration_sso_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: SSO' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_integration_sso_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: ATS' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_integration_ats_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: ATS' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_integration_ats_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: ATS' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_integration_ats_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Bookkeeping' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_integration_bookkeeping_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Bookkeeping' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_integration_bookkeeping_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Bookkeeping' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_integration_bookkeeping_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Calendar' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_integration_calendar_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Calendar' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_integration_calendar_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Calendar' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_integration_calendar_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Company Comms' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_integration_company_communications_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Company Comms' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_integration_company_communications_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Company Comms' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_integration_company_communications_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Expense Management' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_integration_expense_management_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Expense Management' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_integration_expense_management_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Expense Management' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_integration_expense_management_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: HRIS' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_integration_hris_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: HRIS' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_integration_hris_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: HRIS' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_integration_hris_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Deel Engage' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_integration_deel_engage_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Deel Engage' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_integration_deel_engage_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Deel Engage' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_integration_deel_engage_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: API' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_integration_api_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: API' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_integration_api_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: API' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_integration_api_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Equity' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_integration_equity_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Equity' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_integration_equity_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Equity' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_integration_equity_month}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Time Tracking' and {% parameter timeframe_picker %} = 'Day' then ${is_org_ongoing_adopter_of_integration_time_tracking_day}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Time Tracking' and {% parameter timeframe_picker %} = 'Week' then ${is_org_ongoing_adopter_of_integration_time_tracking_week}
          when {% parameter golden_deel_item_parameter %} = 'Integration: Time Tracking' and {% parameter timeframe_picker %} = 'Month' then ${is_org_ongoing_adopter_of_integration_time_tracking_month}
      end ;;
  }

  dimension: is_timeframe_selected {
    type: yesno
    hidden: yes
    sql:
      case
          when {% parameter timeframe_picker %} = 'Day' then true
          when {% parameter timeframe_picker %} = 'Week' and {% parameter day_number %} = (${observed_at_day_of_week_index}+1)::text then true
          when {% parameter timeframe_picker %} = 'Month' and {% parameter day_number %} = ${observed_at_day_of_month}::text then true
      end ;;
  }

  dimension: is_timeframe_selected_new_adopter_orgs {
    type: yesno
    hidden: yes
    sql:
        case
            when {% parameter timeframe_picker %} = 'Day' and ${is_org_new_adopter} = 'Yes' then true
            when {% parameter timeframe_picker %} = 'Week' and {% parameter day_number %} = (${observed_at_day_of_week_index}+1)::text and ${is_org_new_adopter} = 'Yes' then true
            when {% parameter timeframe_picker %} = 'Month' and {% parameter day_number %} = ${observed_at_day_of_month}::text and ${is_org_new_adopter} = 'Yes' then true
        end ;;
  }

  dimension: is_timeframe_selected_churned_adopter_orgs {
    type: yesno
    hidden: yes
    sql:
        case
            when {% parameter timeframe_picker %} = 'Day' and ${is_org_churned_adopter} = 'Yes' then true
            when {% parameter timeframe_picker %} = 'Week' and {% parameter day_number %} = (${observed_at_day_of_week_index}+1)::text and ${is_org_churned_adopter} = 'Yes' then true
            when {% parameter timeframe_picker %} = 'Month' and {% parameter day_number %} = ${observed_at_day_of_month}::text and ${is_org_churned_adopter} = 'Yes' then true
        end ;;
  }

  dimension: is_timeframe_selected_ongoing_adopter_orgs {
    type: yesno
    hidden: yes
    sql:
        case
            when {% parameter timeframe_picker %} = 'Day' and ${is_org_ongoing_adopter} = 'Yes' then true
            when {% parameter timeframe_picker %} = 'Week' and {% parameter day_number %} = (${observed_at_day_of_week_index}+1)::text and ${is_org_ongoing_adopter} = 'Yes' then true
            when {% parameter timeframe_picker %} = 'Month' and {% parameter day_number %} = ${observed_at_day_of_month}::text and ${is_org_ongoing_adopter} = 'Yes' then true
        end ;;
  }

  dimension: is_timeframe_selected_new_golden_orgs {
    type: yesno
    hidden: yes
    sql:
        case
            when {% parameter timeframe_picker %} = 'Day' and ${is_org_new_adopter_of_golden_status_day} = 'Yes' then true
            when {% parameter timeframe_picker %} = 'Week' and {% parameter day_number %} = (${observed_at_day_of_week_index}+1)::text and ${is_org_new_adopter_of_golden_status_week} = 'Yes' then true
            when {% parameter timeframe_picker %} = 'Month' and {% parameter day_number %} = ${observed_at_day_of_month}::text and ${is_org_new_adopter_of_golden_status_month} = 'Yes' then true
        end ;;
  }

  dimension: is_timeframe_selected_churned_golden_orgs {
    type: yesno
    hidden: yes
    sql:
        case
            when {% parameter timeframe_picker %} = 'Day' and ${is_org_churned_adopter_of_golden_status_day} = 'Yes' then true
            when {% parameter timeframe_picker %} = 'Week' and {% parameter day_number %} = (${observed_at_day_of_week_index}+1)::text and ${is_org_churned_adopter_of_golden_status_week} = 'Yes' then true
            when {% parameter timeframe_picker %} = 'Month' and {% parameter day_number %} = ${observed_at_day_of_month}::text and ${is_org_churned_adopter_of_golden_status_month} = 'Yes' then true
        end ;;
  }

  dimension: is_timeframe_selected_ongoing_golden_orgs {
    type: yesno
    hidden: yes
    sql:
        case
            when {% parameter timeframe_picker %} = 'Day' and ${is_org_ongoing_adopter_of_golden_status_day} = 'Yes' then true
            when {% parameter timeframe_picker %} = 'Week' and {% parameter day_number %} = (${observed_at_day_of_week_index}+1)::text and ${is_org_ongoing_adopter_of_golden_status_week} = 'Yes' then true
            when {% parameter timeframe_picker %} = 'Month' and {% parameter day_number %} = ${observed_at_day_of_month}::text and ${is_org_ongoing_adopter_of_golden_status_month} = 'Yes' then true
        end ;;
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_timeframe_selected: "Yes"]
    drill_fields: [detail*]
    description: "Count organizations"
  }

  measure: count_organizations_active {
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [
      is_timeframe_selected: "Yes",
      total_active_contracts: ">0",
      is_organization_churned: "No"
    ]
    drill_fields: [detail*]
    description: "Count organizations having some active contracts and are not churned"
  }

  measure: count_golden_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    filters: [is_timeframe_selected: "Yes",
              is_golden_organization: "Yes"]
    description: "Count golden organizations."
  }

  measure: pct_golden_organizations {
    type: number
    label: "% Golden Organizations"
    sql: ${count_golden_organizations} / nullif(${count_organizations}, 0) ;;
    value_format_name: percent_1
    drill_fields: [detail*]
    description: "Percentage of organizations with golden badge."
    html: {% if value < 0.7 %}
          <p style="color: #a3a3a3; font-size:100%; text-align:center">{{ rendered_value }}</p>
          {% elsif value >= 0.7 %}
          <b><p style="color: #FFD700; font-size:100%; text-align:center">🟡 {{ rendered_value }}</p></b>
          {% endif %}
          ;;
  }

  measure: count_orgs_item_adopted {
    label: "Count Orgs - (item parameter) adopted"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_timeframe_selected: "Yes",
              golden_deel_item: ">0"]
    description: "Count organizations with item adopted"
    drill_fields: [detail*]
  }

  measure: count_new_adopter_orgs {
    label: "Count Orgs - new adopters of item"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_timeframe_selected_new_adopter_orgs: "Yes"]
    description: "Count organizations - new adopters of an item"
    drill_fields: [detail*]
  }

  measure: count_churned_adopter_orgs {
    label: "Count Orgs - churned adopter of item "
    type: sum
    sql: -1 ;;
    filters: [is_timeframe_selected_churned_adopter_orgs: "Yes"]
    description: "Count organizations - churned adopters of an item"
    drill_fields: [detail*]
  }

  measure: count_ongoing_adopter_orgs {
    label: "Count Orgs - ongoing adopter of item "
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_timeframe_selected_ongoing_adopter_orgs: "Yes"]
    description: "Count organizations - ongoing adopters of an item"
    drill_fields: [detail*]
  }

  measure: count_new_golden_deel_orgs {
    label: "Count new golden deel orgs"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_timeframe_selected_new_golden_orgs: "Yes"]
    description: "Count new golden deel orgs"
    drill_fields: [detail*]
  }

  measure: count_churned_golden_deel_orgs {
    label: "Count churned golden deel orgs"
    type: sum
    sql: -1 ;;
    filters: [is_timeframe_selected_churned_golden_orgs: "Yes"]
    description: "Count churned golden deel orgs"
    drill_fields: [detail*]
  }

  measure: count_ongoing_golden_deel_orgs {
    label: "Count ongoing golden deel orgs"
    type: count_distinct
    sql: ${organization_id} ;;
    filters: [is_timeframe_selected_ongoing_golden_orgs: "Yes"]
    description: "Count ongoing golden deel orgs"
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

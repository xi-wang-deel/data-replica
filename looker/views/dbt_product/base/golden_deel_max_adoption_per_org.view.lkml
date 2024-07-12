view: golden_deel_max_adoption_per_org {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.golden_deel_max_adoption_per_org
    -- if prod -- analytics.dbt_product.golden_deel_max_adoption_per_org
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:02/16/24;;
## Updated date:02/16/24;;
## Description:None;;

#}

########################
#------PARAMETERS------#
########################

#{
  dimension: max_points_per_item {
    type: number
    sql:
        case
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Autopay' then ${max_points_feature_autopay}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Workflows' then ${max_points_feature_workflows}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Org Chart' then ${max_points_feature_org_chart}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Deel HR' then ${max_points_feature_deel_hr}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Roles' then ${max_points_feature_roles}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Equipment' then ${max_points_feature_equipment}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Documents' then ${max_points_feature_documents}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Travel Insurance' then ${max_points_feature_travel_insurance}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Background Check' then ${max_points_feature_background_check}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Expenses' then ${max_points_feature_expenses}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Equity' then ${max_points_feature_equity}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Time Off' then ${max_points_feature_time_off}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Custom Field' then ${max_points_feature_custom_field}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Benefits' then ${max_points_feature_benefits}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Misclassification Assessment' then ${max_points_feature_misclassification_assessment}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: Deel AI' then ${max_points_feature_deel_ai}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Feature: PEO Autopayroll' then ${max_points_feature_peo_autopayroll}

          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Engagement: Referrals Made' then ${max_points_engagement_referral_made}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Engagement: Referrals Closed' then ${max_points_engagement_referral_closed}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Engagement: VP+ HR' then ${max_points_engagement_stakeholder_seniority_hr}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Engagement: VP+ Finance' then ${max_points_engagement_stakeholder_seniority_finance}

          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Product: IC' then ${max_points_product_ic}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Product: IC Shield' then ${max_points_product_ic_shielded}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Product: EOR' then ${max_points_product_eor}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Product: PEO' then ${max_points_product_peo}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Product: GP' then ${max_points_product_gp}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Product: EOR hourly' then ${max_points_product_hourly_eor}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Product: EOR mobility' then ${max_points_product_eor_with_mobility}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Product: Multiple Entities' then ${max_points_product_org_entities}

          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Integration: SSO' then ${max_points_integration_sso}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Integration: ATS' then ${max_points_integration_ats}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Integration: Bookkeeping' then ${max_points_integration_bookkeeping}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Integration: Calendar' then ${max_points_integration_calendar}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Integration: Company Comms' then ${max_points_integration_company_communications}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Integration: Expense Management' then ${max_points_integration_expense_management}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Integration: HRIS' then ${max_points_integration_hris}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Integration: Deel Engage' then ${max_points_integration_deel_engage}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Integration: API' then ${max_points_integration_api}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Integration: Equity' then ${max_points_integration_equity}
          when {% parameter golden_deel_history.golden_deel_item_parameter %} = 'Integration: Time Tracking' then ${max_points_integration_time_tracking}
        end ;;
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.organization_id ;;
    description: "ID indicating a record for a specific organization at a specific timestamp."
  }

  dimension: max_total_points {
    type: number
    sql: ${TABLE}.max_total_points ;;
    description: "Maximum number of total points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_workflows {
    type: number
    sql: ${TABLE}.max_points_feature_workflows ;;
    description: "Maximum number of workflows feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_org_chart {
    type: number
    sql: ${TABLE}.max_points_feature_org_chart ;;
    description: "Maximum number of org chart feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_deel_hr {
    type: number
    sql: ${TABLE}.max_points_feature_deel_hr ;;
    description: "Maximum number of deel HR feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_roles {
    type: number
    sql: ${TABLE}.max_points_feature_roles ;;
    description: "Maximum number of roles feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_equipment {
    type: number
    sql: ${TABLE}.max_points_feature_equipment ;;
    description: "Maximum number of equipment feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_autopay {
    type: number
    sql: ${TABLE}.max_points_feature_autopay ;;
    description: "Maximum number of autopay feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_documents {
    type: number
    sql: ${TABLE}.max_points_feature_documents ;;
    description: "Maximum number of documents feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_travel_insurance {
    type: number
    sql: ${TABLE}.max_points_feature_travel_insurance ;;
    description: "Maximum number of travel insurance feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_background_check {
    type: number
    sql: ${TABLE}.max_points_feature_background_check ;;
    description: "Maximum number of background check feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_expenses {
    type: number
    sql: ${TABLE}.max_points_feature_expenses ;;
    description: "Maximum number of expenses feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_equity {
    type: number
    sql: ${TABLE}.max_points_feature_equity ;;
    description: "Maximum number of equity feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_time_off {
    type: number
    sql: ${TABLE}.max_points_feature_time_off ;;
    description: "Maximum number of time off feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_custom_field {
    type: number
    sql: ${TABLE}.max_points_feature_custom_field ;;
    description: "Maximum number of custom fields feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_benefits {
    type: number
    sql: ${TABLE}.max_points_feature_benefits ;;
    description: "Maximum number of benefits feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_misclassification_assessment {
    type: number
    sql: ${TABLE}.max_points_feature_misclassification_assessment ;;
    description: "Maximum number of misclassification assessment feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_deel_ai {
    type: number
    sql: ${TABLE}.max_points_feature_deel_ai ;;
    description: "Maximum number of deel AI feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_feature_peo_autopayroll {
    type: number
    sql: ${TABLE}.max_points_feature_peo_autopayroll ;;
    description: "Maximum number of PEO Autopayroll feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_engagement_referral_made {
    type: number
    sql: ${TABLE}.max_points_engagement_referral_made ;;
    description: "Maximum number of referrals made points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_engagement_referral_closed {
    type: number
    sql: ${TABLE}.max_points_engagement_referral_closed ;;
    description: "Maximum number of referrals closed points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_engagement_stakeholder_seniority_finance {
    type: number
    sql: ${TABLE}.max_points_engagement_stakeholder_seniority_finance ;;
    description: "Maximum number of finance stakeholder seniority points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_engagement_stakeholder_seniority_hr {
    type: number
    sql: ${TABLE}.max_points_engagement_stakeholder_seniority_hr ;;
    description: "Maximum number of HR stakeholder seniority points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_product_gp {
    type: number
    sql: ${TABLE}.max_points_product_gp ;;
    description: "Maximum number of GP product points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_product_eor {
    type: number
    sql: ${TABLE}.max_points_product_eor ;;
    description: "Maximum number of EOR product points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_product_peo {
    type: number
    sql: ${TABLE}.max_points_product_peo ;;
    description: "Maximum number of PEO product points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_product_ic {
    type: number
    sql: ${TABLE}.max_points_product_ic ;;
    description: "Maximum number of IC product points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_product_ic_shielded {
    type: number
    sql: ${TABLE}.max_points_product_ic_shielded ;;
    description: "Maximum number of IC shielded product points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_product_eor_with_mobility {
    type: number
    sql: ${TABLE}.max_points_product_eor_with_mobility ;;
    description: "Maximum number of EOR mobility product points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_product_hourly_eor {
    type: number
    sql: ${TABLE}.max_points_product_hourly_eor ;;
    description: "Maximum number of EOR hourly product points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_product_org_entities {
    type: number
    sql: ${TABLE}.max_points_product_org_entities ;;
    description: "Maximum number of multiple entities product points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_integration_ats {
    type: number
    sql: ${TABLE}.max_points_integration_ats ;;
    description: "Maximum number of ATS integration points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_integration_bookkeeping {
    type: number
    sql: ${TABLE}.max_points_integration_bookkeeping ;;
    description: "Maximum number of bookkeeping integration points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_integration_calendar {
    type: number
    sql: ${TABLE}.max_points_integration_calendar ;;
    description: "Maximum number of calendar integration points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_integration_company_communications {
    type: number
    sql: ${TABLE}.max_points_integration_company_communications ;;
    description: "Maximum number of company comms integration points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_integration_expense_management {
    type: number
    sql: ${TABLE}.max_points_integration_expense_management ;;
    description: "Maximum number of expense management integration points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_integration_hris {
    type: number
    sql: ${TABLE}.max_points_integration_hris ;;
    description: "Maximum number of HRIS integration points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_integration_deel_engage {
    type: number
    sql: ${TABLE}.max_points_integration_deel_engage ;;
    description: "Maximum number of deel engage integration points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_integration_sso {
    type: number
    sql: ${TABLE}.max_points_integration_sso ;;
    description: "Maximum number of SSO integration points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_integration_equity {
    type: number
    sql: ${TABLE}.max_points_integration_equity ;;
    description: "Maximum number of equity integration points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_integration_time_tracking {
    type: number
    sql: ${TABLE}.max_points_integration_time_tracking ;;
    description: "Maximum number of time tracking integration points an organization collected throughout golden deel model existence."
  }

  dimension: max_points_integration_api {
    type: number
    sql: ${TABLE}.max_points_integration_api ;;
    description: "Maximum number of API integration points an organization collected throughout golden deel model existence."
  }

  dimension: max_feature_points {
    type: number
    sql: ${TABLE}.max_feature_points ;;
    description: "Maximum number of feature points an organization collected throughout golden deel model existence."
  }

  dimension: max_product_points {
    type: number
    sql: ${TABLE}.max_product_points ;;
    description: "Maximum number of product points an organization collected throughout golden deel model existence."
  }

  dimension: max_integration_points {
    type: number
    sql: ${TABLE}.max_integration_points ;;
    description: "Maximum number of integration points an organization collected throughout golden deel model existence."
  }

  dimension: max_engagement_points {
    type: number
    sql: ${TABLE}.max_engagement_points ;;
    description: "Maximum number of engagement points an organization collected throughout golden deel model existence."
  }

  dimension_group: deel_hr_first_adoption {
    group_label: "First adoption dates"
    type: time
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}.deel_hr_first_adoption_date ;;
    description: "Date when Deel HR was adopted for the first time, based on Golden Deel History. All dates 2023-11-20 means that Deel HR was adopted prior that date, but due to limited history we are not able to indicate when exactly."
  }


#}

##################
#----MEASURES----#
##################

#{

#}

}

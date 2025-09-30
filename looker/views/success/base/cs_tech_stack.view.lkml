view: cs_tech_stack {
  sql_table_name:
   -- if dev -- dev_analytics.customer_success.cs_tech_stack
   -- if prod -- analytics.customer_success.cs_tech_stack
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GONCALO_REBELO' ;;
## Created date:01/16/25;;
## Updated date:01/16/25;;
## Description:'The main goal behind this table is to shed light on our clients’ tech stack in order to assess churn risk (especially high when clients are using high risk competitors) and identify consolidation opportunities.';;

#}

##################
#------SETS------#
##################

#{

#}


##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key of the model, granular to reporting date & organization ID."
  }

  dimension: account_id {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.account_id ;;
    description: "Organization identifier in Salesforce."
  }

  dimension: organization_id {
    group_label: "Organization Dimensions"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization identifier (internal)."
  }

  dimension: csm_id_current {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.csm_id_current ;;
    description: "Identifier for the organization's current CSM."
  }

  dimension: csm_id {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.csm_id ;;
    description: "Identifier for the organization's CSM at the Reporting Date."
  }

  dimension_group: reporting {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "Date to which the information on the table refers."
  }

  dimension: last_csm_assignment_date {
    type: date
    sql: ${TABLE}.last_csm_assignment_date ;;
    description: "Last date when a new CSM was assigned to the organization."
  }

  dimension_group: last_hris_provider_update {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_hris_provider_update ;;
    description: "Date of the last change to the HRIS tech stack fields."
  }

  dimension_group: last_contractor_eor_provider_update {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_contractor_eor_provider_update ;;
    description: "Date of the last change to the Contractor / EOR tech stack field."
  }

  dimension_group: last_global_payroll_provider_update {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_global_payroll_provider_update ;;
    description: "Date of the last change to the GP tech stack fields."
  }

  dimension_group: last_domestic_payroll_provider_update {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_domestic_payroll_provider_update ;;
    description: "Date of the last change to the DP tech stack fields."
  }

  dimension_group: last_applicant_tracking_provider_update {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.last_applicant_tracking_provider_update ;;
    description: "Date of the last change to the Applicant Tracking tech stack field."
  }

  dimension: is_active_in_month {
    group_label: "Organization Flags"
    type: yesno
    sql: ${TABLE}.is_active_in_month ;;
    description: "Defines if organization is classified as Active by CS standpoint. Has already generated SaaS revenue and is not churned or churning in the month of the reporting date."
  }

  dimension: has_order_form {
    group_label: "Organization Flags"
    type: yesno
    sql: ${TABLE}.has_order_form ;;
    description: "Defines if organization had an active Order Form in admin on the Reporting Date."
  }

  dimension: is_escalations_only {
    type: yesno
    sql: ${TABLE}.is_escalations_only ;;
    description: "Defines if the organization's CSM journey is 'Escalations Only'."
  }

  dimension: is_included_in_portfolio {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_included_in_portfolio ;;
    description: "Boolean that flags whether or not the organization should be included in portfolio reports (organization must be active in the reporting month and not belong to the 'Pooled Scale' segment)."
  }

  dimension: is_month_last_day_or_yesterday {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_month_last_day_or_yesterday ;;
    description: "Boolean that flags whether or not the Reporting Date corresponds to the last day of the month or to the previous day (compared to the current date)."
  }

  dimension: is_hris_provider_known {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_hris_provider_known ;;
    description: "Flag stating whether or not the organization's HRIS provider is known."
  }

  dimension: is_hris_provider_high_risk_competitor {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_hris_provider_high_risk_competitor ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag to determine whether or not the organization's HRIS provider is one of our high risk competitors."
  }

  dimension: is_hris_provider_deel {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_hris_provider_deel ;;
    description: "Flag to determine whether or not the organization's HRIS provider is Deel."
  }

  dimension: is_contractor_eor_provider_known {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_contractor_eor_provider_known ;;
    description: "Flag stating whether or not the organization's Contractor / EOR provider is known."
  }

  dimension: is_contractor_eor_provider_high_risk_competitor {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_contractor_eor_provider_high_risk_competitor ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag to determine whether or not the organization's Contractor / EOR provider is one of our high risk competitors."
  }

  dimension: is_contractor_eor_provider_deel {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_contractor_eor_provider_deel ;;
    description: "Flag to determine whether or not the organization's Contractor / EOR provider is Deel."
  }

  dimension: is_global_payroll_provider_known {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_global_payroll_provider_known ;;
    description: "Flag stating whether or not the organization's GP provider is known."
  }

  dimension: is_global_payroll_provider_high_risk_competitor {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_global_payroll_provider_high_risk_competitor ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag to determine whether or not the organization's GP provider is one of our high risk competitors."
  }

  dimension: is_global_payroll_provider_deel {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_global_payroll_provider_deel ;;
    description: "Flag to determine whether or not the organization's GP provider is Deel."
  }

  dimension: is_domestic_payroll_provider_known {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_domestic_payroll_provider_known ;;
    description: "Flag stating whether or not the organization's DP provider is known."
  }

  dimension: is_domestic_payroll_provider_high_risk_competitor {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_domestic_payroll_provider_high_risk_competitor ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag to determine whether or not the organization's DP provider is one of our high risk competitors."
  }

  dimension: is_domestic_payroll_provider_deel {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_domestic_payroll_provider_deel ;;
    description: "Flag to determine whether or not the organization's DP provider is Deel."
  }

  dimension: is_applicant_tracking_provider_known {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_applicant_tracking_provider_known ;;
    description: "Flag stating whether or not the organization's Applicant Tracking provider is known."
  }

  dimension: is_applicant_tracking_provider_high_risk_competitor {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_applicant_tracking_provider_high_risk_competitor ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag to determine whether or not the organization's Applicant Tracking provider is one of our high risk competitors."
  }

  dimension: is_applicant_tracking_provider_deel {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_applicant_tracking_provider_deel ;;
    description: "Flag to determine whether or not the organization's Applicant Tracking provider is Deel."
  }

  dimension: has_high_risk_competitor {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.has_high_risk_competitor ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag to determine whether or not the organization uses any high risk competitor across their tech stack."
  }

  dimension: has_deel {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.has_deel ;;
    description: "Flag to determine whether or not the organization uses Deel across their tech stack."
  }

  dimension: is_last_hris_provider_update_more_than_6_months_old_or_missing {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_last_hris_provider_update_more_than_6_months_old_or_missing ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: black; background-color: #dfe83a;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag stating whether or not the date of the last change to the HRIS tech stack fields is more than 6 months in the past or whether the field is missing."
  }

  dimension: is_last_contractor_eor_provider_update_more_than_6_months_old_or_missing {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_last_contractor_eor_provider_update_more_than_6_months_old_or_missing ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: black; background-color: #dfe83a;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag stating whether or not the date of the last change to the Contractor / EOR tech stack fields is more than 6 months in the past or whether the field is missing."
  }

  dimension: is_last_global_payroll_provider_update_more_than_6_months_old_or_missing {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_last_global_payroll_provider_update_more_than_6_months_old_or_missing ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: black; background-color: #dfe83a;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag stating whether or not the date of the last change to the GP tech stack fields is more than 6 months in the past or whether the field is missing."
  }

  dimension: is_last_domestic_payroll_provider_update_more_than_6_months_old_or_missing {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_last_domestic_payroll_provider_update_more_than_6_months_old_or_missing ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: black; background-color: #dfe83a;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag stating whether or not the date of the last change to the DP tech stack fields is more than 6 months in the past or whether the field is missing."
  }

  dimension: is_last_applicant_tracking_provider_update_more_than_6_months_old_or_missing {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_last_applicant_tracking_provider_update_more_than_6_months_old_or_missing ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: black; background-color: #dfe83a;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag stating whether or not the date of the last change to the Applicant Tracking tech stack field is more than 6 months in the past or whether the field is missing."
  }

  dimension: has_any_field_more_than_6_months_old_or_missing {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.has_any_field_more_than_6_months_old_or_missing ;;
    description: "Flag to determine whether or not the organization has any tech stack field whose last update was more than 6 months before the reporting date or is missing."
  }

  dimension: has_all_fields_less_than_6_months_old {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.has_all_fields_less_than_6_months_old ;;
    description: "Flag to determine whether or not the organization has had all tech stack fields updated within the 6 months prior to the reporting date."
  }

  dimension: is_protected_client {
    group_label: "Organization Flags"
    type: yesno
    sql: ${TABLE}.is_protected_client ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #168719">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag to determine whether or not the organization is protected (no / low risk of churning), based on the Risk score (existence of high / medium risk competitors in the tech stack) and Engagement score."
  }

  dimension: has_rippling {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.has_rippling ;;
    description: "Flag determining whether or not the client has Rippling among their tech stack."
  }

  dimension: is_last_available_reporting_date {
    group_label: "Report Flags"
    type: yesno
    sql: ${TABLE}.is_last_available_reporting_date ;;
    description: "Defines if the Reporting Date corresponds to the last available (to be used as a filter in Looker in order to see the latest data)."
  }

  dimension: organization_name {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization."
  }

  dimension: organization_region {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.organization_region ;;
    description: "Region attributed to the organization's account owner."
  }

  dimension: organization_sub_region {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.organization_sub_region ;;
    description: "Sub-region attributed to the organization's account owner."
  }

  dimension: csm_name_current {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.csm_name_current ;;
    description: "Name of the organization's current CSM."
  }

  dimension: csm_manager_name_current {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.csm_manager_name_current ;;
    description: "Name of the manager of the organization's current CSM."
  }

  dimension: csm_segment_current {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.csm_segment_current ;;
    description: "Organization's current segment."
  }

  dimension: csm_name {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.csm_name ;;
    description: "Name of the organization's CSM at the reporting date."
  }

  dimension: csm_manager_name {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.csm_manager_name ;;
    description: "Name of the manager of the organization's CSM at the reporting date."
  }

  dimension: csm_segment {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.csm_segment ;;
    description: "Organization's segment at the reporting date."
  }

  dimension: csm_journey {
    type: string
    sql: ${TABLE}.csm_journey ;;
    description: "CSM Journey for the organization at the reporting date."
  }

  dimension: engagement_framework_status {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.engagement_framework_status ;;
    description: "Classifies the organization's engagement level into the CSM Engagement Framework categories to be used as an evaluation of CSM's portfolio concentration."
  }

  dimension: hris_provider_main {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.hris_provider_main ;;
    description: "Main CSM input for HRIS provider."
  }

  dimension: hris_provider_other {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.hris_provider_other ;;
    description: "Secondary CSM input for HRIS provider (used to provide more detail when the provider is not deel / one of our main competitors)."
  }

  dimension: hris_provider_final {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.hris_provider_final ;;
    description: "Concatenation of hris_provider_main and hris_provider_other, defaulting either of them to null if there is no information."
  }

  dimension: hris_provider_final_clean {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.hris_provider_final_clean ;;
    html:
    {% if hris_provider_risk_level._value == 'high risk' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif hris_provider_risk_level._value == 'medium risk' %}
    <p style="color: white; background-color: #e87a2b;">{{ value }}</p>
    {% elsif hris_provider_risk_level._value == 'low risk' %}
    <p style="color: black; background-color: #f9ff94;">{{ value }}</p>
    {% elsif hris_provider_risk_level._value == 'no risk' %}
    <p style="color: black; background-color: #ebfff2;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Normalisation of HRIS provider input."
  }

  dimension: hris_provider_final_clean_simplified {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.hris_provider_final_clean_simplified ;;
    description: "Aggregation of HRIS provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped."
  }

  dimension: hris_provider_final_clean_aggregated {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.hris_provider_final_clean_aggregated ;;
    description: "Aggregation of HRIS provider input: all competitors are grouped under ‘3. competitor’."
  }

  dimension: hris_provider_risk_level {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.hris_provider_risk_level ;;
    description: "Level of risk associated with the organization's HRIS provider."
  }

  dimension: contractor_eor_provider {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.contractor_eor_provider ;;
    description: "Main CSM input for Contractor / EOR provider."
  }

  dimension: contractor_eor_provider_final {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.contractor_eor_provider_final ;;
    description: "Defaulting contractor_eor_provider to null if there is no information."
  }

  dimension: contractor_eor_provider_final_clean {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.contractor_eor_provider_final_clean ;;
    html:
    {% if contractor_eor_provider_risk_level._value == 'high risk' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif contractor_eor_provider_risk_level._value == 'medium risk' %}
    <p style="color: white; background-color: #e87a2b;">{{ value }}</p>
    {% elsif contractor_eor_provider_risk_level._value == 'low risk' %}
    <p style="color: black; background-color: #f9ff94;">{{ value }}</p>
    {% elsif contractor_eor_provider_risk_level._value == 'no risk' %}
    <p style="color: black; background-color: #ebfff2;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Normalisation of Contractor / EOR provider input."
  }

  dimension: contractor_eor_provider_final_clean_simplified {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.contractor_eor_provider_final_clean_simplified ;;
    description: "Aggregation of Contractor / EOR provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped."
  }

  dimension: contractor_eor_provider_final_clean_aggregated {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.contractor_eor_provider_final_clean_aggregated ;;
    description: "Aggregation of Contractor / EOR provider input: all competitors are grouped under ‘3. competitor'."
  }

  dimension: contractor_eor_provider_risk_level {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.contractor_eor_provider_risk_level ;;
    description: "Level of risk associated with the organization's Contractor / EOR provider."
  }

  dimension: global_payroll_provider_main {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.global_payroll_provider_main ;;
    description: "Main CSM input for GP provider."
  }

  dimension: global_payroll_provider_other {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.global_payroll_provider_other ;;
    description: "Secondary CSM input for GP provider (used to provide more detail when the provider is not deel / one of our main competitors)."
  }

  dimension: global_payroll_provider_final {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.global_payroll_provider_final ;;
    description: "Concatenation of global_provider_main and global_provider_other, defaulting either of them to null if there is no information."
  }

  dimension: global_payroll_provider_final_clean {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.global_payroll_provider_final_clean ;;
    html:
    {% if global_payroll_provider_risk_level._value == 'high risk' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif global_payroll_provider_risk_level._value == 'medium risk' %}
    <p style="color: white; background-color: #e87a2b;">{{ value }}</p>
    {% elsif global_payroll_provider_risk_level._value == 'low risk' %}
    <p style="color: black; background-color: #f9ff94;">{{ value }}</p>
    {% elsif global_payroll_provider_risk_level._value == 'no risk' %}
    <p style="color: black; background-color: #ebfff2;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Normalisation of GP provider input."
  }

  dimension: global_payroll_provider_final_clean_simplified {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.global_payroll_provider_final_clean_simplified ;;
    description: "Aggregation of GP provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped."
  }

  dimension: global_payroll_provider_final_clean_aggregated {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.global_payroll_provider_final_clean_aggregated ;;
    description: "Aggregation of GP provider input: all competitors are grouped under ‘3. competitor'."
  }

  dimension: global_payroll_provider_risk_level {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.global_payroll_provider_risk_level ;;
    description: "Level of risk associated with the organization's GP provider."
  }

  dimension: domestic_payroll_provider_main {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.domestic_payroll_provider_main ;;
    description: "Main CSM input for DP provider."
  }

  dimension: domestic_payroll_provider_other {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.domestic_payroll_provider_other ;;
    description: "Secondary CSM input for DP provider (used to provide more detail when the provider is not deel / one of our main competitors)."
  }

  dimension: domestic_payroll_provider_final {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.domestic_payroll_provider_final ;;
    description: "Concatenation of domestic_provider_main and domestic_provider_other, defaulting either of them to null if there is no information."
  }

  dimension: domestic_payroll_provider_final_clean {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.domestic_payroll_provider_final_clean ;;
    html:
    {% if domestic_payroll_provider_risk_level._value == 'high risk' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif domestic_payroll_provider_risk_level._value == 'medium risk' %}
    <p style="color: white; background-color: #e87a2b;">{{ value }}</p>
    {% elsif domestic_payroll_provider_risk_level._value == 'low risk' %}
    <p style="color: black; background-color: #f9ff94;">{{ value }}</p>
    {% elsif domestic_payroll_provider_risk_level._value == 'no risk' %}
    <p style="color: black; background-color: #ebfff2;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Normalisation of DP provider input."
  }

  dimension: domestic_payroll_provider_final_clean_simplified {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.domestic_payroll_provider_final_clean_simplified ;;
    description: "Aggregation of DP provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped."
  }

  dimension: domestic_payroll_provider_final_clean_aggregated {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.domestic_payroll_provider_final_clean_aggregated ;;
    description: "Aggregation of DP provider input: all competitors are grouped under ‘3. competitor’."
  }

  dimension: domestic_payroll_provider_risk_level {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.domestic_payroll_provider_risk_level ;;
    description: "Level of risk associated with the organization's DP provider."
  }

  dimension: applicant_tracking_provider {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.applicant_tracking_provider ;;
    description: "Main CSM input for Applicant Tracking provider."
  }

  dimension: applicant_tracking_provider_final {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.contractor_eor_provider_final ;;
    description: "Defaulting applicant_tracking_provider to null if there is no information."
  }

  dimension: applicant_tracking_provider_final_clean {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.applicant_tracking_provider_final_clean ;;
    html:
    {% if applicant_tracking_provider_risk_level._value == 'high risk' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif applicant_tracking_provider_risk_level._value == 'medium risk' %}
    <p style="color: white; background-color: #e87a2b;">{{ value }}</p>
    {% elsif applicant_tracking_provider_risk_level._value == 'low risk' %}
    <p style="color: black; background-color: #f9ff94;">{{ value }}</p>
    {% elsif applicant_tracking_provider_risk_level._value == 'no risk' %}
    <p style="color: black; background-color: #ebfff2;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Normalisation of Applicant Tracking provider input."
  }

  dimension: applicant_tracking_provider_final_clean_simplified {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.applicant_tracking_provider_final_clean_simplified ;;
    description: "Aggregation of Applicant Tracking provider input: all competitors are grouped under ‘(other)’ and main competitors are not grouped."
  }

  dimension: applicant_tracking_provider_final_clean_aggregated {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.applicant_tracking_provider_final_clean_aggregated ;;
    description: "Aggregation of Applicant Tracking provider input: all competitors are grouped under ‘3. competitor’."
  }

  dimension: applicant_tracking_provider_risk_level {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.applicant_tracking_provider_risk_level ;;
    description: "Level of risk associated with the organization's Applicant Tracking provider."
  }

  dimension: risk_level_final {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.risk_level_final ;;
    description: "Level of risk associated with the organization as a whole, corresponding to the highest risk level across the organization's tech stack."
    hidden: yes
  }

  dimension: high_risk_competitor_segmentation {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.high_risk_competitor_segmentation ;;
    description: "Segmentation used to assess churn risk associated with clients that have high-risk competitors among their tech stack:
    * Red: Client only has active EOR contracts; Client has 20 or less active EOR contracts
    * Orange: Client only has active EOR contracts; Client more tha 20 active EOR contracts
    * Yellow: Client only has active EOR and GP contracts
    * Green: All other scenarios"
  }

  dimension: churned_reason {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.churned_reason ;;
    description: "Churned reason."
  }

  dimension: churned_sub_reason {
      group_label: "Tech Stack Dimensions"
      type: string
      sql: ${TABLE}. churned_sub_reason ;;
      description: "Churned subreason."
  }

  dimension: churned_addressable {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}. churned_addressable ;;
    description: "Churned addressable."
  }

  dimension: engagement_framework_score {
    group_label: "Organization Dimensions"
    type: number
    sql: ${TABLE}.engagement_framework_score ;;
    description: "Classifies the organization's engagement level into the CSM Engagement Framework scores to be used as an evaluation of CSM's portfolio concentration."
  }

  dimension: open_opportunities {
    group_label: "Organization Dimensions"
    type: number
    sql: ${TABLE}.open_opportunities ;;
    description: "Number of open opportunities for the organization as of the Reporting Date."
    html:
    <a target="new" href="/looks/10259?f[salesforce_accounts.organization_id]={{ organization_id._value }}&f[salesforce_opportunities.opportunity_created_date]=before+{{ day_after_reporting_date._value }}" title="View Opportunities for Organization">{{ open_opportunities._value }}</a>
    ;;
  }

  dimension: days_since_last_hris_provider_update {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.days_since_last_hris_provider_update ;;
    description: "Number of days between the date of the last change to the HRIS tech stack fields and the reporting date."
  }

  dimension: days_since_last_contractor_eor_provider_update {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.days_since_last_contractor_eor_provider_update ;;
    description: "Number of days between the date of the last change to the Contractor / EOR tech stack field and the reporting date."
  }

  dimension: days_since_last_global_payroll_provider_update {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.days_since_last_global_payroll_provider_update ;;
    description: "Number of days between the date of the last change to the GP tech stack fields and the reporting date."
  }

  dimension: days_since_last_domestic_payroll_provider_update {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.days_since_last_domestic_payroll_provider_update ;;
    description: "Number of days between the date of the last change to the DP tech stack fields and the reporting date."
  }

  dimension: days_since_last_applicant_tracking_provider_update {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.days_since_last_applicant_tracking_provider_update ;;
    description: "Number of days between the date of the last change to the Applicant Tracking tech stack field and the reporting date."
  }

  dimension: tech_stack_completion_ {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.tech_stack_completion ;;
    description: "Percentage of known tech stack."
  }

  dimension: data_score_ {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.data_score ;;
    description: "Score for tech stack data availability and accuracy (1 point for each of the 5 tech stack fields, if correctly filled in)."
  }

  dimension: fields_with_high_risk_competitor {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.fields_with_high_risk_competitor ;;
    description: "Count of tech stack fields where a high risk competitor is identified."
  }

  dimension: risk_score_ {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.risk_score ;;
    description: "Score for (lack of) churn risk (1 point for each of the 4 tech stack fields - ATS field is not included in the Risk Score - if they are not one of the main competitors)."
  }

  dimension: consolidation_score_ {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.consolidation_score ;;
    description: "Score for the CSM's tech stack consolidation efforts. 1 point is attributed if there are no high risk competitors (consolidation is not critical) or if there are 1 or more products with a high risk competitor, with an existing opportunity to consolidate (even if the opportunity has already been closed). Otherwise, 0 points are attributed."
  }

  dimension: tech_stack_score_ {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.tech_stack_score ;;
    description: "Final tech stack score, consisting of the sum of the data_score, risk_score and consolidation_score."
  }
#}

}

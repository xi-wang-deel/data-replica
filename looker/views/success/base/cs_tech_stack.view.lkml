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
## Description:'This table represents a daily view on our clients' Tech Stack (HRIS provider, Contractor / EOR provider, GP provider, DP provider).The main goal behind this table is to shed light on our clients’ tech stack in order to assess churn risk (especially high when clients are using major competitors) and identify consolidation opportunities.';;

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
    html:
    <a target="new" href="/looks/10259?f[salesforce_accounts.organization_id]={{ organization_id._value }}&f[salesforce_opportunities.sales_qualified_date]=before+{{ day_after_reporting_date._value }}" title="View Opportunities for Organization">{{ organization_id._value }}</a>
    ;;
    #link: {
      #label: "View Opportunities for Organization"
      #url: "/looks/10259?f[salesforce_accounts.organization_id]={{ organization_id._value }}&f[salesforce_opportunities.sales_qualified_date]=before+{{ day_after_reporting_date._value }}"
    #}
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

  dimension: is_onboarding_complete {
    group_label: "Organization Flags"
    type: yesno
    sql: ${TABLE}.is_onboarding_complete ;;
    description: "Defines if organization has completed the onboarding process by the reporting date."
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

  dimension: is_hris_provider_major_competitor {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_hris_provider_major_competitor ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag to determine whether or not the organization's HRIS provider is one of our main competitors (ADP, Rippling, Workday)"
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

  dimension: is_contractor_eor_provider_major_competitor {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_contractor_eor_provider_major_competitor ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag to determine whether or not the organization's Contractor / EOR provider is one of our main competitors (Gusto, Multiplier, Oyster, Papaya, Remote, Rippling)."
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

  dimension: is_global_payroll_provider_major_competitor {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_global_payroll_provider_major_competitor ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag to determine whether or not the organization's GP provider is one of our main competitors (ADP, Oyster, Papaya, Rippling, Workday)."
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

  dimension: is_domestic_payroll_provider_major_competitor {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_domestic_payroll_provider_major_competitor ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag to determine whether or not the organization's DP provider is one of our main competitors (ADP, BUK, Gusto, Rippling, Workday, Zenefits)."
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

  dimension: is_applicant_tracking_provider_major_competitor {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_applicant_tracking_provider_major_competitor ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag to determine whether or not the organization's Applicant Tracking provider is one of our main competitors (ADP, Bamboo, Rippling, Workday)."
  }

  dimension: is_applicant_tracking_provider_deel {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.is_applicant_tracking_provider_deel ;;
    description: "Flag to determine whether or not the organization's Applicant Tracking provider is Deel."
  }

  dimension: has_major_competitor {
    group_label: "Tech Stack Flags"
    type: yesno
    sql: ${TABLE}.has_major_competitor ;;
    html:
    {% if value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Flag to determine whether or not the organization uses any major competitor across their tech stack."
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
    description: "Flag to determine whether or not the organization is protected (no / low risk of churning), based on the Risk score (existence of major competitors in the tech stack) and Engagement score."
  }

  dimension: organization_name {
    group_label: "Organization Dimensions"
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization."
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
    {% if is_hris_provider_major_competitor._value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif is_hris_provider_major_competitor._value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Normalisation of HRIS provider input, as well as allocation to a group; in case there are multiple providers, it is either grouped under a separate group (‘3. competitor - (multiple)’) or allocated to a major competitor (if it exists)."
  }

  dimension: hris_provider_final_clean_simplified {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.hris_provider_final_clean_simplified ;;
    description: "Aggregation of HRIS provider input: all competitors are grouped under ‘(other)’ and major competitors are not grouped."
  }

  dimension: hris_provider_final_clean_aggregated {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.hris_provider_final_clean_aggregated ;;
    description: "Aggregation of HRIS provider input: all competitors are grouped under ‘3. competitor’ and major competitors under ‘4. major competitor."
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
    {% if is_contractor_eor_provider_major_competitor._value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif is_contractor_eor_provider_major_competitor._value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Normalisation of Contractor / EOR provider input, as well as allocation to a group; in case there are multiple providers, it is either grouped under a separate group (‘3. competitor - (multiple)’) or allocated to a major competitor (if it exists)."
  }

  dimension: contractor_eor_provider_final_clean_simplified {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.contractor_eor_provider_final_clean_simplified ;;
    description: "Aggregation of Contractor / EOR provider input: all competitors are grouped under ‘(other)’ and major competitors are not grouped."
  }

  dimension: contractor_eor_provider_final_clean_aggregated {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.contractor_eor_provider_final_clean_aggregated ;;
    description: "Aggregation of Contractor / EOR provider input: all competitors are grouped under ‘3. competitor’ and major competitors under ‘4. major competitor."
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
    {% if is_global_payroll_provider_major_competitor._value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif is_global_payroll_provider_major_competitor._value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Normalisation of GP provider input, as well as allocation to a group; in case there are multiple providers, it is either grouped under a separate group (‘3. competitor - (multiple)’) or allocated to a major competitor (if it exists)."
  }

  dimension: global_payroll_provider_final_clean_simplified {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.global_payroll_provider_final_clean_simplified ;;
    description: "Aggregation of GP provider input: all competitors are grouped under ‘(other)’ and major competitors are not grouped."
  }

  dimension: global_payroll_provider_final_clean_aggregated {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.global_payroll_provider_final_clean_aggregated ;;
    description: "Aggregation of GP provider input: all competitors are grouped under ‘3. competitor’ and major competitors under ‘4. major competitor."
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
    html:
    {% if is_domestic_payroll_provider_major_competitor._value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif is_domestic_payroll_provider_major_competitor._value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Concatenation of domestic_provider_main and domestic_provider_other, defaulting either of them to null if there is no information."
  }

  dimension: domestic_payroll_provider_final_clean {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.domestic_payroll_provider_final_clean ;;
    description: "Normalisation of DP provider input, as well as allocation to a group; in case there are multiple providers, it is either grouped under a separate group (‘3. competitor - (multiple)’) or allocated to a major competitor (if it exists)."
  }

  dimension: domestic_payroll_provider_final_clean_simplified {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.domestic_payroll_provider_final_clean_simplified ;;
    description: "Aggregation of DP provider input: all competitors are grouped under ‘(other)’ and major competitors are not grouped."
  }

  dimension: domestic_payroll_provider_final_clean_aggregated {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.domestic_payroll_provider_final_clean_aggregated ;;
    description: "Aggregation of DP provider input: all competitors are grouped under ‘3. competitor’ and major competitors under ‘4. major competitor."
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
    {% if is_applicant_tracking_provider_major_competitor._value == 'Yes' %}
    <p style="color: white; background-color: #e82b2e;">{{ value }}</p>
    {% elsif is_applicant_tracking_provider_major_competitor._value == 'No' %}
    <p style="color: black;">{{ value }}</p>
    {% endif %}
    ;;
    description: "Normalisation of Applicant Tracking provider input, as well as allocation to a group; in case there are multiple providers, it is either grouped under a separate group (‘3. competitor - (multiple)’) or allocated to a major competitor (if it exists)."
  }

  dimension: applicant_tracking_provider_final_clean_simplified {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.applicant_tracking_provider_final_clean_simplified ;;
    description: "Aggregation of Applicant Tracking provider input: all competitors are grouped under ‘(other)’ and major competitors are not grouped."
  }

  dimension: applicant_tracking_provider_final_clean_aggregated {
    group_label: "Tech Stack Dimensions"
    type: string
    sql: ${TABLE}.applicant_tracking_provider_final_clean_aggregated ;;
    description: "Aggregation of Applicant Tracking provider input: all competitors are grouped under ‘3. competitor’ and major competitors under ‘4. major competitor."
  }

  dimension: engagement_framework_score {
    group_label: "Organization Dimensions"
    type: number
    sql: ${TABLE}.engagement_framework_score ;;
    description: "Classifies the organization's engagement level into the CSM Engagement Framework scores to be used as an evaluation of CSM's portfolio concentration."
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

  dimension: tech_stack_completion {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.tech_stack_completion ;;
    description: "Percentage of known tech stack."
  }

  dimension: data_score {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.data_score ;;
    description: "Score for tech stack data availability and accuracy (1 point for each of the 5 tech stack fields, if correctly filled in)."
  }

  dimension: fields_with_major_competitor {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.fields_with_major_competitor ;;
    description: "Count of tech stack fields where a major competitor is identified."
  }

  dimension: risk_score {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.risk_score ;;
    description: "Score for (lack of) churn risk (1 point for each of the 4 tech stack fields - ATS field is not included in the Risk Score - if they are not one of the main competitors)."
  }

  dimension: tech_stack_score {
    group_label: "Tech Stack Dimensions"
    type: number
    sql: ${TABLE}.tech_stack_score ;;
    description: "Final tech stack score, consisting of the sum of the data_score and risk_score."
  }

#}

}

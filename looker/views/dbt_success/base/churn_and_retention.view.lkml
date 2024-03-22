view: churn_and_retention {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_success.churn_and_retention
    -- if prod -- analytics.dbt_success.churn_and_retention
    ;;

  dimension_group: analysed_month {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ANALYSED_MONTH" ;;
  }

  dimension: churned_reason {
    group_label: "Organization Dimensions"
    description: "Churn reason pulled from Vitally Account dataset."
    type: string
    sql: ${TABLE}."CHURNED_REASON" ;;
  }

  dimension: churned_sub_reason {
    group_label: "Organization Dimensions"
    description: "Churn sub reason pulled from Vitally Account dataset."
    type: string
    sql: ${TABLE}."CHURNED_SUB_REASON" ;;
  }

  dimension: churned_addressable {
    group_label: "Organization Dimensions"
    description: "Churn addressable flag pulled from Vitally Account dataset."
    type: string
    sql: ${TABLE}."CHURNED_ADDRESSABLE" ;;
  }

  dimension: contract_activity_type {
    group_label: "Contract Dimensions"
    description: "Contract level activity defined using monthly revenue comparisons."
    type: string
    sql: ${TABLE}."CONTRACT_ACTIVITY_TYPE" ;;
  }

  dimension_group: contract_completed {
    group_label: "Contract Dimensions"
    description: "Date that a contract was completed, pulled from contract dataset."
    type: time
    timeframes: [
      date
    ]
    sql: ${TABLE}."CONTRACT_COMPLETED_AT" ;;
  }

  dimension: contract_country {
    group_label: "Contract Dimensions"
    label: "Contract Country Code"
    type: string
    sql: ${TABLE}."CONTRACT_COUNTRY" ;;
  }

  dimension: contract_end_type {
    group_label: "Contract Dimensions"
    description: "Displays the type of contract end - whether it was a natural end, resignation, or termination."
    type: string
    sql: ${TABLE}."CONTRACT_END_TYPE" ;;
  }

  dimension: contract_end_reason {
    group_label: "Contract Dimensions"
    description: "Provides more context into the reasoning for why a contract ended."
    type: string
    sql: ${TABLE}."CONTRACT_END_REASON" ;;
  }

  dimension_group: contract_first_month {
    group_label: "Contract Dimensions"
    description: "First month that a contract generated a revenue record for the SaaS streams."
    type: time
    timeframes: [
      date,
      month
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."CONTRACT_FIRST_MONTH" ;;
  }

  dimension: contract_id {
    group_label: "Contract Dimensions"
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_oid {
    group_label: "Contract Dimensions"
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: contract_status {
    group_label: "Contract Dimensions"
    description: "Current status of contract."
    type: string
    sql: ${TABLE}."CONTRACT_STATUS" ;;
  }

  dimension: contract_type {
    group_label: "Contract Dimensions"
    description: "Specific product type of contract."
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: contract_type_group {
    group_label: "Contract Dimensions"
    description: "Group that contract type belongs. Shortened version for contract type."
    type: string
    sql: ${TABLE}."CONTRACT_TYPE_GROUP" ;;
  }

  dimension: is_contract_completed {
    group_label: "Contract Dimensions"
    description: "Boolean field that displays whether a contract was completed in a given month."
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_COMPLETED" ;;
  }

  dimension: is_contract_completed_month {
    group_label: "Contract Dimensions"
    description: "Boolean that displays whether a month is the month a contract was marked complete."
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_COMPLETED_MONTH" ;;
  }

  dimension: is_contract_first_month {
    group_label: "Contract Dimensions"
    description: "Boolean that displays if a month is the contracts first generated revenue."
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_FIRST_MONTH" ;;
  }

  dimension: is_contract_free {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_FREE" ;;
  }

  dimension: is_contract_saved {
    group_label: "Contract Dimensions"
    description: "Boolean that displays if a contract is returning after a no payment event."
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_SAVED" ;;
  }

  dimension: is_discount_end {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."IS_DISCOUNT_END" ;;
  }

  dimension: has_work_visa_contract {
    group_label: "Contract Dimensions"
    type: yesno
    sql: ${TABLE}."HAS_WORK_VISA_CONTRACT" ;;
  }

  dimension: has_benefits {
    group_label: "Contract Dimensions"
    description: "Boolean that displays if a the contract has benefits associated."
    type: yesno
    sql: ${TABLE}."HAS_BENEFITS" ;;
  }

  dimension: is_org_first_month {
    group_label: "Organization Dimensions"
    description: "Boolean that displays if a month is the first month an organization generated revenue."
    type: yesno
    sql: ${TABLE}."IS_ORG_FIRST_MONTH" ;;
  }

  dimension: is_org_integrated {
    group_label: "Organization Dimensions"
    description: "Boolean that displays if the organization has any integration enabled the month prior to analysed month."
    type: yesno
    sql: ${TABLE}."IS_ORG_INTEGRATED" ;;
  }

  dimension: is_org_jira_client_escalated {
    group_label: "Organization Dimensions"
    description: "Returns TRUE if an Organization has a Client Escalation ticket created in JIRA during the given month. Utilzing only Issue Types in ('Scale Client Escalations', 'Client Escalation')."
    type: yesno
    sql: ${TABLE}."IS_ORG_JIRA_CLIENT_ESCALATED" ;;
  }

  dimension: is_org_vitally_churn_noted {
    group_label: "Vitally Dimensions"
    description: "Returns True if the given organization has a vitally Churned Client note created in the given month."
    type: yesno
    sql: ${TABLE}."IS_ORG_VITALLY_CHURN_NOTED" ;;
  }

  dimension: is_org_vitally_saas_drop_noted {
    group_label: "Vitally Dimensions"
    description: "Returns True if the given organization has a vitally Revenue Warning (SaaS) note created in the given month."
    type: yesno
    sql: ${TABLE}."IS_ORG_VITALLY_SAAS_DROP_NOTED" ;;
  }

  dimension: is_org_jira_client_escalated_linked {
    group_label: "Linked Dimensions"
    description: "This is a Linked field. We have a link to a JIRA Look, that will filter by Organization, Created Month, and Issue Type: Client Escalation, Scale Client Escalation. You CANNOT aggregate using this dimension."
    type: yesno
    sql: ${TABLE}."IS_ORG_JIRA_CLIENT_ESCALATED" ;;
    link: {
      label: "View JIRA Escalations"
      url: "https://deel.cloud.looker.com/looks/4858?&f[fact_jira_issues.opsf_org_id]={{ churn_and_retention.organization_id._value }}&f[fact_jira_issues.issue_type]=Client Escalation,Scale Client Escalations&f[fact_jira_issues.created_day_month]={{ churn_and_retention.analysed_month_month._value }}"
    }
  }

  dimension: is_org_vitally_churn_noted_linked {
    group_label: "Linked Dimensions"
    description: "This is a Linked field. We have a link to a Vitally Notes Look, that will filter by Organization, Created Month, and Vitally Category: Churned Client. You CANNOT aggregate using this dimension."
    type: yesno
    sql: ${TABLE}."IS_ORG_VITALLY_CHURN_NOTED" ;;
    link: {
      label: "View Vitally Churned Client Notes"
      url: "https://deel.cloud.looker.com/looks/4857?&f[dim_organization.organization_id]={{ churn_and_retention.organization_id._value }}&f[vitally_notes_api.note_category_id]=80a4cb1d-a770-4cc1-935f-65cd7e8143a7&f[vitally_notes_api.note_created_month]={{ churn_and_retention.analysed_month_month._value }}"
    }
  }

  dimension: is_org_vitally_saas_drop_noted_linked {
    group_label: "Linked Dimensions"
    description: "This is a Linked field. We have a link to a Vitally Notes Look, that will filter by Organization, Created Month, and Vitally Category: Revenue Warning. You CANNOT aggregate using this dimension."
    type: yesno
    sql: ${TABLE}."IS_ORG_VITALLY_SAAS_DROP_NOTED" ;;
    link: {
      label: "View Vitally SaaS Revenue Drop Notes"
      url: "https://deel.cloud.looker.com/looks/4857?&f[dim_organization.organization_id]={{ churn_and_retention.organization_id._value }}&f[vitally_notes_api.note_category_id]=4394d048-a00b-4fef-a8be-a221f202f40e&f[vitally_notes_api.note_created_month]={{ churn_and_retention.analysed_month_month._value }}"
    }
  }

  dimension: is_org_wework {
    group_label: "Organization Dimensions"
    description: "Boolean that displays if the organization has any active WeWork pass in the given month."
    type: yesno
    sql: ${TABLE}."IS_ORG_WEWORK" ;;
  }

  dimension: is_org_hofy {
    group_label: "Organization Dimensions"
    description: "Boolean that displays if the organization has any active Hofy equipment in the given month."
    type: yesno
    sql: ${TABLE}."IS_ORG_HOFY" ;;
  }

  dimension: is_org_equipment_provided {
    group_label: "Organization Dimensions"
    description: "Boolean that displays if the organization has any active provided equipment in the given month."
    type: yesno
    sql: ${TABLE}."IS_ORG_PROVIDED" ;;
  }

  dimension: is_org_nda {
    group_label: "Organization Dimensions"
    description: "Boolean that displays if the organization has any active NDA in the given month."
    type: yesno
    sql: ${TABLE}."IS_ORG_NDA" ;;
  }

  dimension: is_org_dpa {
    group_label: "Organization Dimensions"
    description: "Boolean that displays if the organization has any active DPA contract in the given month."
    type: yesno
    sql: ${TABLE}."IS_ORG_DPA" ;;
  }

  dimension: is_org_shield {
    group_label: "Organization Dimensions"
    description: "Boolean that displays if the organization has any active Shield contract in the given month."
    type: yesno
    sql: ${TABLE}."IS_ORG_SHIELD" ;;
  }

  dimension: is_org_travel_insurance {
    group_label: "Organization Dimensions"
    description: "Boolean that displays if the organization has any active travel insurance in the given month."
    type: yesno
    sql: ${TABLE}."IS_ORG_TRAVEL_INSURANCE" ;;
  }

  dimension: has_onboarding_assignment {
    group_label: "Organization Dimensions"
    description: "Returns TRUE if assigned sf_csm_id value belongs to a salesforce user with sub_department_c equal to 'Onboarding'. The process dependency is that an organization assigned to an OBM is still in Onboarding, or no longer managed."
    type: yesno
    sql: ${TABLE}."HAS_ONBOARDING_ASSIGNMENT" ;;
  }

  dimension: org_integration_types {
    group_label: "Organization Dimensions"
    description: "List of integration types the organization had the month prior to the analysed month"
    type: string
    sql: ${TABLE}."ORG_INTEGRATION_TYPES" ;;
  }

  dimension: local_currency {
    group_label: "Contract Dimensions"
    description: "List of local currencies for a contract's revenue records in a given month."
    type: string
    sql: ${TABLE}."LOCAL_CURRENCY" ;;
  }

  dimension: organization_activity_type {
    group_label: "Organization Dimensions"
    description: "Organization level activity defined using monthly revenue comparisons, as well as contract counts."
    type: string
    sql: ${TABLE}."ORGANIZATION_ACTIVITY_TYPE" ;;
  }

  dimension: organization_id {
    group_label: "Organization Dimensions"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    # link: {
    #   label: "Organization Churn Summary"
    #   url: "https://deel.cloud.looker.com/dashboards/1009?Grouping={{ _filters['churn_and_retention.grouping'] | url_encode }}&Organization+ID={{ value }}&Analysed+Month={{ _filters['churn_and_retention.analysed_month_month'] | url_encode }}&Grouping={{ _filters['churn_and_retention.grouping'] | url_encode }}"
    #   # url: "https://deel.cloud.looker.com/dashboards/1009?Organization+ID={{ value }}"
    # }
  }

  dimension_group: org_first_month {
    group_label: "Organization Dimensions"
    description: "Date for organization first revenue record."
    type: time
    timeframes: [
      date,
      month
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ORG_FIRST_MONTH" ;;
  }

  dimension_group: prev_org_churn_month {
    group_label: "Organization Dimensions"
    description: "If previous record for organization was a churn event, this field will populate that date on the current record."
    type: time
    timeframes: [
      date,
      month
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."PREV_ORG_CHURN_MONTH" ;;
  }

  dimension: org_key  {
    type: string
    hidden: yes
    sql: ${analysed_month_month} || ${organization_id}  ;;
  }

  dimension: is_org_churn_final  {
    group_label: "Organization Dimensions"
    description: "Boolean that displays if an organization's churn event is a final event - meaning they have not continued to generate SaaS revenue at a later date."
    type: yesno
    sql: ${TABLE}."IS_ORG_CHURN_FINAL" ;;
  }

  dimension: is_contract_churn_final  {
    group_label: "Contract Dimensions"
    description: "Boolean that displays if a contracts's no_payment / churn event is a final event - meaning they have not continued to generate SaaS revenue at a later date."
    type: yesno
    sql: ${TABLE}."IS_CONTRACT_CHURN_FINAL" ;;
  }

  dimension: is_excluding_last_3_months{
    group_label: "Date Dimensions"
    description: "Filter by Yes to remove the latest 3 completed months from the window."
    type: yesno
    sql: ${TABLE}."ANALYSED_MONTH" < DATE_TRUNC('month', GETDATE()) - interval '3 month' ;;
  }

  dimension: revenue_stream {
    group_label: "Contract Dimensions"
    description: "List of different revenue streams recorded in a contract's monthly record."
    type: string
    sql: ${TABLE}."REVENUE_STREAM" ;;
  }

  dimension: note_saas_drop_reason {
    group_label: "Vitally Dimensions"
    description: "Reason selected for custom field - vitally.custom.reasonForDropInSaaS; Note: These values are only present for contraction, churn, and at risk organization level activity."
    type: string
    sql: ${TABLE}."NOTE_SAAS_DROP_REASON" ;;
  }

  dimension: note_saas_drop_reason_detail {
    group_label: "Vitally Dimensions"
    description: "Reason details entered into custom field - vitally.custom.detailedReasonDropInSaaSRevenue; Note: These values are only present for contraction, churn, and at risk organization level activity."
    type: string
    sql: ${TABLE}."NOTE_SAAS_DROP_REASON_DETAIL" ;;
  }

  dimension: is_org_new {
    type: yesno
    hidden: yes
    sql: ${organization_activity_type} in ('new', 'return after churn');;
  }

  dimension: is_contract_new{
    type: yesno
    hidden: yes
    sql: ${contract_activity_type} in ('new', 'saved flat', 'saved price up', 'saved price down');;
  }

  dimension: is_contract_flat{
    type: yesno
    hidden: yes
    sql: ${contract_activity_type} in ('flat', 'return flat');;
  }

  dimension: is_contract_price_down{
    type: yesno
    hidden: yes
    sql: ${contract_activity_type} in ('price down', 'return price down');;
  }

  dimension: is_contract_price_up{
    type: yesno
    hidden: yes
    sql: ${contract_activity_type} in ('price up', 'return price up');;
  }


}

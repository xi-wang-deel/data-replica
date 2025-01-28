include: "../base/peo_contracts.view.lkml"

view: +peo_contracts {

##################
#---VIEW ADMIN---#
##################

## Owner:'MACIEJ_SZTURO' ;;
## Created date:10/25/23;;
## Updated date:10/25/23;;
## Description: This is refined view for PEO contracts model.


##################
#---PARAMETERS---#
##################

#{

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    default_value: "Date"
  }

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      deel_contract_id,
      deel_contract_oid,
      admin_dash_link,
      legal_company_name_clean,
      first_name,
      last_name,
      admin_contract_status,
      prism_contract_status,
      peo_start_date,
      start_date_in_past_or_future,
      has_additional_details_submitted,
      has_bank_details_submitted,
      has_all_mandatory_compliance_documents_submitted,
      has_all_mandatory_compliance_documents_required_before_start,
      mandatory_compliance_documents_submitted_vs_required,
      mandatory_compliance_documents_submitted_vs_required_within_30_days,
      mandatory_compliance_documents_submitted_vs_required_before_start,
      missing_compliance_documents_titles_required_before_start,
      has_i9_section2_representative_elected,
      has_i9_section2_submitted_by_representative
    ]
  }

  set: detail_nps {
    fields: [
      first_name,
      last_name,
      employee_email,
      legal_company_name_clean,
      peo_employee_profile_id,
      country,
      peo_start_date
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: dynamic_timeframe_created {
    type: string
    group_label: "Contract details"
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' THEN ${created_date}
        when {% parameter timeframe_picker %} = 'Week' THEN ${created_week}
        when {% parameter timeframe_picker %} = 'Month' THEN ${created_month}
      end ;;
    description: "Dynamic timeframe allowing date agregation in filters - created date."
  }

  dimension: dynamic_timeframe_peo_start {
    type: string
    group_label: "Contract details"
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' THEN ${peo_start_date}
        when {% parameter timeframe_picker %} = 'Week' THEN ${peo_start_week}
        when {% parameter timeframe_picker %} = 'Month' THEN ${peo_start_month}
      end ;;
    description: "Dynamic timeframe allowing date agregation in filters - PEO start date."
  }

  dimension: dynamic_timeframe_peo_contract_activated {
    type: string
    group_label: "Contract details"
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' THEN ${activated_at_date}
        when {% parameter timeframe_picker %} = 'Week' THEN ${activated_at_week}
        when {% parameter timeframe_picker %} = 'Month' THEN ${activated_at_month}
      end ;;
    description: "Dynamic timeframe allowing date agregation in filters - PEO contract activation date."
  }

  dimension: dynamic_timeframe_peo_contract_deactivated {
    type: string
    group_label: "Contract details"
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' THEN ${deactivated_at_date}
        when {% parameter timeframe_picker %} = 'Week' THEN ${deactivated_at_week}
        when {% parameter timeframe_picker %} = 'Month' THEN ${deactivated_at_month}
      end ;;
    description: "Dynamic timeframe allowing date agregation in filters - PEO contract deactivation date."
  }

  dimension: start_date_in_past_or_future {
    type: string
    group_label: "Contract details"
    sql:
      case
        when ${peo_start_date} <= current_date() THEN 'past or today'
        when ${peo_start_date} > current_date() + interval '10 days' THEN 'future not at risk'
        else 'future at risk'
      end ;;
    description: "Dimension indicates if expected PEO start date in the past or today or is in the future.
    If start date of PEO contract is within 10 calendar days from now, then it is at risk."
  }

  dimension: product_code_list {
    type: string
    hidden: yes
    sql: ${salesforce_opportunities.product_code_list} ;;
    description: "Product code list"
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_peo_contracts {
    type: count_distinct
    label: "Count PEO contracts"
    sql: ${deel_contract_id} ;;
    drill_fields: [detail*]
    link: {label: "NPS details"  url: "{{ nps_dummy_measure._link }}&sorts=peo_start_date+asc"}
    description: "Count PEO contracts"
  }

  measure: count_peo_clients {
    type: count_distinct
    label: "Count PEO clients"
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count PEO clients"
  }

  measure: median_days_onboarded_to_first_contract {
    type: median
    group_label: "Onboarding metrics"
    label: "Median days from client onboarding to first PEO contract"
    sql: datediff('day',${salesforce_opportunities.onboarding_date},${org_first_peo_contract_created_at_date}) ;;
    filters: [product_code_list: "%PEO%"]
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average days from client onboarding to first PEO contract"
  }

  measure: avg_days_onboarded_to_first_contract {
    type: average
    group_label: "Onboarding metrics"
    label: "Avg days from client onboarding to first PEO contract"
    sql: datediff('day',${salesforce_opportunities.onboarding_date},${org_first_peo_contract_created_at_date}) ;;
    filters: [product_code_list: "%PEO%"]
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average days from client onboarding to first PEO contract"
  }

  measure: median_days_opportunity_closed_to_peo_enabled {
    type: median
    group_label: "Onboarding metrics"
    sql: datediff("day",${client_salesforce_opportunity_close_date},${dim_organization.deel_peo_last_enabled_date}) ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Median days from opportunity closed to PEO enabled"
  }

  measure: avg_days_opportunity_closed_to_peo_enabled {
    type: average
    group_label: "Onboarding metrics"
    sql: datediff("day",${client_salesforce_opportunity_close_date},${dim_organization.deel_peo_last_enabled_date}) ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average days from opportunity closed to PEO enabled"
  }

  measure: median_days_peo_enabled_to_first_peo_contract {
    type: median
    group_label: "Onboarding metrics"
    sql: datediff("day",${dim_organization.deel_peo_last_enabled_date},${created_date}) ;;
    filters: [is_org_first_peo_contract_created: "yes"]
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Median days from PEO enabled to first PEO Contract created"
  }

  measure: avg_days_peo_enabled_to_first_peo_contract {
    type: average
    group_label: "Onboarding metrics"
    sql: datediff("day",${dim_organization.deel_peo_last_enabled_date},${created_date}) ;;
    filters: [is_org_first_peo_contract_created: "yes"]
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average days from PEO enabled to first PEO Contract created"
  }

  measure: avg_days_invitation_sent_to_additional_docs {
    type: average
    group_label: "Onboarding metrics"
    label: "Avg days from EE invitation to additional docs submitted"
    sql: datediff('day',${invitation_email_sent_date},${step_additional_details_completed_date}) ;;
    filters: [

        invitation_email_sent_date: "NOT NULL",
        step_additional_details_completed_date: "NOT NULL"
    ] #product_code_list: "~PEO",
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average days from EE invitation to additional docs submitted"
  }

  measure: avg_days_invitation_sent_to_compliance_docs {
    type: average
    group_label: "Onboarding metrics"
    label: "Avg days from EE invitation to compliance docs submitted"
    sql: datediff('day',${invitation_email_sent_date},${qle_compliance_doc_submitted_at_date}) ;;
    filters: [

      invitation_email_sent_date: "NOT NULL",
      qle_compliance_doc_submitted_at_date: "NOT NULL"
    ] #product_code_list: "~PEO",
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average days from EE invitation to compliance docs submitted"
  }

  measure: avg_days_invitation_sent_to_bank_details {
    type: average
    group_label: "Onboarding metrics"
    label: "Avg days from EE invitation to bank details completed"
    sql: datediff('day',${invitation_email_sent_date},${step_bank_details_completed_date}) ;;
    filters: [

      invitation_email_sent_date: "NOT NULL",
      step_bank_details_completed_date: "NOT NULL"
    ] #product_code_list: "~PEO",
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average days from EE invitation to bank details completed"
  }

  measure: avg_days_contract_created_to_contract_activated {
    type: average
    group_label: "Onboarding metrics"
    label: "Avg days from contract creation to activation"
    sql: datediff('day',${created_date},${activated_at_date}) ;;
    filters: [

      created_date: "NOT NULL",
      activated_at_date: "NOT NULL"
    ] #product_code_list: "~PEO",
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Average days from contract creation to activation"
  }

  measure: median_days_invitation_sent_to_additional_docs {
    type: median
    group_label: "Onboarding metrics"
    label: "Median days from EE invitation to additional docs submitted"
    sql: datediff('day',${invitation_email_sent_date},${step_additional_details_completed_date}) ;;
    filters: [

      invitation_email_sent_date: "NOT NULL",
      step_additional_details_completed_date: "NOT NULL"
    ] #product_code_list: "~PEO",
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Median days from EE invitation to additional docs submitted"
  }

  measure: median_days_invitation_sent_to_compliance_docs {
    type: median
    group_label: "Onboarding metrics"
    label: "Median days from EE invitation to compliance docs submitted"
    sql: datediff('day',${invitation_email_sent_date},${qle_compliance_doc_submitted_at_date}) ;;
    filters: [

      invitation_email_sent_date: "NOT NULL",
      qle_compliance_doc_submitted_at_date: "NOT NULL"
    ] #product_code_list: "~PEO",
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Median days from EE invitation to compliance docs submitted"
  }

  measure: median_days_invitation_sent_to_bank_details {
    type: median
    group_label: "Onboarding metrics"
    label: "Median days from EE invitation to bank details completed"
    sql: datediff('day',${invitation_email_sent_date},${step_bank_details_completed_date}) ;;
    filters: [

      invitation_email_sent_date: "NOT NULL",
      step_bank_details_completed_date: "NOT NULL"
    ] #product_code_list: "~PEO",
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Median days from EE invitation to bank details completed"
  }

  measure: median_days_contract_created_to_contract_activated {
    type: median
    group_label: "Onboarding metrics"
    label: "Median days from contract creation to activation"
    sql: datediff('day',${created_date},${activated_at_date}) ;;
    filters: [

      created_date: "NOT NULL",
      activated_at_date: "NOT NULL"
    ] #product_code_list: "~PEO",
    value_format_name: decimal_2
    drill_fields: [detail*]
    description: "Median days from contract creation to activation"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

  measure: nps_dummy_measure {
    drill_fields: [detail_nps*]
    hidden:yes
    sql: 1=1 ;;
  }

#}

}

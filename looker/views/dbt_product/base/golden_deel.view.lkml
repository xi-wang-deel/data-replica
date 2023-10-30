view: golden_deel {
  sql_table_name: dbt_product.golden_deel ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:10/20/23;;
## Updated date:10/20/23;;
## Description: This model aims to track usage / adoption of all Deel features per organization.

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_id {
    type: string
    label: "Organization ID"
    primary_key: yes
    group_label: "Organization details"
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: legal_company_name_clean {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.legal_company_name_clean ;;
    description: "Clean legal name of an organization"
  }

  dimension: organization_admin_emails {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.organization_admin_emails ;;
    description: "List of admin emails from an organization"
  }

  dimension: company_size_segment {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.company_size_segment ;;
    description: "Company size segment from salesforce"
  }

  dimension: company_segment {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.company_segment ;;
    description: "Company segment from salesforce"
  }

  dimension: account_csm_segment {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.account_csm_segment ;;
    description: "CSM segment from salesforce"
  }

  dimension: industry {
    type: string
    group_label: "Organization details"
    sql: ${TABLE}.industry ;;
    description: "Company industry from salesforce"
  }

  dimension: active_ic_contracts {
    type: number
    label: "Active IC contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_ic_contracts ;;
    description: "Number of currently active IC contracts"
  }

  dimension: active_gp_contracts {
    type: number
    label: "Active GP contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_gp_contracts ;;
    description: "Number of currently active GP contracts"
  }

  dimension: active_hris_contracts {
    type: number
    label: "Active HRIS contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_hris_contracts ;;
    description: "Number of currently active HRIS contracts"
  }

  dimension: active_eor_contracts {
    type: number
    label: "Active EOR contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_eor_contracts ;;
    description: "Number of currently active EOR contracts"
  }

  dimension: active_peo_contracts {
    type: number
    label: "Active PEO contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.active_peo_contracts ;;
    description: "Number of currently active PEO contracts"
  }

  dimension: total_active_contracts {
    type: number
    label: "Total active contracts"
    group_label: "Active contracts"
    sql: ${TABLE}.total_active_contracts ;;
    description: "Number of currently active contracts of all types"
  }

  dimension: total_active_workflows_per_org {
    type: number
    label: "Total active workflows per org"
    group_label: "All: Workflows"
    sql: ${TABLE}.total_active_workflows_per_org ;;
    description: "Number of currently active workflows per organization"
  }

  dimension: active_contracts_with_equipment {
    type: number
    label: "Active contracts with equipment"
    group_label: "All: Equipment"
    sql: ${TABLE}.active_contracts_with_equipment ;;
    description: "Number of currently active contracts that have at least one equipment assigned"
  }

  dimension: active_contracts_with_autopay {
    type: number
    label: "Active contracts with autopay"
    group_label: "All: Autopay"
    sql: ${TABLE}.active_contracts_with_autopay ;;
    description: "Number of currently active contracts that have at least one autopay invoice"
  }

  dimension: active_contracts_with_documents {
    type: number
    label: "Active contracts with documents"
    group_label: "All: Documents"
    sql: ${TABLE}.active_contracts_with_documents ;;
    description: "Number of currently active contracts that engaged with document feature (signature, acknowledgement, submission)"
  }

  dimension: pct_active_contracts_with_equipment {
    type: number
    label: "% Active contracts with equipment"
    group_label: "All: Equipment"
    sql: ${TABLE}.pct_active_contracts_with_equipment ;;
    value_format_name: percent_2
    description: "Ratio of currently active contracts that has at least one equipment assigned out of all active IC contracts"
  }

  dimension: pct_active_contracts_with_autopay {
    type: number
    label: "% Active contracts with autopay"
    group_label: "All: Autopay"
    sql: ${TABLE}.pct_active_contracts_with_autopay ;;
    value_format_name: percent_2
    description: "Ratio of currently active contracts that have at least one autopay invoice out of all active IC contracts"
  }

  dimension: pct_active_contracts_with_documents {
    type: number
    label: "% Active contracts with documents"
    group_label: "All: Documents"
    sql: ${TABLE}.pct_active_contracts_with_documents ;;
    value_format_name: percent_2
    description: "Ratio of currently active contracts that engaged with document feature (signature, acknowledgement, submission) out of all active contracts"
  }

  dimension: is_org_chart_adopted {
    type: yesno
    label: "Is Org Chart adopted"
    group_label: "All: Org Chart"
    sql: ${TABLE}.is_org_chart_adopted ;;
    description: "Flag (T/F) indicating if org chart is adopted by organization. Adopted in this case mean >85% of workers with a direct manager assigned."
  }

  dimension: is_deel_hr_adopted {
    type: yesno
    label: "Is Deel HR adopted"
    group_label: "All: Deel HR"
    sql: ${TABLE}.is_deel_hr_adopted ;;
    description: "Flag (T/F) indicating if Deel HR is adopted by organization. Adopted in this case mean all their workforce added to Deel."
  }

#}

}

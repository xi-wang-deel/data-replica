view: rpt_cs_ic_risk_smb_pooled {
  sql_table_name:
    -- if dev -- dev_analytics.rpt_success.rpt_cs_ic_risk_smb_pooled
    -- if prod -- analytics.rpt_success.rpt_cs_ic_risk_smb_pooled
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: CS ;;
## Created date: 02/09/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: organization_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.organization_id ;;
    description: "Unique identifier for the organization."
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Name of the organization."
  }

  dimension: account_csm_segment {
    type: string
    sql: ${TABLE}.account_csm_segment ;;
    description: "CSM segment classification of the account."
  }

  dimension: account_owner {
    type: string
    sql: ${TABLE}.account_owner ;;
    description: "Salesforce account owner assigned to the organization."
  }

  dimension: csm {
    type: string
    sql: ${TABLE}.csm ;;
    description: "Customer Success Manager assigned to the organization."
  }

  dimension: poc_email {
    type: string
    sql: ${TABLE}.poc_email ;;
    description: "Primary point of contact email for the organization."
  }

  dimension: max_active_contracts {
    type: number
    sql: ${TABLE}.max_active_contracts_ty ;;
    description: "Maximum number of active IC contracts observed year-to-date for the organization."
  }

  dimension: date_max_active_contracts {
    type: date
    sql: ${TABLE}.date_max_active_contracts_ty ;;
    description: "Date on which the maximum active IC contracts were observed year-to-date."
  }

  dimension: current_active_ic_contracts {
    type: number
    sql: ${TABLE}.current_active_ic_contracts ;;
    description: "Current number of active IC contracts for the organization."
  }

  dimension: deactivated_contract_oids {
    type: string
    sql: ${TABLE}.deactivated_contract_oids ;;
    description: "List of contract IDs that were deactivated for the organization."
  }

  dimension: count_contracts_deactivated_this_week {
    type: number
    sql: ${TABLE}.count_contracts_deactivated_this_week ;;
    description: "Number of IC contracts that were deactivated within the last 7 days."
  }

#}

}

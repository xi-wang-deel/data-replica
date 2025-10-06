view: standalone_mobility_sales_crediting_arr {
  sql_table_name:
   -- if dev -- dev_analytics.sales.standalone_mobility_sales_crediting_arr
   -- if prod -- analytics.sales.standalone_mobility_sales_crediting_arr
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Thomas Chan ;;
## Created date: 09/19/25;;
## Updated date: 09/19/25;;
## Description: Model used by Mobility team for crediting reps. ;;

#}


############
#---SETS---#
############

#{
  set: detail {
    fields: [
        crediting_date,
        contract_id,
        case_name,
        crediting_arr,
        crediting_owner_name,
        crediting_owner_id,
        crediting_owner_email,
        crediting_value_rule,
        uid,
        process_id
     ]
  }


##################
#---DIMENSIONS---#
##################

#{

  dimension: uid {
    type: string
    sql: ${TABLE}.uid ;;
    description: "Unique key created from contract id, process id, crediting owner id and crediting date"
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract ID from Deel platform. Unique identifier of the contract and FK to other tables."
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "Unique ID for the record"
  }

  dimension: crediting_owner_id {
    type: string
    sql: ${TABLE}.crediting_owner_id ;;
    description: "Salesforce user id of the credit owner (gm agent)"
  }

  dimension: case_name {
    type: string
    sql: ${TABLE}.case_name ;;
    description: "Name of applicant on the mobility case"
  }

  dimension: crediting_owner_name {
    type: string
    sql: ${TABLE}.crediting_owner_name ;;
    description: "Salesforce name of the credit owner (gm agent)"
  }

  dimension: crediting_owner_email {
    type: string
    sql: ${TABLE}.crediting_owner_email ;;
    description: "Salesforce email of the credit owner (gm agent)"
  }

  dimension: crediting_value_rule {
    type: string
    sql: ${TABLE}.crediting_value_rule ;;
    description: "eor_mobility_standalone for all here"
  }

  dimension: dim_crediting_arr {
    hidden: yes
    type: string
    sql: ${TABLE}.crediting_arr ;;
    description: "Invoice amount minus the government fees but including the extra mobility fee thats included if the case is associated with a mobility credit"
    value_format_name: usd_0
  }

  dimension: dim_crediting_mrr {
    hidden: yes
    type: string
    sql: ${TABLE}.crediting_mrr ;;
    description: "arr / 12"
    value_format_name: usd_0
  }

  dimension_group: crediting {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.crediting_date ;;
    description: "Invoice paid date"
  }

#}


##################
#--- MEASURES ---#
##################

#{

  measure: crediting_arr {
    type: sum
    sql: ${dim_crediting_arr} ;;
    label: "Crediting ARR"
    description: "Invoice amount minus the government fees but including the extra mobility fee thats included if the case is associated with a mobility credit"
    value_format_name: usd_0
    drill_fields: [detail*]
  }

  measure: crediting_mrr {
    type: sum
    sql: ${dim_crediting_mrr} ;;
    label: "Crediting MRR"
    description: "arr / 12"
    value_format_name: usd_0
    drill_fields: [detail*]
  }

#}

}

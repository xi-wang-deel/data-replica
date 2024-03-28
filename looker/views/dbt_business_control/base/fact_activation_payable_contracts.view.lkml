view: fact_activation_payable_contracts {
  sql_table_name: "DBT_BUSINESS_CONTROL"."FACT_ACTIVATION_PAYABLE_CONTRACTS";;

  ##################
  #---VIEW ADMIN---#
  ##################

  #{

  ## Owner:'KEVYN BORGES' ;;
  ## Created date:03/14/24;;
  ## Updated date:03/14/24;;
  ## Description:This model is responsible for concentrating the activation/deactivation of payable contracts;;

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
  dimension: revenue_activation_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.payable_activation_key ;;
    label: "Surrogate key using date_month and contract_id as to have a primary key avoiding duplicates"
  }

  dimension_group: contribution {
    group_label: "Payable Issue Date"
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date_month ;;
    description: "Month of payable based on the issue date of an invoice"
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID for a given invoice"
  }

  dimension: is_payable {
    type: yesno
    sql: ${TABLE}.is_revenue_contributor ;;
    description: "Boolean field checking if the contract is payable in a given month"
  }

  dimension: is_payable_activated {
    type: yesno
    sql: ${TABLE}.is_payable_activated ;;
    description: "is_activated flag. It will be true once the last month we didn't find any invoice issued for this contract id"
  }

  dimension: is_payable_deactivated {
    type: yesno
    sql: ${TABLE}.is_payable_deactivated ;;
    description: "is_deactivated flag. It will be true once the next month we didn't find any invoice issued for this contract id"
  }
#}
}

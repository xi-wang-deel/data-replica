view: fact_activation_revenue_contributors {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_business_control.fact_activation_revenue_contributors
    -- if prod -- analytics.dbt_business_control.fact_activation_revenue_contributors
    ;;

  ##################
  #---VIEW ADMIN---#
  ##################

  #{

  ## Owner:'THOMAS_CHAN' ;;
  ## Created date:01/12/24;;
  ## Updated date:01/12/24;;
  ## Description:This model is responsible for concentrating the activation/deactivation of revenue contributors;;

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
    type: string
    sql: ${TABLE}.revenue_activation_key ;;
    label: "Surrogate key using date_month, contract_id and revenue stream id as to have a primary key avoiding duplicates"
  }

  dimension_group: contribution {
    group_label: "Revenue Contribution Date"
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date_month ;;
    description: "Month of revenue contribution based on the revenue date"
  }

  dimension: contract_id {
    type: string
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID for a given revenue"
  }

  dimension: revenue_stream_id {
    type: string
    sql: ${TABLE}.revenue_stream_id ;;
    description: "Revenue stream ID based on the fact_revenues"
  }

  dimension: is_revenue_contributor {
    type: yesno
    sql: ${TABLE}.is_revenue_contributor ;;
    description: "Boolean field checking if the contract is revneue contributor in a given month"
  }

  dimension: is_activated {
    type: yesno
    sql: ${TABLE}.is_activated ;;
    description: "is_activated flag. It will be true once the last month we didn't find any revenue for this contract id"
  }

  dimension: is_deactivated {
    type: yesno
    sql: ${TABLE}.is_deactivated ;;
    description: "is_deactivated flag. It will be true once the next month we didn't find any revenue for this contract id"
  }
#}
}

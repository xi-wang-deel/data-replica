view: deel_mobility_retention {
    sql_table_name:
    -- if dev -- dev_analytics.dbt_mobility.deel_mobility_retention
    -- if prod -- analytics.dbt_mobility.deel_mobility_retention
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:10/09/23;;
## Updated date:10/09/23;;
## Description:None;;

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

  dimension_group: contract_first {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.contract_first_month ;;
    description: "Month the contract has its first SaaS revenue, it marks the initiation of a cohort"
  }

  dimension_group: analysed {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}.analysed_month ;;
    description: "Month in which the churn is assessed"
  }

  dimension: is_mobility {
    type: yesno
    sql: ${TABLE}.is_mobility ;;
    description: "Classifier to check if a contract has ever had any mobility product team revenue"
  }

  dimension: number_contracts {
    type: number
    sql: ${TABLE}.number_contracts ;;
    description: "How many contracts were created in that first_contract_month"
  }

  dimension: number_months {
    type: number
    sql: ${TABLE}.number_months ;;
    description: "Number months between the contract first month and the analysed month"
  }

  dimension: number_active_contracts {
    type: number
    sql: ${TABLE}.number_active_contracts ;;
    description: "How many contracts are still active at the end of the analysed month"
  }

  dimension: active_percentage {
    type: number
    sql: ${TABLE}.active_percentage ;;
    description: "Out of all the contracts that were created in that contract_created_month, how many are still active in this analysed month"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}


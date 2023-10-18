include: "/looker/views/dbt_mobility/base/deel_mobility_retention.view.lkml"
view: +deel_mobility_retention {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [contract_first_month,
             analysed_month,
             number_contracts]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: active_percentage_for_calculations {
    type: number
    sql: ${number_active_contracts} * ${active_percentage};;
    description: "Calculation to properly get the average active percentage per months after first contract month"
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: avg_active_percentage {
    type: average
    value_format_name: percent_0
    sql: ${active_percentage} ;;
    drill_fields: [detail*]
    description: "Measure for the Active Percentage"
  }

  measure: total_active_contracts {
    type: sum
    sql: ${number_active_contracts} ;;
    drill_fields: [detail*]
    description: "Total Number of Contracts that are still active in the analysed month"
  }

  measure: total_active_percentage_calculation {
    type: sum
    sql: ${active_percentage_for_calculations} ;;
    drill_fields: [detail*]
    description: "Sum of the above calculation, it is later divided by the total active contracts to get the average retention rate per cohort"
  }

  }

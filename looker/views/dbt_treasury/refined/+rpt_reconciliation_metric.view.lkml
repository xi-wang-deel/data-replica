include: "/looker/views/dbt_treasury/base/rpt_reconciliation_metric.view.lkml"

view: +rpt_reconciliation_metric {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-02-28
## Updated date: 2024-02-28

##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{

#}

##################
#---DIMENSIONS---#
##################

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: is_last_day_of_month {
    type: yesno
    description: "boolean to filter only last day of month"
    sql: EXTRACT(day from dateadd(day, 1, ${ref_raw})) = 1;;
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: reconciliation_percentage {
    type:  sum
    value_format_name: percent_2
    description: "percentage of reconciled transactions (total reconciliations / total transactions)"
    sql: ${reconciliation_percentage_};;
  }
  measure: false_positive_percentage {
    type:  sum
    value_format_name: percent_2
    description: "percentage of false positives. False positives are transactions that are reconciled with errors (wrong or missing data)."
    sql: ${false_positive_percentage_};;
  }
  measure: balance_percentage {
    type: sum
    value_format_name: percent_2
    description: "Percentage of 'ok balances' / total balances.
    'Ok balances' are balances with (closing balance - opening balance) - (sum incoming transactions - sum outgoing transactions) < 1"
    sql: ${balance_percentage_};;
  }
  measure: north_star {
    type: sum
    value_format_name: percent_2
    description: "This is a composite: reconciliation_percentage * false_positive_percentage * balance_percentage"
    sql: ${north_star_};;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}
  }

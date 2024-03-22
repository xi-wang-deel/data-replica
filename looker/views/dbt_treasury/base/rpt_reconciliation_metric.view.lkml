view: rpt_reconciliation_metric {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_treasury.rpt_reconciliation_metric
    -- if prod -- analytics.dbt_treasury.rpt_reconciliation_metric
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:02/29/24;;
## Updated date:02/29/24;;
## Description:'This reporting model captures four metrics which assesses our ability to reconcile financial transactions correctly over time.';;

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

  dimension: reconciliation_percentage_ {
    type: number
    hidden: yes
    sql: ${TABLE}.reconciliation_percentage ;;
    description: "percentage of reconciled transactions (total reconciliations / total transactions)"
  }

  dimension: false_positive_percentage_ {
    type: number
    hidden: yes
    sql: ${TABLE}.false_positive_percentage ;;
    description: "percentage of false positives. False positives are transactions that are reconciled with errors (wrong or missing data)."
  }

  dimension: balance_percentage_ {
    type: number
    hidden: yes
    sql: ${TABLE}.balance_percentage ;;
    description: "Percentage of 'ok balances' / total balances.
'Ok balances' are balances with (closing balance - opening balance) - (sum incoming transactions - sum outgoing transactions) < 1"
  }

  dimension: north_star_ {
    hidden: yes
    type: number
    sql: ${TABLE}.north_star ;;
    description: "This is a composite: reconciliation_percentage * false_positive_percentage * balance_percentage"
  }

  dimension_group: ref {
    type: time
    timeframes: [
      raw,
      date,
      day_of_month,
      day_of_week
    ]
    sql: ${TABLE}.date ;;
    description: "This model snapshots the above fields each day. This date filter will be the date of the snapshot. 1 record per day."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}

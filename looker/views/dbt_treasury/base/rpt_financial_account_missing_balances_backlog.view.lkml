view: rpt_financial_account_missing_balances_backlog {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_treasury.rpt_financial_account_missing_balances_backlog
   -- if prod -- analytics.dbt_treasury.rpt_financial_account_missing_balances_backlog
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:05/16/24;;
## Updated date:05/16/24;;
## Description:'Table to calculate the amount of missing balance for each day of the month';;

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

  dimension: missing_balance_backlog_id {
    type: string
    sql: ${TABLE}.missing_balance_backlog_id ;;
    description: "PK"
  }

  dimension: financial_account_id {
    type: number
    sql: ${TABLE}.financial_account_id ;;
    description: "Unique identifier of each TMS financial account"
  }

  dimension: balance_id {
    type: number
    sql: ${TABLE}.balance_id ;;
    description: "Unique treasury balance identifier for each balance record"
  }

  dimension: balance_creation_status {
    type: string
    sql: ${TABLE}.balance_creation_status ;;
    description: "describes when balance was added relative to the actual date of occurrence"
  }

  dimension: balance_creation_status_agg {
    type: string
    sql: ${TABLE}.balance_creation_status_agg ;;
    description: "describes when balance was added relative to the actual date of occurrence"
  }

  dimension: is_eom {
    type: yesno
    sql: ${TABLE}.is_eom ;;
    description: "boolean, is ref_date end-of-month"
  }

  dimension_group: ref {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.ref_date ;;
    description: "Reference date for how many missing balances existed in the date."
  }

  dimension_group: balance_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.balance_at ;;
    description: "Balance at date. It will autocomplete for missing balances     "
  }

  dimension_group: balance_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.balance_created_at ;;
    description: "Date the balance was created.            "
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

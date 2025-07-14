view: liquidity_eom_snapshot_lock {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.liquidity_eom_snapshot_lock
   -- if prod -- analytics.treasury.liquidity_eom_snapshot_lock
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:07/08/25;;
## Updated date:07/08/25;;
## Description:Table storing eom snapshot lock for liquidity;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "PK - Row number from the spreadsheet."
  }

  dimension: month {
    type: date
    sql: ${TABLE}.month ;;
    description: "Month that will be locked."
  }

  dimension: snapshot_lock_date {
    type: date
    sql: ${TABLE}.snapshot_lock_date ;;
    description: "Snapshot date to lock"
  }

  dimension_group: saved {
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
    sql: ${TABLE}.saved_at ;;
    description: "Time at which the row was ingested."
  }

#}

}

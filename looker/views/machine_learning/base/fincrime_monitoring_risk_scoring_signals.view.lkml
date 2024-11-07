view: fincrime_monitoring_risk_scoring_signals {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_machine_learning.fincrime_monitoring_risk_scoring_signals
  -- if prod -- analytics.dbt_machine_learning.fincrime_monitoring_risk_scoring_signals
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'' ;;
## Created date:;;
## Updated date:;;
## Description:' '.;;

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

  dimension: created_at {
    type: string
    sql: ${TABLE}.created_at ;;
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}.is_active ;;
  }

  dimension: logical_group {
    type: string
    sql: ${TABLE}.logical_group ;;
  }

  dimension: monitoring_key {
    type: string
    sql: ${TABLE}.monitoring_key ;;
  }

  dimension: rule {
    type: string
    sql: ${TABLE}.rule ;;
  }

  dimension: rule_id {
    type: number
    sql: ${TABLE}.rule_id ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
  }

  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.updated_at ;;
  }

  dimension: variable_name {
    type: string
    sql: ${TABLE}.variable_name ;;
  }

#}

##################
#---MEASURES  ---#
##################

  measure: count {
    type: count
    drill_fields: [variable_name]
  }
}

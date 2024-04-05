view: misclassification_signals {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_shield.misclassification_signals
    -- if prod -- analytics.dbt_deel_shield.misclassification_signals
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:12/22/23;;
## Updated date:12/22/23;;
## Description:'Views of misclassification signals, which is stored at signal_id and contract level';;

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

  dimension: misclassification_signal_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.misclassification_signal_id ;;
    description: "PK of the table"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID that the signal is related to"
  }

  dimension: signal_data_point {
    type: string
    sql: ${TABLE}.signal_data_point ;;
    description: ""
  }

  dimension: signal_status {
    type: string
    sql: ${TABLE}.signal_status ;;
    description: ""
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp of when signal was created"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp of when signal was updated"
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

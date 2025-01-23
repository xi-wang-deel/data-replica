view: fact_eor_sow_start_date_changes {
  sql_table_name:
   -- if dev -- dev_analytics.eor.fact_eor_sow_start_date_changes
   -- if prod -- analytics.eor.fact_eor_sow_start_date_changes
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:09/20/24;;
## Updated date:09/20/24;;
## Description:'This table contains all start date pushes to EOR contracts';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique identifier of the start date change event"
  }

  dimension: eor_sow_id {
    type: number
    sql: ${TABLE}.eor_sow_id ;;
    description: "SOW ID of the SOW in which the start date was changed"
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}.eor_contract_id ;;
    description: "EOR Contract ID of contract whose start date was changed"
  }

  dimension: start_date_change_reason {
    type: string
    sql: ${TABLE}.start_date_change_reason ;;
    description: "Reason that start date was changed. Does not include amendments requested by the client"
  }

  dimension_group: start_date_pushed_at {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.start_date_pushed_at ;;
    description: "When start date was changed (Or, when snapshot was taken that late_start_date changed)"
  }

  dimension_group: previous_start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.previous_start_date ;;
    description: "Previous start date before change. If null, then the start date is unknown."
  }

  dimension_group: new_start_date {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter
    ]
    sql: ${TABLE}.new_start_date ;;
    description: "New start date after change"
  }

#}

}
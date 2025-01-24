view: dim_deel_engage_journey_repetitions {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_journey_repetitions
   -- if prod -- analytics.engage.dim_deel_engage_journey_repetitions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:12/08/24;;
## Updated date:12/08/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: journey_repetition_id {
    primary_key: yes
    type: number
    sql: ${TABLE}.journey_repetition_id ;;
    description: "Unique identifier for the journey repetition"
  }

  dimension: journey_id {
    type: string
    sql: ${TABLE}.journey_id ;;
    description: "ID of the journey associated with this repetition"
  }

  dimension: journey_repetition_schedule_id {
    type: number
    sql: ${TABLE}.journey_repetition_schedule_id ;;
    description: "ID of the schedule governing this journey repetition"
  }

  dimension_group: starts_at {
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
    sql: ${TABLE}.starts_at ;;
    description: "Timestamp when the journey repetition starts"
  }

  dimension_group: ends_at {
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
    sql: ${TABLE}.ends_at ;;
    description: "Timestamp when the journey repetition ends"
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
    description: "Timestamp when the journey repetition was created"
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
    description: "Timestamp when the journey repetition was last updated"
  }

  dimension_group: _fivetran_synced {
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
    sql: ${TABLE}._fivetran_synced ;;
    description: ""
  }

##################
#---MEASURES---#
##################

  measure: count_journey_repetition_id {
    type: count_distinct
    sql: ${TABLE}.journey_repetition_id ;;
    description: "count unique identifier for the journey repetition"
  }

#}

}

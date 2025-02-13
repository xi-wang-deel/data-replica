view: fact_mobility_notes {
  sql_table_name:
   -- if dev -- dev_analytics.mobility.fact_mobility_notes
   -- if prod -- analytics.mobility.fact_mobility_notes
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:02/13/25;;
## Updated date:02/13/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: note_id {
    type: string
    sql: ${TABLE}.note_id ;;
    description: "unique id for the record"
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "unique id for the notes process"
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "id for the person who created the note"
  }

  dimension: external_profile_id {
    type: string
    sql: ${TABLE}.external_profile_id ;;
    description: "external id for the person who created the note"
  }

  dimension: message {
    type: string
    sql: ${TABLE}.message ;;
    description: "content shown in the process note"
  }

  dimension: note_type {
    type: string
    sql: ${TABLE}.note_type ;;
    description: "type of message in the note"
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
    description: "timestamp of record creation"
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
    description: "timestamp of record last update"
  }

#}

}

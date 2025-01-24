view: fact_legal_entity_calendar_events {
  sql_table_name:
   -- if dev -- dev_analytics.platform.fact_legal_entity_calendar_events
   -- if prod -- analytics.platform.fact_legal_entity_calendar_events
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'luiz.brito' ;;
## Created date:11/05/24;;
## Updated date:11/05/24;;
## Description:'View stores all uploaded calendar events. Each row represents an event.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: legal_entity_event_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.legal_entity_event_id ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: legal_entity_id {
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "Legal entity id of the profile"
  }

  dimension: event_type {
    type: string
    sql: ${TABLE}.event_type ;;
    description: "Event type associated with legal entity. Currently only `compliance`."
  }

  dimension: event_status {
    type: string
    sql: ${TABLE}.event_status ;;
    description: "Event status associated with legal entity. Currently only `pending`."
  }

  dimension: event_icon {
    type: string
    sql: ${TABLE}.event_icon ;;
    description: "Event status associated with legal entity. Currently only `calendar`."
  }

  dimension: event_title {
    type: string
    sql: ${TABLE}.event_title ;;
    description: "Event title associated with legal entity."
  }

  dimension: event_description {
    type: string
    sql: ${TABLE}.event_description ;;
    description: "Event description associated with legal entity."
  }

  dimension: responsibility {
    type: string
    sql: ${TABLE}.responsibility ;;
    description: "Responsible for calendar event. Can be 'deel' or null"
  }

  dimension_group: event_start_date {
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
    sql: ${TABLE}.event_start_date ;;
    description: "Start date of the event associated with legal entity."
  }

  dimension_group: event_end_date {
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
    sql: ${TABLE}.event_end_date ;;
    description: "End date of the event associated with legal entity."
  }

  dimension_group: event_created_at {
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
    sql: ${TABLE}.event_created_at ;;
    description: "The timestamp when the row was created."
  }

  dimension_group: event_updated_at {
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
    sql: ${TABLE}.event_updated_at ;;
    description: "The timestamp when the row was updated."
  }

#}

#################
#--- MEASURES---#
#################

#{
  measure: count_distinct_legal_entity_events {
    type: count_distinct
    sql: ${legal_entity_event_id} ;;
    description: "The number of distinct legal entity events"
    value_format_name: decimal_0
  }
}

#}

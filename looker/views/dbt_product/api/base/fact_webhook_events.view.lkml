view: fact_webhook_events {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_api.fact_webhook_events
   -- if prod -- analytics.dbt_deel_api.fact_webhook_events
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:04/18/24;;
## Updated date:04/18/24;;
## Description:'';;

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

  dimension: event_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.event_id ;;
    description: "ID of the webhook event."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: event_name {
    type: string
    sql: ${TABLE}.event_name ;;
    description: "Name of the webhook event. e.g. `contract.created`, `contract.amended`, `timesheet.created` etc. For more info [here](https://developer.deel.com/docs/events)."
  }

  dimension: event_module_label {
    type: string
    sql: ${TABLE}.event_module_label ;;
    description: "Display name the webhook module in Deel UI."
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

  dimension_group: dbt_processed_at {
    type: time
    hidden: yes
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.dbt_processed_at ;;
    description: "Timestamp when the row was processed by dbt."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_events {
    type: count_distinct
    sql: ${event_id} ;;
    description: "count number of events"
    drill_fields: [detail*]
  }

#}

}

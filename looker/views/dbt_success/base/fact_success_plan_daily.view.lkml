view: fact_success_plan_daily {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_success.fact_success_plan_daily
   -- if prod -- analytics.dbt_success.fact_success_plan_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MONIKA_PAVLOVA' ;;
## Created date:08/23/24;;
## Updated date:08/23/24;;
## Description:'This view is utilized to track gainsight success plan activity by day. For each succes plan in Gainsight, we present a record for each day between the creation and close date.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Primary Key"
  }

  dimension: success_plan_id {
    type: string
    sql: ${TABLE}.success_plan_id ;;
    description: "GS unique ID for the success plan"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The Deel organization ID extracted from the GS company"
  }

  dimension: entity_id {
    type: string
    sql: ${TABLE}.entity_id ;;
    description: "Entity number - this is sourced from the gainsight field: vitaly_entity_id_gc"
  }

  dimension: sf_owner_id {
    type: string
    sql: ${TABLE}.sf_owner_id ;;
    description: "Salesforce user ID associated with the GS User"
  }

  dimension: success_plan_type {
    type: string
    sql: ${TABLE}.success_plan_type ;;
    description: "Name of the picklist object"
  }

  dimension: owner_email {
    type: string
    sql: ${TABLE}.owner_email ;;
    description: "Gainsight user email of the success plan owner."
  }

  dimension: is_created {
    type: yesno
    sql: ${TABLE}.is_created ;;
    description: "Returns TRUE if the Success Plan was created on the current day"
  }

  dimension: is_open {
    type: yesno
    sql: ${TABLE}.is_open ;;
    description: "Returns TRUE if the Success Plan not closed on the current day"
  }

  dimension: is_due {
    type: yesno
    sql: ${TABLE}.is_due ;;
    description: "Returns TRUE if the Success Plan was due on the current day"
  }

  dimension: is_overdue {
    type: yesno
    sql: ${TABLE}.is_overdue ;;
    description: "Returns TRUE if the Success Plan was past its due date on the current day"
  }

  dimension: is_cancelled {
    type: yesno
    sql: ${TABLE}.is_cancelled ;;
    description: "Returns TRUE if the Success Plan has a status of 'Cancelled'"
  }

  dimension: is_closed {
    type: yesno
    sql: ${TABLE}.is_closed ;;
    description: "Returns TRUE if the Success Plan was closed on the current day or prior"
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: "Indicates if it's the last day of the month or the current date."
  }

  dimension: date {
    type: date
    sql: ${TABLE}.date ;;
    description: "The date value."
  }

  dimension: due_date {
    type: date
    sql: ${TABLE}.due_date ;;
    description: "The due date of a success plan"
  }

  dimension: created_date {
    type: date
    sql: ${TABLE}.created_date ;;
    description: "Creation date of the success plan"
  }

  dimension: closed_date {
    type: date
    sql: ${TABLE}.closed_date ;;
    description: "Date when success plan was closed"
  }

  dimension: cancelled_date {
    type: date
    sql: ${TABLE}.cancelled_date ;;
    description: "Date that the success plan status was changed to Cancelled - this is created through an activity timeline triggered on the status change for a given SP. Please note we backfill some data using the closed_date, this is due to the cancellation event being created after Gainsight implementation."
  }

#}

}

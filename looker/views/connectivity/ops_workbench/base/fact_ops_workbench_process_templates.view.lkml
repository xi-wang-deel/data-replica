view: fact_ops_workbench_process_templates {
  sql_table_name:
   -- if dev -- dev_analytics.ops_workbench.fact_ops_workbench_process_templates
   -- if prod -- analytics.ops_workbench.fact_ops_workbench_process_templates
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:10/21/24;;
## Updated date:10/21/24;;
## Description:'View that stores Workbench templates and processes attributed to each template';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: process_template_id {
    type: string
    sql: ${TABLE}.process_template_id ;;
    description: "Reference to the ProcessTemplate"
  }

  dimension: process_id {
    type: string
    sql: ${TABLE}.process_id ;;
    description: "fk of table - process_id"
  }

  dimension: ops_team_id {
    type: string
    sql: ${TABLE}.ops_team_id ;;
    description: "The ID of the Ops team."
  }

  dimension: ops_owner_user_id {
    type: string
    sql: ${TABLE}.ops_owner_user_id ;;
    description: "The user that owns the process"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The Organization which owns this Process"
  }

  dimension: worker_hris_profile_id {
    type: string
    sql: ${TABLE}.worker_hris_profile_id ;;
    description: "The Worker profile associated to this Process"
  }

  dimension: process_template_name {
    type: string
    sql: ${TABLE}.process_template_name ;;
    description: "Process template name."
  }

  dimension: template_internal_description {
    type: string
    sql: ${TABLE}.template_internal_description ;;
    description: "Process template internal description."
  }

  dimension: process_name {
    type: string
    sql: ${TABLE}.process_name ;;
    description: "Process name"
  }

  dimension: process_status {
    type: string
    sql: ${TABLE}.process_status ;;
    description: "The status of the process. Can be `not_started`, `in_progress`, `closed` or `completed`."
  }

  dimension: process_internal_description {
    type: string
    sql: ${TABLE}.process_internal_description ;;
    description: "Process internal description"
  }

  dimension: process_country {
    type: string
    sql: ${TABLE}.process_country ;;
    description: "Country code of the process."
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}.team_name ;;
    description: "The name of the team associated with the process template."
  }

  dimension: is_template_used {
    type: yesno
    sql: ${TABLE}.is_template_used ;;
    description: "Flags whether the process template is used a process."
  }

  dimension_group: process_started_at {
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
    sql: ${TABLE}.process_started_at ;;
    description: "Timestamp when the process started"
  }

  dimension_group: process_estimated_due_at {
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
    sql: ${TABLE}.process_estimated_due_at ;;
    description: "Estimated due date for the process"
  }

  dimension_group: process_created_at {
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
    sql: ${TABLE}.process_created_at ;;
    description: "Timestamp from when the Process was created."
  }

  dimension_group: process_updated_at {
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
    sql: ${TABLE}.process_updated_at ;;
    description: "Timestamp from the last time the Process was updated"
  }

  dimension_group: process_template_created_at {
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
    sql: ${TABLE}.process_template_created_at ;;
    description: "Timestamp when the process template was created."
  }

  dimension_group: process_template_updated_at {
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
    sql: ${TABLE}.process_template_updated_at ;;
    description: "Timestamp when the process template was last updated."
  }

#}

#}

#################
#--- MEASURES---#
#################

#{
  measure: count_distinct_templates {
    type: count_distinct
    sql: ${process_template_id} ;;
    description: "The number of distinct templates"
    value_format_name: decimal_0
  }
  }
#}

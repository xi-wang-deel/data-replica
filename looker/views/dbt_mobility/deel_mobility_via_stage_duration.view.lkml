view: deel_mobility_via_stage_duration {
    sql_table_name:
    -- if dev -- dev_analytics.dbt_mobility.deel_mobility_via_stage_duration
    -- if prod -- analytics.dbt_mobility.deel_mobility_via_stage_duration
    ;;
  drill_fields: [id]

######## DIMENSIONS ###################################
  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension: id {
    type: string
    sql: ${TABLE}."ID" ;;
    link: {
      label: "Internal Website Link"
      url: "https://admin.deel.network/mobility/visa-immigration-assessments/{{ value }}"
    }
    label: "VIA ID"
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: hours_to_process {
    type: number
    sql: ${TABLE}."HOURS_TO_PROCESS" ;;
    label: "Stage Hours to Process"
    description: "Number of hours to finish the stage"
  }

  dimension: is_last_stage {
    type: yesno
    sql: ${TABLE}."IS_LAST_STAGE" ;;
    label: "Is VIA Last Stage"
  }

######## MEASURES ###################################

  measure: count {
    type: count
    drill_fields: [via_drill_set*]
  }

  measure: avg_hours_to_process {
    type: average
    sql: ${hours_to_process} ;;
    value_format_name: "decimal_2"
    drill_fields: [via_drill_set*]
  }

######## SETS ###################################

  set: via_drill_set {
    fields: [id, status, hours_to_process,is_last_stage]
  }
}

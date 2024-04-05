view: deel_mobility_wav_stage_duration {
    sql_table_name:
        -- if dev -- dev_analytics.dbt_mobility.deel_mobility_wav_stage_duration
        -- if prod -- analytics.dbt_mobility.deel_mobility_wav_stage_duration
    ;;

########### DIMENSIONS ###################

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
      url: "https://admin.deel.network/mobility/work-authorization-verifications/{{ value }}"
    }
    label: "WAV ID"
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: is_last_stage {
    type: yesno
    sql: ${TABLE}."IS_LAST_STAGE" ;;
    description: "Is it the last stage the WAV is currently on"
  }

  dimension: hours_to_process {
    type: number
    sql: ${TABLE}."HOURS_TO_PROCESS" ;;
    drill_fields: [wav_stage_duration_set*]
  }


########### MEASURES ###################

  measure: count {
    type: count
    drill_fields: [wav_stage_duration_set*]
  }

  measure: avg_hours_to_process {
    description: "Average hours to process WAV case by status"
    type: average
    value_format_name: "decimal_2"
    sql: ${hours_to_process} ;;
  }

########### SETS ###################

 set: wav_stage_duration_set {
   fields: [id, status, hours_to_process, is_last_stage]
 }
}

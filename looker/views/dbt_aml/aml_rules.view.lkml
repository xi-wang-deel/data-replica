view: aml_rules {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_aml.aml_rules
    -- if prod -- analytics.dbt_aml.aml_rules
    ;;

  dimension_group: created {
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: metadata {
    type: string
    sql: ${TABLE}."METADATA" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: rule_id {
    type: number
    sql: ${TABLE}."RULE_ID" ;;
  }

  dimension: rule_id_score {
    type: number
    sql: case
          when ${rule_id} in (8, 9, 10, 11, 13) then 3  -- extreme countries
          when ${rule_id} in (18, 19, 20, 21, 24) then 3 -- high transaction volumes / amounts
          else 1
        end
    ;;
  }

  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      created_time,
      rule_id,
      profile_id,
      metadata
    ]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: total_aml_score {
    type: sum
    sql: ${rule_id_score} ;;
    drill_fields: [detail*]
  }

  measure: all_aml_rules_triggered {
    type: list
    list_field: rule_id
    drill_fields: [detail*]
  }
}

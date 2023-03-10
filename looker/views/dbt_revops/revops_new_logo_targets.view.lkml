view: revops_new_logo_targets {
  sql_table_name: "DBT_REVOPS"."REVOPS_NEW_LOGO_TARGETS"
    ;;

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: segment {
    type: string
    sql: ${TABLE}."SEGMENT" ;;
  }

  dimension: sub_region {
    type: string
    sql: ${TABLE}."SUB_REGION" ;;
  }

  dimension_group: target {
    type: time
    timeframes: [
      month
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TARGET_MONTH" ;;
  }

  dimension: target_per_ae {
    type: number
    sql: ${TABLE}."TARGET_PER_AE" ;;
  }

  dimension: target_per_org {
    type: number
    sql: ${TABLE}."TARGET_PER_ORG" ;;
  }

  measure: min_target_per_ae {
    type: min
    sql: ${TABLE}."TARGET_PER_AE" ;;
  }

  measure: min_target_per_org {
    type: min
    sql: ${TABLE}."TARGET_PER_ORG" ;;
  }


  dimension: tier {
    type: string
    sql: ${TABLE}."TIER" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}

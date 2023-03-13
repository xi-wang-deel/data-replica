view: fincrime_duplicate_profiles {
  sql_table_name: "DBT_MACHINE_LEARNING"."FINCRIME_DUPLICATE_PROFILES"
    ;;

  dimension: criteria {
    type: string
    sql: ${TABLE}."CRITERIA" ;;
  }

  dimension: date_difference_hours {
    type: number
    sql: ${TABLE}."DATE_DIFFERENCE_HOURS" ;;
  }

  dimension: duplicate_id {
    type: number
    sql: ${TABLE}."DUPLICATE_ID" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: similarity_percentage {
    type: number
    sql: ${TABLE}."SIMILARITY_PERCENTAGE" ;;
  }

  dimension: similarity_significance {
    type: number
    sql: ${TABLE}."SIMILARITY_SIGNIFICANCE" ;;
  }

  dimension: is_either_deel {
    type: string
    sql: ${TABLE}."IS_EITHER_DEELER" ;;
  }

  dimension: is_either_blocked {
    type: string
    sql: ${TABLE}."IS_EITHER_BLOCKED" ;;
  }

  dimension: are_both_verified {
    type: string
    sql: ${TABLE}."ARE_BOTH_VERIFIED" ;;
  }

  dimension: is_same_user {
    type: string
    sql: ${TABLE}."IS_SAME_USER" ;;
  }

  dimension: profile_id_count {
    type: number
    sql: ${TABLE}."PROFILE_ID_COUNT" ;;
  }

  dimension: duplicate_id_count{
    type: number
    sql: ${TABLE}."DUPLICATE_ID_COUNT" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  filter: profile_id_either {
    type: number
    sql: {% condition %} ${profile_id} {% endcondition %} OR {% condition %} ${duplicate_id} {% endcondition %} ;;
  }

  filter: profile_id_count_either {
    type: number
    sql: {% condition %} ${profile_id_count} {% endcondition %} OR {% condition %} ${duplicate_id_count} {% endcondition %} ;;
  }
}

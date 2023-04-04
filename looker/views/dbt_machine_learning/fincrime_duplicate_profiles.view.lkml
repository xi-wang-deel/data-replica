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
    link: {
      label: "Admin"
      url: "https://admin.deel.network/organizations/{{ value }}/overview"
    }
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
    link: {
      label: "Admin"
      url: "https://admin.deel.network/organizations/{{ value }}/overview"
    }
  }

  dimension: similarity_percentage {
    type: number
    sql: ${TABLE}."SIMILARITY_PERCENTAGE" ;;
  }

  dimension: similarity_significance {
    type: number
    sql: ${TABLE}."SIMILARITY_SIGNIFICANCE" ;;
  }

  dimension: is_same_user {
    type: yesno
    sql: ${TABLE}."IS_SAME_USER" ;;
  }

  dimension: is_profile_id_deeler {
    type: string
    sql: ${TABLE}."IS_PROFILE_ID_DEELER" ;;
  }

  dimension: is_duplicate_id_deeler {
    type: string
    sql: ${TABLE}."IS_DUPLICATE_ID_DEELER" ;;
  }

  dimension: is_profile_id_blocked {
    type: string
    sql: ${TABLE}."IS_PROFILE_ID_BLOCKED" ;;
  }

  dimension: is_duplicate_id_blocked {
    type: string
    sql: ${TABLE}."IS_DUPLICATE_ID_BLOCKED" ;;
  }

  dimension: is_profile_id_verified {
    type: string
    sql: ${TABLE}."IS_PROFILE_ID_VERIFIED" ;;
  }

  dimension: is_duplicate_id_verified {
    type: string
    sql: ${TABLE}."IS_DUPLICATE_ID_VERIFIED" ;;
  }

  dimension: profile_id_has_active_contract {
    type: string
    sql: ${TABLE}."PROFILE_ID_HAS_ACTIVE_CONTRACT" ;;
  }

  dimension: duplicate_id_has_active_contract {
    type: string
    sql: ${TABLE}."DUPLICATE_ID_HAS_ACTIVE_CONTRACT" ;;
  }

  dimension: profile_id_count {
    type: number
    sql: ${TABLE}."PROFILE_ID_COUNT" ;;
  }

  dimension: duplicate_id_count{
    type: number
    sql: ${TABLE}."DUPLICATE_ID_COUNT" ;;
  }

  filter: is_either_blocked {
    type: yesno
    sql: {% condition %} ${is_profile_id_blocked} {% endcondition %} or {% condition %} ${is_duplicate_id_blocked} {% endcondition %} ;;
  }

  filter: is_either_deeler {
    type: yesno
    sql: {% condition %} ${is_profile_id_deeler} {% endcondition %} or {% condition %} ${is_duplicate_id_deeler} {% endcondition %} ;;
  }

  filter: are_both_verified {
    type: yesno
    sql: {% condition %} ${is_profile_id_verified} {% endcondition %} and {% condition %} ${is_duplicate_id_verified} {% endcondition %} ;;
  }

  filter: either_active_contract{
    type: yesno
    sql: {% condition %} ${profile_id_has_active_contract} {% endcondition %} or {% condition %} ${duplicate_id_has_active_contract} {% endcondition %} ;;
  }

  # filter: profile_id_either {
  #   type: number
  #   sql: {% condition %} ${profile_id} {% endcondition %} OR {% condition %} ${duplicate_id} {% endcondition %} ;;
  # }

  # filter: profile_id_count_either {
  #   type: number
  #   sql: {% condition %} ${profile_id_count} {% endcondition %} OR {% condition %} ${duplicate_id_count} {% endcondition %} ;;
  # }
}

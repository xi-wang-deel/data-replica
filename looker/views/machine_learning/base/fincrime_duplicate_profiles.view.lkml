view: fincrime_duplicate_profiles {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_machine_learning.fincrime_duplicate_profiles
  -- if prod -- analytics.dbt_machine_learning.fincrime_duplicate_profiles
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'' ;;
## Created date:;;
## Updated date:;;
## Description:' '.;;

#}


##################
#------SETS------#
##################

#{



#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: criteria {
    type: string
    sql: ${TABLE}.criteria ;;
  }

  dimension: date_difference_hours {
    type: number
    sql: ${TABLE}.date_difference_hours ;;
  }

  dimension: duplicate_id {
    type: number
    sql: ${TABLE}.duplicate_id ;;
    link: {
      label: "Admin"
      url: "https://admin.deel.network/users/{{ value }}/profile"
    }
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    link: {
      label: "Admin"
      url: "https://admin.deel.network/users/{{ value }}/profile"
    }
  }

  dimension: similarity_percentage {
    type: number
    sql: ${TABLE}.similarity_percentage ;;
  }

  dimension: similarity_significance {
    type: number
    sql: ${TABLE}.similarity_significance ;;
  }

  dimension: is_same_user {
    type: yesno
    sql: ${TABLE}.is_same_user ;;
  }

  dimension: is_profile_id_deeler {
    type: string
    sql: ${TABLE}.is_profile_id_deeler ;;
  }

  dimension: is_duplicate_id_deeler {
    type: string
    sql: ${TABLE}.is_duplicate_id_deeler ;;
  }

  dimension: is_profile_id_blocked {
    type: string
    sql: ${TABLE}.is_profile_id_blocked ;;
  }

  dimension: is_duplicate_id_blocked {
    type: string
    sql: ${TABLE}.is_duplicate_id_blocked ;;
  }

  dimension: is_profile_id_verified {
    type: string
    sql: ${TABLE}.is_profile_id_verified ;;
  }

  dimension: is_duplicate_id_verified {
    type: string
    sql: ${TABLE}.is_duplicate_id_verified ;;
  }

  dimension: profile_id_has_active_contract {
    type: string
    sql: ${TABLE}.profile_id_has_active_contract ;;
  }

  dimension: duplicate_id_has_active_contract {
    type: string
    sql: ${TABLE}.duplicate_id_has_active_contract ;;
  }

  dimension: profile_id_count {
    type: number
    sql: ${TABLE}.profile_id_count ;;
  }

  dimension: duplicate_id_count {
    type: number
    sql: ${TABLE}.duplicate_id_count ;;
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

   #}
}

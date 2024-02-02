include: "/looker/views/dbt_contracts/contract_terminations.view.lkml"

view: +contract_terminations {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER DIEZ' ;;
## Created date:31/01/23;;
## Description:'The derived view file for termination letters';;

#}


##################
#---PARAMETERS---#
##################

#{
  dimension: termination_letter_id {
    type: number
    sql: ${TABLE}.termination_letter_id ;;
  }

  dimension: termination_letter_file_id {
    type: number
    sql: ${TABLE}.termination_letter_file_id ;;
  }

  dimension: cancel_signature_reason {
    type: string
    sql: ${TABLE}.cancel_signature_reason ;;
    description: "reason for cancelling the signature of the termination letter"
  }

  dimension: signature_requirement_type {
    type: string
    sql: ${TABLE}.signature_requirement_type ;;
    description: "what type of signature is required from this termination letter"
  }

  dimension: is_termination_letter_signed {
    type: yesno
    sql: ${TABLE}.is_termination_letter_signed ;;
    description: "If the termination letter has been signed by both parties or does not need a signature"
  }

  dimension_group: termination_letter_client_signed {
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
    sql: ${TABLE}.termination_letter_client_signed_at ;;
  }

  dimension_group: termination_letter_worker_signed_at {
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
    sql: ${TABLE}.termination_letter_worker_signed_at ;;
  }

  dimension_group: termination_letter_signed_at {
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
    sql: ${TABLE}.termination_letter_signed_at ;;
    description: "timestamp for both parties signing the termination letter"
  }

  dimension_group: termination_letter_created_at {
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
    sql: ${TABLE}.termination_letter_created_at ;;
  }

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [termination_letter_id
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: hours_to_sign_termination_letter {
    type: number
    sql: datediff('hour', ${termination_letter_created_at_raw}, ${termination_letter_signed_at_raw}) ;;
    description: "Number of hours it takes both parties to sign the termination letter when needed"
  }

#}

#################
#--- MEASURES ---#
#################

#{
  measure: number_termination_letters {
    type: count_distinct
    sql: ${termination_letter_id} ;;
    drill_fields: [detail*]
  }

  measure: number_signed_termination_letters {
    type: count_distinct
    sql: case when ${is_termination_letter_signed} then ${termination_letter_id} end ;;
    drill_fields: [detail*]
    description: "Out of all the termination letters, how many have been signed, or did not have the obligation to be signed"
  }


  measure: avg_hours_to_sign_termination_letter {
    type: average
    sql: ${hours_to_sign_termination_letter} ;;
    drill_fields: [detail*]
    description: "Average number of hours it takes both parties to sign the termination letter when needed"
    value_format_name: decimal_0
  }

  measure: number_terminations_with_termination_letter {
    type: count_distinct
    sql: case when ${termination_letter_id} is not null then ${contract_termination_id} end ;;
    drill_fields: [detail*]
  }

  measure: number_terminations {
    type: count_distinct
    sql: ${contract_termination_id} ;;
    drill_fields: [detail*]
  }

  measure: pctg_terminations_with_termination_letter {
    type: number
    sql: ${number_terminations_with_termination_letter} / ${number_terminations};;
    drill_fields: [detail*]
    value_format_name: percent_2
  }


#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}

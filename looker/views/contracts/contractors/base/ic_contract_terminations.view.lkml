view: ic_contract_terminations {
  sql_table_name:
   -- if dev -- dev_analytics.contracts.ic_contract_terminations
   -- if prod -- analytics.contracts.ic_contract_terminations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:12/02/24;;
## Updated date:12/02/24;;
## Description:'This model is to see the details of IC Contract Termination Flow';;

#}


############
#---SETS---#
############


#{

  set: detail {
    fields: [
      contract_termination_id,
      termination_reason_id,
      organization_id,
      contract_id,
      contract_type,
      termination_reason,
      termination_type,
      frequency,
      description,
      is_termination_letter_signed,
      completion_plain_date

    ]
  }


#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: contract_termination_id {
    type: number
    primary_key: yes
    group_label: "IC Contract Termination"
    sql: ${TABLE}.contract_termination_id ;;
    description: "Numerical ID for the table record"
  }

  dimension: termination_reason_id {
    type: number
    group_label: "IC Contract Termination"
    sql: ${TABLE}.termination_reason_id ;;
    description: "Id for the termination reason"
  }

  dimension: organization_id {
    type: number
    group_label: "IC Contract Termination"
    sql: ${TABLE}.organization_id ;;
    description: "Numberical ID of the organization"
  }

  dimension: initiated_by_profile_id {
    type: number
    group_label: "IC Contract Termination"
    sql: ${TABLE}.initiated_by_profile_id ;;
    description: "Profile ID of the user who started the termination"
  }

  dimension: contract_id {
    type: number
    group_label: "IC Contract Termination"
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract D from Deel platform"
  }

  dimension: termination_letter_id {
    type: number
    group_label: "IC Contract Termination"
    sql: ${TABLE}.termination_letter_id ;;
    description: "id for the termination letter"
  }

  dimension: termination_letter_file_id {
    type: number
    group_label: "IC Contract Termination"
    sql: ${TABLE}.termination_letter_file_id ;;
    description: "File ID for the termination letter"
  }

  dimension: termination_impact_id {
    type: number
    group_label: "IC Contract Termination"
    sql: ${TABLE}.termination_impact_id ;;
    description: "Id of the termination impact"
  }

  dimension: custom_termination_reason_id {
    type: number
    group_label: "IC Contract Termination"
    sql: ${TABLE}.custom_termination_reason_id ;;
    description: "unique id of the custom termination reason"
  }

  dimension: contract_type {
    type: string
    group_label: "IC Contract Termination"
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract (payg tasks, time based, etc.)"
  }

  dimension: contract_type_group {
    type: string
    group_label: "IC Contract Termination"
    sql: ${TABLE}.contract_type_group ;;
    description: "Shows the type of contract. There are 3 main contract types deel has;
    1. IC
    a. Pay as you go: pay_as_you_go_time_based, payg_tasks
    b. Fixed-term contract: ongoing_time_based
    c. Milestone: payg_milestones
    2. EOR: eor
    3. Direct Employee
    a. GP: global_payroll
    b. HRIS: hris_direct_employee
    4. PEO: peo"
  }

  dimension: termination_reason {
    type: string
    group_label: "IC Contract Termination"
    sql: ${TABLE}.termination_reason ;;
    description: "name of termination reason"
  }

  dimension: termination_type {
    type: string
    group_label: "IC Contract Termination"
    sql: ${TABLE}.termination_type ;;
    description: "type of termination reason (BOTH, CLIENT, CONTRACTOR)"
  }

  dimension: frequency {
    type: string
    group_label: "IC Contract Termination"
    sql: ${TABLE}.frequency ;;
    description: "frequency of termination reason (COMMON, MOST_COMMON, LESS_COMMON)"
  }

  dimension: initiated_by_side {
    type: string
    group_label: "IC Contract Termination"
    sql: ${TABLE}.initiated_by_side ;;
    description: "CONTRACTOR | CLIENT - side who initiate termination"
  }

  dimension: description {
    type: string
    group_label: "IC Contract Termination"
    sql: ${TABLE}.description ;;
    description: "Contract description"
  }

  dimension: cancel_signature_reason {
    type: string
    group_label: "IC Contract Termination"
    sql: ${TABLE}.cancel_signature_reason ;;
    description: "reason for cancelling the signature of the termination letter"
  }

  dimension: signature_requirement_type {
    type: string
    group_label: "IC Contract Termination"
    sql: ${TABLE}.signature_requirement_type ;;
    description: "what type of signature is required from this termination letter"
  }

  dimension: is_addressable {
    type: yesno
    group_label: "IC Contract Termination"
    sql: ${TABLE}.is_addressable ;;
    description: "True if the IC termination is addressable"
  }

  dimension: is_termination_letter_signed {
    type: yesno
    group_label: "IC Contract Termination"
    sql: ${TABLE}.is_termination_letter_signed ;;
    description: "If the termination letter has been signed by both parties or does not need a signature"
  }

  dimension: is_eligible_for_rehire {
    type: yesno
    group_label: "IC Contract Termination"
    sql: ${TABLE}.is_eligible_for_rehire ;;
    description: "Boolean indicating if the worker is eligible for being rehired"
  }

  dimension_group: completion_date {
    type: time
    group_label: "IC Contract Termination"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.completion_date ;;
    description: "Date that is expected to for the contract to be terminated"
  }

  dimension: completion_plain_date {
    type: date
    group_label: "IC Contract Termination"
    sql: ${TABLE}.completion_plain_date ;;
    description: "Completion date"
  }

  dimension: old_completion_plain_date {
    type: date
    group_label: "IC Contract Termination"
    sql: ${TABLE}.old_completion_plain_date ;;
    description: "Old expected termination date before there was an extension made to the termination."
  }

  dimension_group: created_at {
    type: time
    group_label: "IC Contract Termination"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "timestamp for the last time the record was created"
  }

  dimension_group: updated_at {
    type: time
    group_label: "IC Contract Termination"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "timestamp for the last time the record was updated"
  }

  dimension_group: termination_letter_client_signed_at {
    type: time
    group_label: "IC Contract Termination"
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
    description: "timestamp for the client signing the termination letter"
  }

  dimension_group: termination_letter_worker_signed_at {
    type: time
    group_label: "IC Contract Termination"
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
    description: "timestamp for the worker signing the termination letter"
  }

  dimension_group: termination_letter_signed_at {
    type: time
    group_label: "IC Contract Termination"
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
    group_label: "IC Contract Termination"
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
    description: "timestamp for the creation of the termination letter"
  }

  dimension_group: extended_at {
    type: time
    group_label: "IC Contract Termination"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.extended_at ;;
    description: "Timestamp when the contract termination date was extended."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_terminations {
    type: count_distinct
    sql: ${contract_termination_id} ;;
    description: "Count all terminations created"
    drill_fields: [detail*]
  }

#}


}

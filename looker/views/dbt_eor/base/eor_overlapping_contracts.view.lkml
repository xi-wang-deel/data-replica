view: eor_overlapping_contracts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.eor_overlapping_contracts
    -- if prod -- analytics.dbt_eor.eor_overlapping_contracts
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GISMERO' ;;
## Created date:02/28/24;;
## Updated date:02/28/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: employee_profile_id {
    type: number
    sql: ${TABLE}.employee_profile_id ;;
    description: "Employee Profile ID with overlapping contracts"
  }

  dimension: first_contract_id {
    type: number
    sql: ${TABLE}.first_contract_id ;;
    description: "Contract ID of the first occurring contract"
  }

  dimension: first_contract_oid {
    type: string
    sql: ${TABLE}.first_contract_oid ;;
    description: "Contract OID of the first occurring contract"
  }

  dimension: second_contract_id {
    type: number
    sql: ${TABLE}.second_contract_id ;;
    description: "Contract ID of the second occurring contract"
  }

  dimension: second_contract_oid {
    type: string
    sql: ${TABLE}.second_contract_oid ;;
    description: "Contract OID of the first occurring contract"
  }

  dimension: first_contract_country {
    type: string
    sql: ${TABLE}.first_contract_country ;;
    description: "Contract country of the first overlapping contract"
  }

  dimension: second_contract_country {
    type: string
    sql: ${TABLE}.second_contract_country ;;
    description: "Contract country of the second overlapping contract"
  }

  dimension: first_contract_hrx_owners {
    type: string
    sql: ${TABLE}.first_contract_hrx_owners ;;
    description: "HRX Country owners of the first contract country"
  }

  dimension: second_contract_hrx_owners {
    type: string
    sql: ${TABLE}.second_contract_hrx_owners ;;
    description: "HRX Country owners of the second contract country"
  }

  dimension: all_hrx_owners {
    type: string
    sql: ${TABLE}.second_contract_hrx_owners ;;
    description: "All HRX Country owners of both contracts consolidated"
  }

  dimension: first_contract_resolution_status {
    type: string
    sql: ${TABLE}.first_contract_resolution_status ;;
    description: "Exact status of the first contract when it became inactive."
  }

  dimension: second_contract_resolution_status {
    type: string
    sql: ${TABLE}.second_contract_resolution_status ;;
    description: "Exact status of the second contract when it became inactive."
  }

  dimension: days_to_resolution_via_termination {
    type: number
    sql: ${TABLE}.days_to_resolution_via_termination ;;
    description: "Number of days until resolution date specifically via termination. Resolution date is when the termination was requested.
    If this is negative, it means a termination was already requested before the overlap began."
  }

  dimension: days_to_resolution {
    type: number
    sql: ${TABLE}.days_to_resolution ;;
    description: "Number of days until resolution date. Resolution date is the earliest among when termination was requested, or when one contract became inactive.
    If this is negative, it means a termination was already requested before the overlap began."
  }

  dimension: is_resolved {
    type: yesno
    sql: ${TABLE}.is_resolved ;;
    description: "TRUE if the overlap has been resolved."
  }

  dimension: is_termination_in_progress_or_completed {
    type: yesno
    sql: ${TABLE}.is_termination_in_progress_or_completed ;;
    description: "TRUE if at least one of the contracts has an ongoing or completed termination."
  }

  dimension: is_true_overlap {
    type: yesno
    sql: ${TABLE}.is_true_overlap ;;
    description: "TRUE if the actual start and end dates of the contracts overlap.
    If FALSE, then the start and end dates don't overlap, but contracts were in-progress at the same time.
    This may happen when the second contract has been fully signed, and we are simply waiting for its start date to lapse."
  }

  dimension_group: resolved_at {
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
    sql: ${TABLE}.resolved_at ;;
    description: "Earliest time among when termination was requested, or when one contract became inactive."
  }

  dimension_group: first_contract_in_progress_at {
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
    sql: ${TABLE}.first_contract_in_progress_at ;;
    description: "First occurence of when the first contract became active"
  }

  dimension_group: second_contract_in_progress_at {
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
    sql: ${TABLE}.second_contract_in_progress_at ;;
    description: "First occurence of when the second contract became active"
  }

  dimension_group: first_contract_start_at {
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
    sql: ${TABLE}.first_contract_start_at ;;
    description: "Start date of the first contract"
  }

  dimension_group: second_contract_start_at {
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
    sql: ${TABLE}.second_contract_start_at ;;
    description: "Start date of the second contract"
  }

  dimension_group: first_contract_out_of_progress_at {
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
    sql: ${TABLE}.first_contract_out_of_progress_at ;;
    description: "Last occurrence of when the first contract became inactive"
  }

  dimension_group: second_contract_out_of_progress_at {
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
    sql: ${TABLE}.second_contract_out_of_progress_at ;;
    description: "Last occurrence of when the second contract became inactive"
  }

  dimension_group: soonest_termination_requested_at {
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
    sql: ${TABLE}.soonest_termination_requested_at ;;
    description: "Earliest ermination request date between the contracts"
  }

  dimension_group: soonest_contract_end_at {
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
    sql: ${TABLE}.soonest_contract_end_at ;;
    description: "Earliest end date between the contracts"
  }

  dimension_group: first_contract_termination_requested_at {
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
    sql: ${TABLE}.first_contract_termination_requested_at ;;
    description: "Timestamp when termination was requested for the first contract"
  }

  dimension_group: first_contract_end_at {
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
    sql: ${TABLE}.first_contract_end_at ;;
    description: "End date of first contract"
  }

  dimension_group: second_contract_termination_requested_at {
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
    sql: ${TABLE}.second_contract_termination_requested_at ;;
    description: "Timestamp when termination was requested for the second contract"
  }

  dimension_group: second_contract_end_at {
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
    sql: ${TABLE}.second_contract_end_at ;;
    description: "End date of second contract"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}

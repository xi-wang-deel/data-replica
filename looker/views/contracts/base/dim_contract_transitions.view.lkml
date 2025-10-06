view: dim_contract_transitions {
  sql_table_name:
   -- if dev -- dev_analytics.contracts.dim_contract_transitions
   -- if prod -- analytics.contracts.dim_contract_transitions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Isin Pesch' ;;
## Created date:24/10/24;;
## Updated date:24/10/24;;
## Description:'Model provides insights into the contracts that was transitioned through using Contract Transition flow';;

#}

############
#---SETS---#
############


#{

  set: detail {
    fields: [
      old_contract_oid,
      old_organization_id,
      old_hris_profile_id,
      old_contract_type,
      old_contract_type_main,
      old_activated_at_date,
      old_deactivated_at_date,
      is_old_contract_shielded,
      new_contract_oid,
      new_organization_id,
      new_hris_profile_id,
      new_activated_at_month,
      new_deactivated_at_date,
      new_contract_type,
      new_contract_type_main,
      transition_status,
      is_new_contract_shielded

    ]
  }


#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: contract_transition_id {
    type: string
    sql: ${TABLE}.contract_transition_id ;;
    description: "PK of the table"
    primary_key: yes
    group_label: "Contract Transitions"
  }

  dimension: mass_contract_transition_id {
    type: string
    sql: ${TABLE}.mass_contract_transition_id ;;
    description: "ID of the mass transition, null if not a mass transition"
    group_label: "Contract Transitions"
  }

  dimension: is_mass_transition {
    type: yesno
    sql: ${mass_contract_transition_id} is not null ;;
    description: "Yes if transition was a mass transition"
    group_label: "Contract Transitions"
  }

  dimension: old_contract_oid {
    type: string
    sql: ${TABLE}.old_contract_oid ;;
    group_label: "Old Contract"
    description: "The contract id that the transition is initiated from"
  }

  dimension: old_organization_id {
    type: number
    sql: ${TABLE}.old_organization_id ;;
    group_label: "Old Contract"
    description: "ID of the organization that old contract belongs to"
  }

  dimension: old_hris_profile_id {
    type: number
    sql: ${TABLE}.old_hris_profile_id ;;
    group_label: "Old Contract"
    description: "ID of the hris profile that old contract belongs to"
  }

  dimension: new_contract_oid {
    type: string
    sql: ${TABLE}.new_contract_oid ;;
    group_label: "New Contract"
    description: "The contract oid that the old contract is transitioning into"
  }

  dimension: new_organization_id {
    type: number
    sql: ${TABLE}.new_organization_id ;;
    group_label: "New Contract"
    description: "ID of the organization that new contract belongs to"
  }

  dimension: new_hris_profile_id {
    type: number
    sql: ${TABLE}.new_hris_profile_id ;;
    group_label: "New Contract"
    description: "ID of the hris profile that new contract belongs to"
  }

  dimension: old_contract_type {
    type: string
    sql: ${TABLE}.old_contract_type ;;
    group_label: "Old Contract"
    description: "Type of the old contract."
  }

  dimension: old_contract_type_main {
    type: string
    sql: ${TABLE}.old_contract_type_main ;;
    group_label: "Old Contract"
    description: "Type of the new contract that the old contract is transitioning into:
    1. IC: Pay as you go or Fixed-term or Milestone
    2. EOR
    3. GP
    4. HRIS
    5. PEO
    6. CMOD"
  }

  dimension: new_contract_type {
    type: string
    sql: ${TABLE}.new_contract_type ;;
    group_label: "New Contract"
    description: "Type of the new contract that the old contract is transitioning into"
  }

  dimension: new_contract_type_main {
    type: string
    sql: ${TABLE}.new_contract_type_main ;;
    group_label: "New Contract"
    description: "Type of the new contract that the old contract is transitioning into:
    1. IC: Pay as you go or Fixed-term or Milestone
    2. EOR
    3. GP
    4. HRIS
    5. PEO
    6. CMOD"
  }

  dimension: transition_status {
    type: string
    sql: ${TABLE}.transition_status ;;
    group_label: "Contract Transitions"
    description: "Status of the transition. When status is TERMINATION_COMPLETED or CANCELLED it means that the transition is no longer in progress.
    All successfully finished transitions are marked as TERMINATION_COMPLETED."
  }

  dimension: is_new_contract_shielded {
    type: yesno
    sql: ${TABLE}.is_new_contract_shielded ;;
    group_label: "New Contract"
    description: "True if the new contract is a shielded contract"
  }

  dimension: is_old_contract_shielded {
    type: yesno
    sql: ${TABLE}.is_old_contract_shielded ;;
    group_label: "Old Contract"
    description: "True if the old contract is a shielded contract"
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    group_label: "Contract Transitions"
    description: "Timestamp when the transition record is created"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    group_label: "Contract Transitions"
    description: "Timestamp when the transition is updated"
  }

  dimension_group: old_activated_at {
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
    sql: ${TABLE}.old_activated_at ;;
    group_label: "Old Contract"
    description: "Timestamp when the old contract got activated."
  }

  dimension_group: old_deactivated_at {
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
    sql: ${TABLE}.old_deactivated_at ;;
    group_label: "Old Contract"
    description: "Timestamp when the old contract got deactivated."
  }

  dimension_group: new_activated_at {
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
    sql: ${TABLE}.new_activated_at ;;
    group_label: "New Contract"
    description: "Timestamp when the new contract got activated."
  }

  dimension_group: new_deactivated_at {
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
    sql: ${TABLE}.new_deactivated_at ;;
    group_label: "New Contract"
    description: "Timestamp when the new contract got deactivated."
  }

  dimension: days_to_reactivate {
    group_label: "Contract Transitions"
    label: "# Days to reactivation"
    description: "Number of days between the deactivation date of the old contract and activation date of the new contract"
    type: number
    value_format: "0.00"
    sql: datediff('day', ${TABLE}.old_deactivated_at, ${TABLE}.new_activated_at) ;;
  }

  dimension: old_avg_monthly_revenue_usd {
    group_label: "Old Contract"
    type: number
    sql: ${TABLE}.old_avg_monthly_revenue_usd ;;
    value_format: "0.00"
    description: "Average monthly of revenue we receive for the old contract, measured in USD. This includes revenue from ALL revenue streams. The average is calculated by looking at the whole lifetime of the contract and averaged out per month."
  }

  dimension: new_avg_monthly_revenue_usd {
    group_label: "New Contract"
    type: number
    sql: ${TABLE}.new_avg_monthly_revenue_usd ;;
    value_format: "0.00"
    description: "Average monthly of revenue we receive for the new contract, measured in USD. This includes revenue from ALL revenue streams. The average is calculated by looking at the whole lifetime of the contract and averaged out per month."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_all_transitions {
    type: count_distinct
    sql: ${contract_transition_id} ;;
    description: "Count all distinct transitions"
    drill_fields: [detail*]
  }

  measure: count_all_mass_transitions {
    type: count_distinct
    sql: ${mass_contract_transition_id} ;;
    description: "Count all distinct mass transitions"
    drill_fields: [detail*]
  }

  measure: count_old_contracts {
    type: count_distinct
    sql: ${old_contract_oid} ;;
    description: "Count distinct contracts that have transitioned from"
    drill_fields: [detail*]
  }

  measure: count_new_contracts {
    type: count_distinct
    sql: ${new_contract_oid} ;;
    description: "Count distinct contracts that are being/have been transitioned into"
    drill_fields: [detail*]
  }

  measure: count_old_organizations {
    type: count_distinct
    sql: ${old_organization_id} ;;
    description: "Count distinct organizations of contracts that have transitioned from"
    drill_fields: [detail*]
  }

  measure: count_new_organizations {
    type: count_distinct
    sql: ${new_organization_id} ;;
    description: "Count distinct organizations of contracts that are being/have been transitioned into"
    drill_fields: [detail*]
  }

  measure: count_old_hris_profiles {
    type: count_distinct
    sql: ${old_hris_profile_id} ;;
    description: "Count distinct hris profiles of contracts that have transitioned from"
    drill_fields: [detail*]
  }

  measure: count_new_hris_profiles {
    type: count_distinct
    sql: ${new_hris_profile_id} ;;
    description: "Count distinct hris profiles of contracts that are being/have been transitioned into"
    drill_fields: [detail*]
  }

  measure: avg_days_to_reactivate{
    type: average
    sql: ${days_to_reactivate} ;;
    value_format_name: duration_days
    description: "AVG number of days between the deactivation date of the old contract and activation date of the new contract"
    drill_fields: [detail*]
  }

  measure: avg_monthly_revenue_usd_old {
    type: average
    sql: ${old_avg_monthly_revenue_usd} ;;
    description: "AVG monthly contract revenue (All streams) for old contract"
    drill_fields: [detail*]
  }

  measure: avg_monthly_revenue_usd_new {
    type: average
    sql: ${new_avg_monthly_revenue_usd} ;;
    description: "AVG monthly contract revenue (All streams) for new contract"
    drill_fields: [detail*]
  }

  measure: sum_monthly_revenue_usd_old {
    type: sum
    sql: ${old_avg_monthly_revenue_usd} ;;
    description: "Sum of monthly contract revenue (All streams) for old contracts"
    drill_fields: [detail*]
  }

  measure: sum_monthly_revenue_usd_new {
    type: sum
    sql: ${new_avg_monthly_revenue_usd} ;;
    description: "Sum of monthly contract revenue (All streams) for new contracts"
    drill_fields: [detail*]
  }

#}


}

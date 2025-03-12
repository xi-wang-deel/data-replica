view: dim_treasury_transfers_automated {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.dim_treasury_transfers_automated
   -- if prod -- analytics.treasury.dim_treasury_transfers_automated
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:11/04/24;;
## Updated date:11/04/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: transfers_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.transfers_id ;;
    description: "PK - Unique identifier of the transfer"
  }

  dimension: has_gp_eor_funding_task {
    type: yesno
    group_label: " EOR Funding Tasks"
    sql: ${TABLE}.has_gp_eor_funding_task ;;
    description: "Boolean indicating if the destination financial account has already received any gp or eor funding task."
  }

  dimension: is_eor_gp_transfer_after_mapping {
    type: yesno
    group_label: " EOR Funding Tasks"
    sql: ${TABLE}.is_eor_gp_transfer_after_mapping ;;
    description: "Boolean indicating if the transfer was performed after the financial account mapping was created."
  }

  dimension: is_eor_gp_transfer_after_first_funding_task {
    type: yesno
    group_label: " EOR Funding Tasks"
    sql: ${TABLE}.is_eor_gp_transfer_after_first_funding_task ;;
    description: "Boolean indicating if the transfer was performed after at least one funding task has been initiated for the destination financial account."
  }

  dimension: is_transfer_automated {
    type: yesno
    sql: ${TABLE}.is_transfer_automated ;;
    description: "Boolean indicating if the transfer was automated. True if creator_type = 'System'."
  }

  dimension: is_eor_gp_automated_transfer {
    type: yesno
    group_label: " EOR Funding Tasks"
    sql: ${TABLE}.is_eor_gp_automated_transfer ;;
    description: "Boolean indicating if the transfer was automated for and eor or gp funding task. The following 4 fields need to be true: has_gp_eor_funding_task, is_transfer_after_mapping, is_transfer_after_first_funding_task, is_transfer_automated."
  }

  dimension: is_eor_gp_eligible_transfer {
    type: yesno
    group_label: " EOR Funding Tasks"
    sql: ${TABLE}.is_eor_gp_eligible_transfer ;;
    description: "Boolean indicating if the transfer could have been automated for and eor or gp funding task. The following 3 fields need to be true: has_gp_eor_funding_task, is_transfer_after_mapping, is_transfer_after_first_funding_task."
  }

  dimension: ic_authorization {
    type: string
    group_label: " IC Sweep Rules"
    sql: ${TABLE}.ic_authorization ;;
    description: "IC - String indicating what type of authorization is required."
  }

  dimension: has_ic_sweep_rules {
    type: yesno
    group_label: " IC Sweep Rules"
    sql: ${TABLE}.has_ic_sweep_rules ;;
    description: "IC - Boolean indicating if the destination financial account has a sweep rules."
  }

  dimension: is_ic_transfer_after_sweep_rule_creation {
    type: yesno
    group_label: " IC Sweep Rules"
    sql: ${TABLE}.is_ic_transfer_after_sweep_rule_creation ;;
    description: "IC - Boolean indicating if the transfer is done after the sweep rule creation."
  }

  dimension: is_ic_automated_transfer {
    type: yesno
    group_label: " IC Sweep Rules"
    sql: ${TABLE}.is_ic_automated_transfer ;;
    description: "IC - Boolean indicating if the transfer is automated (created after a sweep rule was created & creator_type = System)."
  }

  dimension: is_ic_eligible_transfer {
    type: yesno
    group_label: " IC Sweep Rules"
    sql: ${TABLE}.is_ic_eligible_transfer ;;
    description: "IC - Boolean indicating if the transfer is eligible to be automated (created after a sweep rule was created)."
  }

  dimension_group: eor_gp_mapping_created_at {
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
    sql: ${TABLE}.eor_gp_mapping_created_at ;;
    description: "Timestamp of the mapping creation or the destination financial account."
  }

  dimension_group: eor_gp_funding_task_created_at {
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
    sql: ${TABLE}.eor_gp_funding_task_created_at ;;
    description: "Timestamp of the first funding task for the destination financial account."
  }

  dimension_group: ic_sweep_rule_created_at {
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
    sql: ${TABLE}.ic_sweep_rule_created_at ;;
    description: "Timestamp of the sweep rule creation."
  }

}

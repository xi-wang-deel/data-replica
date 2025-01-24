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
    sql: ${TABLE}.has_gp_eor_funding_task ;;
    description: "Boolean indicating if the destination financial account has already received any gp or eor funding task."
  }

  dimension: is_transfer_after_mapping {
    type: yesno
    sql: ${TABLE}.is_transfer_after_mapping ;;
    description: "Boolean indicating if the transfer was performed after the financial account mapping was created."
  }

  dimension: is_transfer_after_first_funding_task {
    type: yesno
    sql: ${TABLE}.is_transfer_after_first_funding_task ;;
    description: "Boolean indicating if the transfer was performed after at least one funding task has been initiated for the destination financial account."
  }

  dimension: is_transfer_automated {
    type: yesno
    sql: ${TABLE}.is_transfer_automated ;;
    description: "Boolean indicating if the transfer was automated. True if creator_type = 'System'."
  }

  dimension: is_eor_gp_automated_transfer {
    type: yesno
    sql: ${TABLE}.is_eor_gp_automated_transfer ;;
    description: "Boolean indicating if the transfer was automated for and eor or gp funding task. The following 4 fields need to be true: has_gp_eor_funding_task, is_transfer_after_mapping, is_transfer_after_first_funding_task, is_transfer_automated."
  }

  dimension: is_eor_gp_eligible_transfer {
    type: yesno
    sql: ${TABLE}.is_eor_gp_eligible_transfer ;;
    description: "Boolean indicating if the transfer could have been automated for and eor or gp funding task. The following 3 fields need to be true: has_gp_eor_funding_task, is_transfer_after_mapping, is_transfer_after_first_funding_task."
  }

  dimension_group: mapping_created_at {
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
    sql: ${TABLE}.mapping_created_at ;;
    description: "Timestamp of the mapping creation or the destination financial account."
  }

  dimension_group: first_funding_task_created_at {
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
    sql: ${TABLE}.first_funding_task_created_at ;;
    description: "Timestamp of the first funding task for the destination financial account."
  }

}

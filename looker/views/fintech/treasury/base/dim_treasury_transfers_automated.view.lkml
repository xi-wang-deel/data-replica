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

  dimension: is_eor_gp_payout_account {
    type: yesno
    sql: ${TABLE}.is_eor_gp_payout_account ;;
    description: "Indicates if the destination is an EOR GP payout account"
  }

  dimension: is_ic_payout_account {
    type: yesno
    sql: ${TABLE}.is_ic_payout_account ;;
    description: "Indicates if the destination is an IC payout account"
  }

  dimension: is_transfer_after_mapping {
    type: yesno
    sql: ${TABLE}.is_transfer_after_mapping ;;
    description: "Indicates if the transfer is after the creation of the treasury mapping"
  }

  dimension: is_transfer_automated {
    type: yesno
    sql: ${TABLE}.is_transfer_automated ;;
    description: "Indicates if the transfer is automated"
  }

  dimension: has_transfers_executed_in_last_3_months {
    type: yesno
    sql: ${TABLE}.has_transfers_executed_in_last_3_months ;;
    description: "Indicates if  at least one transfer was made towards this account in the last 3 months"
  }

  dimension: is_eligibile_transfer_automated {
    type: yesno
    sql: ${TABLE}.is_eligibile_transfer_automated ;;
    description: "Indicates if the transfer is automated"
  }

  dimension: is_transfer_eligibile {
    type: yesno
    sql: ${TABLE}.is_transfer_eligibile ;;
    description: "Inidcates if the tranfser is eligible to automation"
  }

  dimension_group: mapping_created {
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
    description: "Timestmap of the mapping creation"
  }
}

view: tms_cash_classified {
sql_table_name:
-- if dev -- dev_analytics.dbt_treasury.tms_cash_classified
-- if prod -- analytics.dbt_treasury.tms_cash_classified
;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:05/24/24;;
## Updated date:05/24/24;;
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

dimension: financial_transaction_id {
  type: string
  group_label: " Ids"
  sql: ${TABLE}.financial_transaction_id ;;
  description: ""
}

dimension: reconciliation_id {
  type: string
  group_label: " Ids"
  sql: ${TABLE}.reconciliation_id ;;
  description: ""
}

dimension: direction {
  type: string
  sql: ${TABLE}.direction ;;
  description: ""
}

dimension: invoice_payment_method {
  type: string
  sql: ${TABLE}.invoice_payment_method ;;
  description: ""
}

dimension: deel_platform_type {
  type: string
  sql: ${TABLE}.deel_platform_type ;;
  description: ""
}

dimension: currency {
  type: string
  sql: ${TABLE}.currency ;;
  description: ""
}

dimension: provider {
  type: string
  sql: ${TABLE}.provider ;;
  description: ""
}

dimension: cash_burn_type {
  type: string
  sql: ${TABLE}.cash_burn_type ;;
  description: ""
}

dimension: cash_burn_sub_type {
  type: string
  sql: ${TABLE}.cash_burn_sub_type ;;
  description: ""
}

dimension: cash_burn_type_in {
  type: string
  hidden: yes
  sql: ${TABLE}.cash_burn_type_in ;;
  description: ""
}

dimension: cash_burn_sub_type_in {
  type: string
  hidden: yes
  sql: ${TABLE}.cash_burn_sub_type_in ;;
  description: ""
}

dimension: cash_burn_type_out {
  type: string
  hidden: yes
  sql: ${TABLE}.cash_burn_type_out ;;
  description: ""
}

dimension: cash_burn_sub_type_out {
  type: string
  hidden: yes
  sql: ${TABLE}.cash_burn_sub_type_out ;;
  description: ""
}

dimension: tms_usd_amount {
  type: number
  group_label: " USD"
  value_format_name: decimal_2
  sql: iff(${direction} = 'INCOMING', ${tms_cashin_usd}, ${tms_cashout_usd} * -1) ;;
  description: ""
}

dimension: deposit_usd_amount {
  type: number
  group_label: " USD"
  value_format_name: decimal_2
  sql: iff(${direction} = 'INCOMING', ${deposit_usd_amount_in}, null) ;;
  description: ""
}

dimension: mobility_usd_amount {
  type: number
  group_label: " USD"
  value_format_name: decimal_2
  sql: iff(${direction} = 'INCOMING', ${mobility_usd_amount_in}, ${mobility_usd_amount_out} * -1) ;;
  description: ""
}

dimension: eor_usd_amount {
  type: number
  group_label: " USD"
  value_format_name: decimal_2
  sql: iff(${direction} = 'INCOMING', ${eor_usd_amount_in}, ${eor_usd_amount_out} * -1) ;;
  description: ""
}

dimension: contractor_usd_amount {
  type: number
  group_label: " USD"
  value_format_name: decimal_2
  sql: iff(${direction} = 'INCOMING', ${contractor_usd_amount_in}, ${contractor_usd_amount_out} * -1) ;;
  description: ""
}

dimension: gp_usd_amount {
  type: number
  group_label: " USD"
  value_format_name: decimal_2
  sql: iff(${direction} = 'INCOMING', ${gp_usd_amount_in}, ${gp_usd_amount_out} * -1) ;;
  description: ""
}

dimension: others_usd_amount {
  type: number
  group_label: " USD"
  value_format_name: decimal_2
  sql: iff(${direction} = 'INCOMING', ${others_usd_amount_in}, ${others_usd_amount_out} * -1) ;;
  description: ""
}

dimension: tms_cashin_usd {
  type: number
  hidden: yes
  sql: ${TABLE}.tms_cashin_usd ;;
  description: ""
}

dimension: deposit_usd_amount_in {
  type: number
  hidden: yes
  sql: ${TABLE}.deposit_usd_amount_in ;;
  description: ""
}

dimension: mobility_usd_amount_in {
  type: number
  hidden: yes
  sql: ${TABLE}.mobility_usd_amount_in ;;
  description: ""
}

dimension: eor_usd_amount_in {
  type: number
  hidden: yes
  sql: ${TABLE}.eor_usd_amount_in ;;
  description: ""
}

dimension: contractor_usd_amount_in {
  type: number
  hidden: yes
  sql: ${TABLE}.contractor_usd_amount_in ;;
  description: ""
}

dimension: gp_usd_amount_in {
  type: number
  hidden: yes
  sql: ${TABLE}.gp_usd_amount_in ;;
  description: ""
}

dimension: others_usd_amount_in {
  type: number
  hidden: yes
  sql: ${TABLE}.others_usd_amount_in ;;
  description: ""
}

dimension: tms_cashout_usd {
  type: number
  hidden: yes
  sql: ${TABLE}.tms_cashout_usd ;;
  description: ""
}

dimension: contractor_usd_amount_out {
  type: number
  hidden: yes
  sql: ${TABLE}.ic_usd_amount_out ;;
  description: ""
}

dimension: eor_usd_amount_out {
  type: number
  hidden: yes
  sql: ${TABLE}.eor_usd_amount_out ;;
  description: ""
}

dimension: gp_usd_amount_out {
  type: number
  hidden: yes
  sql: ${TABLE}.gp_usd_amount_out ;;
  description: ""
}

dimension: mobility_usd_amount_out {
  type: number
  hidden: yes
  sql: ${TABLE}.mobility_usd_amount_out ;;
  description: ""
}

dimension: others_usd_amount_out {
  type: number
  hidden: yes
  sql: ${TABLE}.others_usd_amount_out ;;
  description: ""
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
  description: ""
}

#}

##################
#----MEASURES----#
##################

#{

measure: count {
  hidden: yes
  type: count
  drill_fields: [detail*]
}

#}

}

include: "/looker/views/dbt_treasury/base/tms_cash_classified.view.lkml"

view: +tms_cash_classified {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-05-24
## Updated date: 2024-05-24


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

#################
#--- MEASURES ---#
#################

#{
  measure: total_tms_usd_amount {
    type: sum
    label: " Total TMS USD amount"
    value_format_name: decimal_0
    sql: ${tms_usd_amount} ;;
    description: ""
  }

  measure: total_deposit_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: ${deposit_usd_amount};;
    description: ""
  }

  measure: mobility_usd_amount_field {
    type: sum
    hidden: yes
    value_format_name: decimal_0
    sql: ${mobility_usd_amount};;
    description: ""
  }

  measure: mobility_usd_amount_others {
    type: sum
    hidden: yes
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('mobility'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_mobility_usd_amount {
    type: number
    value_format_name: decimal_0
    sql:${mobility_usd_amount_field} + ${mobility_usd_amount_others} ;;
    description: ""
  }

  measure: eor_usd_amount_field {
    type: sum
    hidden: yes
    value_format_name: decimal_0
    sql: ${eor_usd_amount} ;;
    description: ""
  }

  measure: eor_usd_amount_others {
    type: sum
    hidden: yes
    value_format_name: decimal_0
    sql:
      iff(${cash_burn_type} in ('eor'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_eor_usd_amount {
    type: number
    value_format_name: decimal_0
    sql:${eor_usd_amount_field} + ${eor_usd_amount_others} ;;
    description: ""
  }

  measure: contractor_usd_amount_field {
    type: sum
    hidden: yes
    value_format_name: decimal_0
    sql: ${contractor_usd_amount} ;;
    description: ""
  }

  measure: contractor_usd_amount_others {
    type: sum
    hidden: yes
    value_format_name: decimal_0
    # only applicable for INCOMING, for outgoing it will go to others
    sql: iff(${cash_burn_type} in ('contractor_in'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_contractor_usd_amount {
    type: number
    value_format_name: decimal_0
    sql:${contractor_usd_amount_field} + ${contractor_usd_amount_others} ;;
    description: ""
  }

  measure: gp_usd_amount_field {
    type: sum
    hidden: yes
    value_format_name: decimal_0
    sql: ${gp_usd_amount} ;;
    description: ""
  }

  measure: gp_usd_amount_others {
    type: sum
    hidden: yes
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('gp'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_gp_usd_amount {
    type: number
    value_format_name: decimal_0
    sql:${gp_usd_amount_field} + ${gp_usd_amount_others} ;;
    description: ""
  }

  measure: total_eor_gp_ap_others {
    type: sum
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('eor_gp_ap_others', 'tms_eor_gp_ap_others'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_not_reconciled_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('not_reconciled'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_null_deel_platform_type_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('null_deel_platform_type'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_cash_pooling_and_wise_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('cash_pooling'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_stock_option_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('stock_option', 'stock'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_intercompany_interaccount_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('intercompany_account'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_paygroup_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('paygroup'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_investments_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('investments'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_bank_fee_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('bank_fee'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_taxes_and_exp_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('taxes_and_exp'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_ap_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('account_payable'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_refund_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('refund'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_payroll_software_serv_usd_amount {
    type: sum
    value_format_name: decimal_0
    sql: iff(${cash_burn_type} in ('payroll_software_serv'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_others_usd_amount_field {
    type: sum
    hidden: yes
    value_format_name: decimal_0
    sql:  ${others_usd_amount} ;;
    description: ""
  }

  measure: total_others_usd_amount_cash_type {
    type: sum
    hidden: yes
    value_format_name: decimal_0
    sql:
      iff(
        ${cash_burn_type} in
          (
            'contractor',
            'contractor_in',
            'contractor_out',
            'mobility',
            'eor',
            'gp',
            'eor_gp_ap_others',
            'tms_eor_gp_ap_others',
            'not_reconciled',
            'null_deel_platform_type',
            'cash_pooling',
            'stock_option',
            'stock',
            'intercompany_account',
            'paygroup',
            'investments',
            'bank_fee',
            'taxes_and_exp',
            'account_payable',
            'refund',
            'payroll_software_serv'
          ),
        ${others_usd_amount},
        0) ;;
    description: ""
  }

  measure: total_others_usd_amount {
    type: number
    value_format_name: decimal_0
    sql:  ${total_others_usd_amount_field} - ${total_others_usd_amount_cash_type};;
    description: ""
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

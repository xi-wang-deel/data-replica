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
    value_format_name: million_value_format
    sql: ${tms_usd_amount} ;;
    description: ""
  }

  measure: total_deposit_usd_amount {
    type: sum
    value_format_name: million_value_format
    sql: ${deposit_usd_amount};;
    description: ""
  }

  measure: mobility_usd_amount_field {
    type: sum
    hidden: yes
    value_format_name: million_value_format
    sql: ${mobility_usd_amount};;
    description: ""
  }

  measure: mobility_usd_amount_others {
    type: sum
    hidden: yes
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('mobility_in', 'mobility_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_mobility_usd_amount {
    type: number
    value_format_name: million_value_format
    sql:${mobility_usd_amount_field} + ${mobility_usd_amount_others} ;;
    description: ""
  }

  measure: eor_usd_amount_field {
    type: sum
    hidden: yes
    value_format_name: million_value_format
    sql: ${eor_usd_amount} ;;
    description: ""
  }

  measure: eor_usd_amount_others {
    type: sum
    hidden: yes
    value_format_name: million_value_format
    sql:
      iff(${cash_burn_type} in ('eor_in', 'eor_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_eor_usd_amount {
    type: number
    value_format_name: million_value_format
    sql:${eor_usd_amount_field} + ${eor_usd_amount_others} ;;
    description: ""
  }

  measure: contractor_usd_amount_field {
    type: sum
    hidden: yes
    value_format_name: million_value_format
    sql: ${contractor_usd_amount} ;;
    description: ""
  }

  measure: contractor_usd_amount_others {
    type: sum
    hidden: yes
    value_format_name: million_value_format
    # only applicable for INCOMING, for outgoing it will go to others
    sql: iff(${cash_burn_type} in ('contractor_in'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_contractor_usd_amount {
    type: number
    value_format_name: million_value_format
    sql:${contractor_usd_amount_field} + ${contractor_usd_amount_others} ;;
    description: ""
  }

  measure: gp_usd_amount_field {
    type: sum
    hidden: yes
    value_format_name: million_value_format
    sql: ${gp_usd_amount} ;;
    description: ""
  }

  measure: gp_usd_amount_others {
    type: sum
    hidden: yes
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('gp_in', 'gp_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_gp_usd_amount {
    type: number
    value_format_name: million_value_format
    sql:${gp_usd_amount_field} + ${gp_usd_amount_others} ;;
    description: ""
  }

  measure: total_eor_gp_ap_others {
    type: sum
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('eor_gp_ap_others_in', 'tms_eor_gp_ap_others_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_reversal_refund_usd {
    type: sum
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('reversal_refund_in'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_not_reconciled_usd_amount {
    type: sum
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('not_reconciled_in', 'not_reconciled_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_null_deel_platform_type_usd_amount {
    type: sum
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('null_deel_platform_type_in', 'null_deel_platform_type_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_cash_pooling_and_wise_usd_amount {
    type: sum
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('cash_pooling_in', 'cash_pooling_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_stock_option_usd_amount {
    type: sum
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('stock_option', 'stock_in', 'stock_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_intercompany_interaccount_usd_amount {
    type: sum
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('intercompany_account_in', 'intercompany_account_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_paygroup_usd_amount {
    type: sum
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('paygroup_in', 'paygroup_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_investments_usd_amount {
    type: sum
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('investments_in', 'investments_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_bank_fee_usd_amount {
    type: sum
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('bank_fee_in', 'bank_fee_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_taxes_and_exp_usd_amount {
    type: sum
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('taxes_and_exp_in', 'taxes_and_exp_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_ap_usd_amount {
    type: sum
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('account_payable_in', 'account_payable_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_refund_usd_amount {
    type: sum
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('refund_in', 'refund_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_tms_payroll_software_serv_usd_amount {
    type: sum
    value_format_name: million_value_format
    sql: iff(${cash_burn_type} in ('payroll_software_serv_in', 'payroll_software_serv_out'), ${others_usd_amount}, 0) ;;
    description: ""
  }

  measure: total_others_usd_amount_field {
    type: sum
    hidden: yes
    value_format_name: million_value_format
    sql:  ${others_usd_amount} ;;
    description: ""
  }

  measure: total_others_usd_amount_cash_type {
    type: sum
    hidden: yes
    value_format_name: million_value_format
    sql:
      iff(
        ${cash_burn_type} in
          (
            'contractor_in',
            'contractor_out',
            'mobility_in',
            'mobility_out',
            'eor_in',
            'eor_out',
            'gp_in',
            'gp_out',
            'eor_gp_ap_others_in',
            'eor_gp_ap_others_out',
            'reversal_refund_in',
            'tms_eor_gp_ap_others_in',
            'tms_eor_gp_ap_others_out',
            'not_reconciled_in',
            'not_reconciled_out',
            'null_deel_platform_type_in',
            'null_deel_platform_type_out',
            'cash_pooling_in',
            'cash_pooling_out',
            'stock_option_in',
            'stock_option_out',
            'stock_in',
            'stock_out',
            'intercompany_account_in',
            'intercompany_account_out',
            'paygroup_in',
            'paygroup_out',
            'investments_in',
            'investments_out',
            'bank_fee_in',
            'bank_fee_out',
            'taxes_and_exp_in',
            'taxes_and_exp_out',
            'account_payable_in',
            'account_payable_out',
            'refund_in',
            'refund_out',
            'payroll_software_serv_in',
            'payroll_software_serv_out'
          ),
        ${others_usd_amount},
        0) ;;
    description: ""
  }

  measure: total_others_usd_amount {
    type: number
    value_format_name: million_value_format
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

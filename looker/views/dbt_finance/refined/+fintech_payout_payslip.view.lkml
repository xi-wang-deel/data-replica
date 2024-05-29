include: "/looker/views/dbt_finance/base/fintech_payout_payslip.view.lkml"

view: +fintech_payout_payslip {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2023-11-28
## Updated date: 2023-12-26


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{
    set: detail {
      fields: []
    }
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

  measure: count {
    type: count
    description: "count"
  }

  measure: count_payslips {
    type: count_distinct
    sql: ${payslip_id} ;;
    description: "Count distinct of payslip_id"
  }

  measure: count_reconciliations {
    type: count_distinct
    description: "Count distinct of reconciliation_id"
    sql: ${reconciliation_id} ;;
  }

  measure: total_usd_amount {
    type: sum
    description: "Sum of financial transaction USD amount"
    sql: ${usd_amount} ;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}

}

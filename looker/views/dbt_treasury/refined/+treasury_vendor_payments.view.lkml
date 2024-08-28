include: "/looker/views/dbt_treasury/base/treasury_vendor_payments.view.lkml"

view: +treasury_vendor_payments {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-08-27
## Updated date: 2024-08-27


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
  measure: count_vendor_payments {
    type: count_distinct
    value_format_name: decimal_0
    description: "Count of vendor_payment_id"
    sql: ${vendor_payment_id} ;;
  }
  measure: count_vendor_rejected_payments {
    type: count_distinct
    value_format_name: decimal_0
    description: "Count of vendor_payment_id, where status = 'REJECTED'"
    sql: iff(${status} = 'REJECTED', ${vendor_payment_id}, null) ;;
  }
  measure: pct_vendor_rejected_payments {
    type: number
    value_format_name: percent_2
    description: "Count of vendor_payment_id, where status = 'REJECTED'"
    sql: ${count_vendor_rejected_payments} / ${count_vendor_payments} ;;
  }
  measure: count_vendors {
    type: count_distinct
    value_format_name: decimal_0
    description: "Count of vendor_id"
    sql: ${vendor_id} ;;
  }
  measure: total_bills_amount_usd {
    type: sum
    value_format_name: decimal_2
    description: "Sum bill_amount_total"
    sql: ${bill_amount_total_usd} ;;
  }


#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}

include: "../base/treasury_vendor_payments.view.lkml"

view: +treasury_vendor_payments {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2025-04-14
## Updated date: 2025-04-14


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

  measure: count_vendor_bill_id {
    type: count_distinct
    value_format_name: decimal_0
    description: "Count of vendor_bill_id"
    sql: ${vendor_bill_id} ;;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}


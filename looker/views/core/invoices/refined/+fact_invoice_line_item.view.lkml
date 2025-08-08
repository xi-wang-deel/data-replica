include: "../base/fact_invoice_line_item.view.lkml"
view: +fact_invoice_line_item {

##################
#---VIEW ADMIN---#
##################

## Owner: Bohdan Karasov
## Created date: 02/20/25
## Updated date: 02/20/25
## Description: This model breaks down each line item we see on an invoice. Each row in this table is a row from the invoice.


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

    measure: count_line_items {
      type: count_distinct
      sql: ${line_item_id} ;;
      description: "Count line items"
    }

    measure: sum_total_lc {
      type: sum
      sql: ${total} ;;
      filters: [total: ">0"]
      description: "Sum of >0 total amount"
    }

    measure: sum_total_usd {
      type: sum
      sql: ${amount_usd} ;;
      filters: [total: ">0"]
      description: "Sum of >0 total amount in usd"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}

  }

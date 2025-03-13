include: "/looker/views/core/invoices/base/dim_child_invoices.view.lkml"

view: +dim_child_invoices {

##################
#---DIMENSIONS---#
##################

  dimension: is_net_payment_terms {
    type: yesno
    sql: ${organization_payment_terms_id} is not null ;;
    description: "True if invoice has NetX terms applied"
  }


  ##################
  #---MEASURES---#
  ##################

  measure: sum_amount_usd {
    type: sum
    value_format_name: usd
    sql: ${amount_usd} ;;
    description: "Sum of invoice amount in USD"
  }

}

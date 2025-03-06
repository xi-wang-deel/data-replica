include: "../base/dim_child_invoices.view.lkml"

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



}

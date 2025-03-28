include: "../base/dim_client_method.view.lkml"
view: +dim_client_method {

##################
#---VIEW ADMIN---#
##################

## Owner: Elia Ficapal
## Created date: 03/28/25
## Updated date:03/28/25
## Description: This model is for surfacing the client methods data in the Analytics database, which contains refund methods from clients.


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{
  set: drill_details {
    fields: [
      bank_details_name,
      organization_id,
      created_date,
      payment_method,
      client_method_id
    ]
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
    drill_fields: [drill_details*]
    description: "Count of methods"
  }

  measure: count_organizations {
    type: count_distinct
    sql:  ${organization_id} ;;
    drill_fields: [drill_details*]
    description: "Count of unique organizations"
  }

  measure: count_organizations_with_bank_transfer_method {
    type: count_distinct
    sql:  ${organization_id} ;;
    drill_fields: [drill_details*]
    description: "Count of unique organizations with bank_transfer refund method"
    filters: [payment_method: "bank_transfer"]
  }

  measure: count_organizations_with_client_balance_method {
    type: count_distinct
    sql:  ${organization_id} ;;
    drill_fields: [drill_details*]
    description: "Count of unique organizations with client_balance refund method"
    filters: [payment_method: "client_balance"]
  }

  measure: count_bank_transfer_methods {
    type: count_distinct
    sql:  ${client_method_id} ;;
    drill_fields: [drill_details*]
    description: "Count of unique bank_transfer methods"
    filters: [payment_method: "bank_transfer"]
  }

  measure: count_client_balance_methods {
    type: count_distinct
    sql:  ${client_method_id} ;;
    drill_fields: [drill_details*]
    description: "Count of unique client_balance methods"
    filters: [payment_method: "client_balance"]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

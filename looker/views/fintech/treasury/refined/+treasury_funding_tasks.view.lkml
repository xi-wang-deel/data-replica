include: "../base/treasury_funding_tasks.view.lkml"

view: +treasury_funding_tasks {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2025-05-30
## Updated date: 2025-05-30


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
    fields: [
        funding_tasks_id,
        financial_account_id,
        transfer_id,
        deel_legal_entity_id,
        payout_package_id,
        financial_account_name,
        legal_entity_name,
        payment_type,
        country_code,
        funding_status,
        funding_type,
        payout_type,
        product,
        amount_total,
        amount_paid,
        external_funded_amount,
        funded_amount,
        funding_amount,
        buffer_percent,
        funded_amount,
        external_funded_amount,
        mark_as_funded,
        cycle_raw,
        due_raw,
        payout_executing_raw,
        external_funded_raw,
        created_raw,
        updated_raw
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

  measure: sum_funding_amount {
    type: sum
    description: "Total funding amount in LC"
    value_format_name: decimal_2
    sql: ${funding_amount} ;;
    drill_fields: [detail*]
  }

  measure: count_funding_tasks {
    type: count_distinct
    description: "Count funding tasks"
    value_format_name: decimal_2
    sql: ${funding_tasks_id} ;;
    drill_fields: [detail*]
  }

  measure: sum_funded_amount {
    type: sum
    description: "Total funded amount in LC"
    value_format_name: decimal_2
    sql: ${funded_amount} ;;
    drill_fields: [detail*]
  }

  measure: sum_external_funded_amount {
    type: sum
    description: "Total external funded amount in LC"
    value_format_name: decimal_2
    sql: ${external_funded_amount} ;;
    drill_fields: [detail*]
  }

  measure: sum_amount_paid {
    type: sum
    description: "Total amount paid in LC"
    value_format_name: decimal_2
    sql: ${amount_paid} ;;
    drill_fields: [detail*]
  }

  measure: sum_amount_total {
    type: sum
    description: "Total amount total in LC"
    value_format_name: decimal_2
    sql: ${amount_total} ;;
    drill_fields: [detail*]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}


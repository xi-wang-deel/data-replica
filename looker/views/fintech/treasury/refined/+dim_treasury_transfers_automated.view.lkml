include: "../base/dim_treasury_transfers_automated.view.lkml"

view: +dim_treasury_transfers_automated {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2024-10-24
## Updated date: 2024-10-24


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
        transfers_id,
        creator_id,
        creator_type,
        source_financial_account_id,
        destination_financial_account_id,
        status,
        is_transfer_automated,
        has_gp_eor_funding_task,
        is_eor_gp_transfer_after_mapping,
        is_eor_gp_transfer_after_first_funding_task,
        is_eor_gp_automated_transfer,
        is_eor_gp_eligible_transfer,
        ic_authorization,
        has_ic_sweep_rules,
        is_ic_transfer_after_sweep_rule_creation,
        is_ic_automated_transfer,
        is_ic_eligible_transfer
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

  measure: count_eor_gp_automated_transfers {
    type: count
    sql: ${transfers_id} ;;
    filters: {
        field: is_eor_gp_automated_transfer
        value: "Yes"
    }
    value_format_name: decimal_0
    group_label: " EOR & GP"
    description: "Count of eor gp automated transfers"
    drill_fields: [detail*]
  }

  measure: count_eor_gp_eligible_transfers {
    type: count
    sql: ${transfers_id} ;;
    filters: {
        field: is_eor_gp_eligible_transfer
        value: "Yes"
    }
    value_format_name: decimal_0
    group_label: " EOR & GP"
    description: "Count of eor gp eligible transfers"
    drill_fields: [detail*]
  }

  measure: sum_eor_gp_automated_transfers_usd {
    type: sum
    sql: ${dim_treasury_transfers.amount} ;;
    filters: {
        field: is_eor_gp_automated_transfer
        value: "Yes"
    }
    value_format_name: currency_value_format
    group_label: " EOR & GP"
    description: "Sum of eor gp automated transfers in USD"
    drill_fields: [detail*]
  }

  measure: sum_eor_gp_eligible_transfers_usd {
    type: sum
    sql: ${dim_treasury_transfers.amount} ;;
    filters: {
        field: is_eor_gp_eligible_transfer
        value: "Yes"
    }
    value_format_name: currency_value_format
    group_label: " EOR & GP"
    description: "Sum of eor gp eligible transfers in USD"
    drill_fields: [detail*]
  }

  measure: count_ic_automated_transfers {
    type: count
    sql: ${transfers_id} ;;
    filters: {
        field: is_ic_automated_transfer
        value: "Yes"
    }
    value_format_name: decimal_0
    group_label: " IC"
    description: "Count of ic automated transfers"
    drill_fields: [detail*]
  }

  measure: count_ic_eligible_transfers {
    type: count
    sql: ${transfers_id} ;;
    filters: {
        field: is_ic_eligible_transfer
        value: "Yes"
    }
    value_format_name: decimal_0
    group_label: " IC"
    description: "Count of ic eligible transfers"
    drill_fields: [detail*]
  }

  measure: sum_ic_automated_transfers_usd {
    type: sum
    sql: ${dim_treasury_transfers.amount} ;;
    filters: {
        field: is_ic_automated_transfer
        value: "Yes"
    }
    value_format_name: currency_value_format
    group_label: " IC"
    description: "Sum of ic automated transfers in USD"
    drill_fields: [detail*]
  }

  measure: sum_ic_eligible_transfers_usd {
    type: sum
    sql: ${dim_treasury_transfers.amount} ;;
    filters: {
        field: is_ic_eligible_transfer
        value: "Yes"
    }
    value_format_name: currency_value_format
    group_label: " IC"
    description: "Sum of ic eligible transfers in USD"
    drill_fields: [detail*]
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}

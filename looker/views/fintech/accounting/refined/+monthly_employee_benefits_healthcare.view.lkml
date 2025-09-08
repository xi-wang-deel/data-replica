include: "../base/monthly_employee_benefits_healthcare.view.lkml"

view: +monthly_employee_benefits_healthcare {

##################
#---VIEW ADMIN---#
##################

## Owner:'Mariia Khafizova' ;;
## Created date: 10/07/25
## Updated date: 08/09/25


##################
#---PARAMETERS---#
##################

#{

#}

###########################
#--- CUSTOM DIMENSIONS ---#
###########################

#{

  dimension: diff_contract_allianz_dynamic {
    label: "Diff between contract and Allianz"
    type: number
    group_label: "Diffs"
    sql:
    CASE
      WHEN ${full_contract_coverage_cost_usd} IS NULL THEN - ${allianz_net_amount_usd}
      WHEN ${allianz_net_amount_usd} IS NULL THEN ${full_contract_coverage_cost_usd}
      ELSE ${full_contract_coverage_cost_usd} - ${allianz_net_amount_usd}
    END;;
    value_format_name: decimal_2
    description: "Difference between contract and sum of Allianz plan cost and Allianz fee"
  }

  dimension: diff_invoice_contract_dynamic {
    label: "Diff between contract and invoice"
    type: number
    group_label: "Diffs"
    sql:
    CASE
      WHEN ${full_contract_coverage_cost_usd} IS NULL THEN - ${invoice_net_amount_usd}
      WHEN ${invoice_net_amount_usd} IS NULL THEN ${full_contract_coverage_cost_usd}
      ELSE ${full_contract_coverage_cost_usd} - ${invoice_net_amount_usd}
    END;;
    value_format_name: decimal_2
    description: "Difference between invoice and sum of contract and invoice markup"
  }

  dimension: diff_invoice_allianz_dynamic {
    label: "Diff between Allianz and invoice"
    type: number
    group_label: "Diffs"
    sql:
    CASE
      WHEN ${allianz_net_amount_usd} IS NULL THEN - ${invoice_net_amount_usd}
      WHEN ${invoice_net_amount_usd} IS NULL THEN ${allianz_net_amount_usd}
      ELSE ${allianz_net_amount_usd} - ${invoice_net_amount_usd}
    END;;
    value_format_name: decimal_2
    description: "Difference between invoice and sum of allianz + fee and invoice markup"
  }

  dimension: is_allianz_amount_present {
    label: "Is Allianz present"
    type: yesno
    group_label: "Booleans"
    sql:
    ${allianz_total_cost_usd} IS NOT NULL ;;
    description: "Boolean, True if Allianz cost is present, False otherwise"
  }

  dimension: is_invoice_amount_present {
    label: "Is invoice present"
    type: yesno
    group_label: "Booleans"
    sql:
    ${invoice_health_allowance_plan_cost} IS NOT NULL ;;
    description: "Boolean, True if invoice cost is present, False otherwise"
  }

#}

#########################
#--- CUSTOM MEASURES ---#
#########################

#{

#}

}

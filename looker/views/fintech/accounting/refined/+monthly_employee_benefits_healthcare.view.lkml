include: "../base/monthly_employee_benefits_healthcare.view.lkml"

view: +monthly_employee_benefits_healthcare {

##################
#---VIEW ADMIN---#
##################

## Owner:'Mariia Khafizova' ;;
## Created date: 10/07/25
## Updated date: 10/07/25


##################
#---PARAMETERS---#
##################

#{

  parameter: usd_toggle {
    label: "Show amounts in USD?"
    type: yesno
    default_value: "yes"
    description: "Use this field to switch between USD and LC amounts"
  }

#}

###########################
#--- CUSTOM DIMENSIONS ---#
###########################

#{

  dimension: invoice_health_allowance_plan_cost_dynamic {
    label: "Invoice plan cost"
    type: number
    group_label: "Dynamic amounts"
    sql:
    CASE
      WHEN {% parameter usd_toggle %} THEN ${invoice_health_allowance_plan_cost} * ${exchange_rate}
      ELSE ${invoice_health_allowance_plan_cost}
    END ;;
    value_format_name: decimal_2
    description: "Cost of health insurance plan based on invoice"
  }

  dimension: invoice_health_allowance_markup_dynamic {
    label: "Invoice 5% markup"
    type: number
    group_label: "Dynamic amounts"
    sql:
    CASE
      WHEN {% parameter usd_toggle %} THEN ${invoice_health_allowance_markup} * ${exchange_rate}
      ELSE ${invoice_health_allowance_markup}
    END ;;
    value_format_name: decimal_2
    description: "Markup on health insurance plan cost based on invoice calculated as 5% of total"
  }

  dimension: allianz_total_cost_dynamic {
    label: "Allianz plan cost"
    type: number
    group_label: "Dynamic amounts"
    sql:
    CASE
      WHEN {% parameter usd_toggle %} THEN ${allianz_total_cost_usd}
      ELSE ${allianz_total_cost_usd} / ${exchange_rate}
    END ;;
    value_format_name: decimal_2
    description: "Allianz reported health insurance cost (including dependants)"
  }

  dimension: allianz_fee_dynamic {
    label: "Allianz fee"
    type: number
    group_label: "Dynamic amounts"
    sql:
    CASE
      WHEN {% parameter usd_toggle %} THEN ${allianz_fee_usd}
      ELSE ${allianz_fee_usd} / ${exchange_rate}
    END ;;
    value_format_name: decimal_2
    description: "Allianz fixed fee"
  }

  dimension: full_contract_coverage_cost_dynamic {
    label: "Contract plan cost"
    type: number
    group_label: "Dynamic amounts"
    sql:
    CASE
      WHEN {% parameter usd_toggle %} THEN ${full_contract_coverage_cost_usd}
      ELSE ${full_contract_coverage_cost_usd} / ${exchange_rate}
    END ;;
    value_format_name: decimal_2
    description: "Full contract health insurance cost (including dependants)"
  }

  dimension: diff_contract_allianz_dynamic {
    label: "Diff between contract and Allianz"
    type: number
    group_label: "Dynamic amounts"
    sql:
    CASE
      WHEN ${invoice_health_allowance_plan_cost} > 0
        THEN (CASE
          WHEN {% parameter usd_toggle %} THEN ${full_contract_coverage_cost_usd} - ${allianz_total_cost_usd} - ${allianz_fee_usd}
          ELSE (${full_contract_coverage_cost_usd} - ${allianz_total_cost_usd} - ${allianz_fee_usd}) / ${exchange_rate}
          END
        )
    END ;;
    value_format_name: decimal_2
    description: "Difference between contract and sum of Allianz plan cost and Allianz fee"
  }

  dimension: diff_invoice_contract_dynamic {
    label: "Diff between contract and invoice"
    type: number
    group_label: "Dynamic amounts"
    sql:
    CASE
      WHEN ${invoice_health_allowance_plan_cost} > 0
        THEN (CASE
          WHEN {% parameter usd_toggle %} THEN (${invoice_health_allowance_plan_cost} - ${invoice_health_allowance_markup}) * ${exchange_rate} - ${full_contract_coverage_cost_usd}
          ELSE ${invoice_health_allowance_plan_cost} - ${invoice_health_allowance_markup} - ${full_contract_coverage_cost_usd} / ${exchange_rate}
          END
        )
    END ;;
    value_format_name: decimal_2
    description: "Difference between invoice and sum of contract and invoice markup"
  }

  dimension: is_invoice_amount_reconciled {
    label: "Is invoice reconciled"
    type: yesno
    group_label: "Booleans"
    sql:
    CASE
      WHEN ${invoice_health_allowance_plan_cost} > 0
        THEN ABS((${invoice_health_allowance_plan_cost} - ${invoice_health_allowance_markup}) * ${exchange_rate} - ${full_contract_coverage_cost_usd}) < 3
        ELSE FALSE
    END ;;
    description: "Boolean, True if difference between contract and invoice cost is less than 3 USD, False otherwise or if invoice cost is null or <= 0"
  }

  dimension: is_allianz_amount_reconciled {
    label: "Is Allianz reconciled"
    type: yesno
    group_label: "Booleans"
    sql:
    CASE
      WHEN ${invoice_health_allowance_plan_cost} > 0
        THEN ABS(${full_contract_coverage_cost_usd} - ${allianz_total_cost_usd} - ${allianz_fee_usd}) < 3
        ELSE FALSE
    END ;;
    description: "Boolean, True if difference between contract and Allianz cost is less than 3 USD, False otherwise or if invoice cost is null or <= 0"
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

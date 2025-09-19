view: monthly_employee_benefits_healthcare {
  sql_table_name:
  -- if dev -- dev_analytics.accounting.monthly_employee_benefits_healthcare
  -- if prod -- analytics.accounting.monthly_employee_benefits_healthcare
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Mariia Khafizova ;;
## Created date: 2025-07-07 ;;
## Updated date: 2025-09-08 ;;
## Description: Monthly employee healthcare benefits data exported from ThanksBen and enriched. ;;

#}

############
#---SETS---#
############

#{

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "Unique identifier for each contract, month plan & provider combination "
  }

  dimension: contract_oid {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.contract_oid ;;
    description: "Public contract identification"
  }

  dimension: contract_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Numerical contract identifier"
  }

  dimension: employee_name {
    type: string
    sql: ${TABLE}.employee_name ;;
    description: "Employee full name"
  }

  dimension: health_insurance_provider_name {
    type: string
    sql: ${TABLE}.health_insurance_provider_name ;;
    description: "Name of health insurance provider"
  }

  dimension: health_insurance_plan_name {
    type: string
    sql: ${TABLE}.health_insurance_plan_name ;;
    description: "Name of the health insurance plan"
  }

  dimension: country_prefix {
    type: string
    sql: ${TABLE}.country_prefix ;;
    description: "Entity country code, alpha-2 format"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country name associated with country prefix"
  }

  dimension: eor_legal_name {
    type: string
    sql: ${TABLE}.eor_legal_name ;;
    description: "EOR legal entity name"
  }

  dimension: match_case_description {
    type: string
    sql: ${TABLE}.match_case_description ;;
    description: "Type of the record match based on contract OID and month"
  }

  dimension: reconciliation_case_description {
    type: string
    sql: ${TABLE}.reconciliation_case_description ;;
    description: "Type of the amount match between Allianz, Contract and Invoice"
  }

  dimension: group_description {
    type: string
    sql: ${TABLE}.group_description ;;
    description: "Reconciliation grouping for identifying problem areas"
  }

  dimension: number_of_dependents_on_plan {
    type: number
    sql: ${TABLE}.number_of_dependents_on_plan ;;
    label: "Number of dependents"
    value_format_name: decimal_0
    description: "Number of dependents linked to employee's health insurance plan"
  }

  dimension: number_of_adult_dependents_on_plan {
    type: number
    sql: ${TABLE}.number_of_adult_dependents_on_plan ;;
    label: "Number of adult dependents"
    value_format_name: decimal_0
    description: "Calculated number of adult dependents linked to employee's health insurance plan"
  }

  dimension: number_of_child_dependents_on_plan {
    type: number
    sql: ${TABLE}.number_of_child_dependents_on_plan ;;
    label: "Number of child dependents"
    value_format_name: decimal_0
    description: "Calculated number of child dependents linked to employee's health insurance plan"
  }

  dimension: employee_coverage_cost_usd {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.employee_coverage_cost_usd ;;
    label: "Employee coverage cost, USD"
    value_format_name: usd
    description: "Cost of employee's health insurance"
  }

  dimension: adult_dependent_coverage_cost_usd {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.adult_dependent_coverage_cost_usd ;;
    value_format_name: usd
    description: "Cost per 1 adult dependent, USD"
  }

  dimension: child_dependent_coverage_cost_usd {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.child_dependent_coverage_cost_usd ;;
    value_format_name: usd
    description: "Cost per 1 child dependent, USD"
  }

  dimension: full_contract_coverage_cost_usd {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.full_contract_coverage_cost_usd ;;
    value_format_name: usd
    description: "Full contract health insurance cost (including dependants), USD"
  }

  dimension: allianz_total_cost_usd {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.allianz_total_cost_usd ;;
    value_format_name: usd
    description: "Allianz reported health insurance cost (including dependants), USD"
  }

  dimension: allianz_fee_usd {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.allianz_fee_usd ;;
    value_format_name: usd
    description: "5 USD fixed fee (unless total cost reported by allianz is <= 0)"
  }

  dimension: allianz_net_amount_usd {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.allianz_net_amount_usd ;;
    value_format_name: usd
    description: "Allianz amount with fee (5 USD)"
  }

  dimension: invoice_health_allowance_plan_cost {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.invoice_health_allowance_plan_cost ;;
    value_format_name: decimal_2
    description: "Cost of health insurance plan in local currency"
  }

  dimension: invoice_health_allowance_markup {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.invoice_health_allowance_markup ;;
    value_format_name: decimal_2
    description: "Markup on health insurance plan cost based on invoice calculated as 5% of total in local currency"
  }

  dimension: invoice_net_amount {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.invoice_net_amount ;;
    value_format_name: decimal_2
    description: "Invoice amount in local currency without the markup (5%)"
  }

  dimension: invoice_health_allowance_plan_cost_usd {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.invoice_health_allowance_plan_cost_usd ;;
    value_format_name: decimal_2
    description: "Cost of health insurance plan in usd"
  }

  dimension: invoice_health_allowance_markup_usd {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.invoice_health_allowance_markup_usd ;;
    value_format_name: decimal_2
    description: "Markup on health insurance plan cost based on invoice calculated as 5% of total in usd"
  }

  dimension: invoice_net_amount_usd {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.invoice_net_amount_usd ;;
    value_format_name: decimal_2
    description: "Invoice amount in usd without the markup (5%)"
  }

  dimension: g2n_private_medical_insurance_usd {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.private_medical_insurance ;;
    value_format_name: decimal_2
    description: "Component of the health allowance. Private Medical Insurance is categorized in the payroll report as a Net Deduction and the matching allowance is normally allocated to Other Salary Accruals category with other allowances. To differentiate the health allowance component from the other allowances, the Private Medical Insurance deduction is used downstream"
  }

  dimension: g2n_health_wellness_allowance_usd {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.health__wellness_allowance ;;
    value_format_name: decimal_2
    description: "One of the health allowance components existent in G2N"
  }

  dimension: g2n_health_wellness_allowance_allowance_usd {
    type: number
    group_label: "Amounts"
    sql: ${TABLE}.health__wellness_allowance_allowance ;;
    value_format_name: decimal_2
    description: "Health and Wellness Allowance component"
  }

  dimension: number_of_duplicate_records {
    type: number
    sql: ${TABLE}.number_of_duplicate_records ;;
    label: "Number of duplicate entries"
    value_format_name: decimal_0
    description: "Number of records in the source GSheets table that were an exact match of this record and removed"
  }

  dimension: is_valid_contract_oid {
    type: yesno
    sql: ${TABLE}.is_valid_contract_oid ;;
    label: "Is contract OID valid"
    group_label: "Booleans"
    description: "Boolean, True when contract oid is filled and fits normal oid format"
  }

  dimension: is_allianz_contract_reconciled {
    type: yesno
    sql: ${TABLE}.is_allianz_contract_reconciled ;;
    label: "Is allianz & contract reconciled"
    group_label: "Booleans"
    description: "Boolean, True when allianz amount is within 6 USD range of contract amount"
  }

  dimension: is_invoice_contract_reconciled {
    type: yesno
    sql: ${TABLE}.is_invoice_contract_reconciled ;;
    label: "Is invoice & contract reconciled"
    group_label: "Booleans"
    description: "Boolean, True when invoice amount is within 6 USD range of contract amount"
  }

  dimension: is_invoice_allianz_reconciled {
    type: yesno
    sql: ${TABLE}.is_invoice_allianz_reconciled ;;
    label: "Is allianz & invoice reconciled"
    group_label: "Booleans"
    description: "Boolean, True when allianz amount is within 6 USD range of invoice amount"
  }

  dimension_group: reported {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reported_month ;;
    description: "Month when listed health insurance details were relevant"
  }
#}

##################
#--- MEASURES ---#
##################

#{

#}

}

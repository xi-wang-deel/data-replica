view: rpt_invoice_and_credit_score {
  label: "rpt_invoice_and_credit_score"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.rpt_invoice_and_credit_score
    -- if prod -- analytics.dbt_payroll.rpt_invoice_and_credit_score
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 12-Mar-2024;;
## Updated date: 12-Mar-2024;;
## Description: 'Report for EOR to track invoice overdue, deposit held, days to pay invoice and payroll cycle. Report created for Sarah R. and Nathalia W.';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Report PK"
  }

  dimension: organization_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Client ID"
  }

  dimension: legal_entity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.legal_entity_id ;;
    description: "Entity ID"
  }

  dimension: insurance_buyer_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.insurance_buyer_id ;;
    description: "This is the number we will use to identify the client for insurance purposes"
  }

  dimension: organization_name {
    type: string
    group_label: "Client and Entity Information"
    sql: ${TABLE}.organization_name ;;
    description: "Client name"
  }

  dimension: legal_entity_name {
    type: string
    group_label: "Client and Entity Information"
    sql: ${TABLE}.legal_entity_name ;;
    description: "Entity name"
  }

  dimension: credit_score_entity {
    type: string
    group_label: "Client and Entity Information"
    sql: ${TABLE}.credit_score_entity ;;
    description: "The current entity score"
  }

  dimension: credit_limit_currency {
    type: string
    group_label: "Client and Entity Information"
    sql: ${TABLE}.credit_limit_currency ;;
    description: "The credit limit currency"
  }

  dimension: total_amount_eor_overdue_now_invoices_org {
    type: number
    value_format_name: decimal_2
    group_label: "Invoice Overdue Now"
    sql: ${TABLE}.total_amount_eor_overdue_now_invoices_org ;;
    description: "Total amount, in USD, of EOR overdue invoice now per organization. Overdue now means the EOR invoice is overdue today. It is the sum of the same metric per entity"
  }

  dimension: count_eor_overdue_now_invoices_org {
    type: number
    value_format_name: decimal_0
    group_label: "Invoice Overdue Now"
    sql: ${TABLE}.count_eor_overdue_now_invoices_org ;;
    description: "Count of EOR overdue invoice now per organization. Overdue now means the EOR invoice is overdue today. It is the sum of the same metric per entity"
  }

  dimension: total_amount_eor_overdue_now_invoices_entity {
    type: number
    value_format_name: decimal_2
    group_label: "Invoice Overdue Now"
    sql: ${TABLE}.total_amount_eor_overdue_now_invoices_entity ;;
    description: "Total amount, in USD, of EOR overdue invoice now per entity. Overdue now means the EOR invoice is overdue today"
  }

  dimension: count_eor_overdue_now_invoices_entity {
    type: number
    value_format_name: decimal_0
    group_label: "Invoice Overdue Now"
    sql: ${TABLE}.count_eor_overdue_now_invoices_entity ;;
    description: "Count of EOR overdue invoice now per entity. Overdue now means the EOR invoice is overdue today"
  }

  dimension: total_amount_eor_overdue_invoices_org {
    type: number
    value_format_name: decimal_2
    group_label: "Invoice Overdue"
    sql: ${TABLE}.total_amount_eor_overdue_invoices_org ;;
    description: "Total amount, in US dollars, of overdue EOR invoices per organization. This measure takes into account all invoices that were overdue, meaning that they were paid after the due date. It is the sum of the same metric per entity"
  }

  dimension: count_eor_overdue_invoices_org {
    type: number
    value_format_name: decimal_0
    group_label: "Invoice Overdue"
    sql: ${TABLE}.count_eor_overdue_invoices_org ;;
    description: "Count of overdue EOR invoices per organization. This measure takes into account all invoices that were overdue, meaning that they were paid after the due date. It is the sum of the same metric per entity"
  }

  dimension: total_amount_eor_overdue_invoices_entity {
    type: number
    value_format_name: decimal_2
    group_label: "Invoice Overdue"
    sql: ${TABLE}.total_amount_eor_overdue_invoices_entity ;;
    description: "Total amount, in US dollars, of overdue EOR invoices per entity. This measure takes into account all invoices that were overdue, meaning that they were paid after the due date"
  }

  dimension: count_eor_overdue_invoices_entity {
    type: number
    value_format_name: decimal_0
    group_label: "Invoice Overdue"
    sql: ${TABLE}.count_eor_overdue_invoices_entity ;;
    description: "Total amount, in US dollars, of overdue EOR invoices per entity. This measure takes into account all invoices that were overdue, meaning that they were paid after the due date"
  }

  dimension: sum_deposit_held_usd_entity {
    type: number
    value_format_name: decimal_2
    group_label: "Deposit Held"
    sql: ${TABLE}.sum_deposit_held_usd_entity ;;
    description: "Deposit held, in USD, per entity"
  }

  dimension: sum_deposit_held_usd_org {
    type: number
    value_format_name: decimal_2
    group_label: "Deposit Held"
    sql: ${TABLE}.sum_deposit_held_usd_org ;;
    description: "Deposit held, in USD, per organization"
  }

  dimension: average_days_to_pay_entity {
    type: number
    value_format_name: decimal_2
    group_label: "Invoice Days to Pay"
    sql: ${TABLE}.average_days_to_pay_entity ;;
    description: "Average number of days to pay an invoice per entity. The number of days to pay an invoice is number of days between the invoice paid date and the issued date"
  }

  dimension: max_days_to_pay_entity {
    type: number
    value_format_name: decimal_2
    group_label: "Invoice Days to Pay"
    sql: ${TABLE}.max_days_to_pay_entity ;;
    description: "Maximum number of days to pay an invoice per entity. The number of days to pay an invoice is number of days between the invoice paid date and the issued date"
  }

  dimension: average_days_to_pay_org {
    type: number
    value_format_name: decimal_2
    group_label: "Invoice Days to Pay"
    sql: ${TABLE}.average_days_to_pay_org ;;
    description: "Average number of days to pay invoice per organization. The number of days to pay an invoice is number of days between the invoice paid date and the issued date"
  }

  dimension: max_days_to_pay_org {
    type: number
    value_format_name: decimal_2
    group_label: "Invoice Days to Pay"
    sql: ${TABLE}.max_days_to_pay_org ;;
    description: "Maximum number of days to pay invoice per organization. The number of days to pay an invoice is number of days between the invoice paid date and the issued date"
  }

  dimension: max_days_eor_overdue_now_invoices_org {
    type: number
    value_format_name: decimal_2
    group_label: "Invoice Overdue Now"
    sql: ${TABLE}.max_days_eor_overdue_now_invoices_org ;;
    description: "Maximum number of days EOR invoices are overdue now per organization. Overdue now means the EOR invoice is overdue today."
  }

  dimension: max_days_eor_overdue_invoices_org {
    type: number
    value_format_name: decimal_2
    group_label: "Invoice Overdue"
    sql: ${TABLE}.max_days_eor_overdue_invoices_org ;;
    description: "Maximum number of days EOR invoices are overdue per organization. The number of EOR invoice days overdue is the number of days after the due date of the invoice to be paid"
  }

  dimension: max_days_eor_overdue_now_invoices_entity {
    type: number
    value_format_name: decimal_2
    group_label: "Invoice Overdue Now"
    sql: ${TABLE}.max_days_eor_overdue_now_invoices_entity ;;
    description: "Maximum number of days EOR invoices are overdue now per entity. Overdue now means the EOR invoice is overdue today."
  }

  dimension: max_days_eor_overdue_invoices_entity {
    type: number
    value_format_name: decimal_2
    group_label: "Invoice Overdue"
    sql: ${TABLE}.max_days_eor_overdue_invoices_entity ;;
    description: "Maximum number of days EOR invoices are overdue per entity. The number of EOR invoice days overdue is the number of days after the due date of the invoice to be paid"
  }

  dimension: count_payroll_entity {
    type: number
    group_label: "Payroll Cycle"
    sql: ${TABLE}.count_payroll_entity ;;
    description: "Count of payroll cycle per entity. It is the same of count of payment cycle"
  }

  dimension: count_payroll_org {
    type: number
    group_label: "Payroll Cycle"
    sql: ${TABLE}.count_payroll_org ;;
    description: "Count of payroll cycle per organization. It is the same of count of payment cycle"
  }

  dimension: credit_limit_entity {
    type: number
    group_label: "Client and Entity Information"
    sql: ${TABLE}.credit_limit_entity ;;
    description: "The limit of credit the entity can get from Deel"
  }

  dimension: insurance_amount_entity {
    type: number
    group_label: "Client and Entity Information"
    sql: ${TABLE}.insurance_amount_entity ;;
    description: "Amount covered by insurance"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    label: "Count of Entities"
    type: count
    drill_fields: [detail*]
  }

#}

}

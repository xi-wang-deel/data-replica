view: dim_invoicing_service_invoices {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_invoices.dim_invoicing_service_invoices
    -- if prod -- analytics.dbt_invoices.dim_invoicing_service_invoices
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date:10/24/23
## Updated date:01/04/24
## Description: This model saves relation between invoices created in Backend DB and Invoicing DB

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      invoice_id,
      invoicing_service_invoice_id,
      is_created_via_interface,
      is_issued_via_interface
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: invoice_id {
    type: number
    sql: ${TABLE}.invoice_id ;;
    primary_key: yes
    description: "The id of the Backend invoice"
  }

  dimension: invoicing_service_invoice_id {
    type: string
    sql: ${TABLE}.invoicing_service_invoice_id ;;
    description: "The id of the Invoicing Service invoice"
  }

  dimension: is_created_via_interface {
    type: yesno
    sql: ${TABLE}.is_created_via_interface ;;
    description: "Is the invoice was created using Invoicing SDK interface"
  }

  dimension: is_issued_via_interface {
    type: yesno
    sql: ${TABLE}.is_issued_via_interface ;;
    description: "Is the invoice was issued using Invoicing SDK interface"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }


  measure: count_created_via_interface {
    type: count_distinct
    filters: [is_created_via_interface: "yes"]
    sql: ${invoice_id} ;;
    drill_fields: [detail*]
    description: "The number of invoices created via Invoicing interface"
  }

  measure: count_existing_in_invoicing_db {
    type: count_distinct
    filters: [invoicing_service_invoice_id: "-NULL"]
    sql: ${invoice_id} ;;
    drill_fields: [detail*]
    description: "The number of invoices that exist in the invoicing db"
  }

  measure: count_issued_via_interface {
    type: count_distinct
    filters: [is_issued_via_interface: "yes"]
    sql: ${invoice_id} ;;
    drill_fields: [detail*]
    description: "The number of invoices issued via Invoicing interface"
  }

  measure: pct_created_via_interface {
    type: number
    sql: div0(${count_created_via_interface}, ${fact_invoices.count}) ;;
    value_format_name: percent_2
    drill_fields: [detail*]
    description: "The share of invoices created via Invoicing interface"
  }

  measure: pct_issued_via_interface {
    type: number
    sql: div0(${count_issued_via_interface}, ${fact_invoices.count}) ;;
    value_format_name: percent_2
    drill_fields: [detail*]
    description: "The share of invoices issued via Invoicing interface"
  }

  measure: pct_existing_in_invoicing_db {
    type: number
    sql: div0(${count_existing_in_invoicing_db}, ${fact_invoices.count}) ;;
    value_format_name: percent_2
    drill_fields: [detail*]
    description: "The share of invoices that exist in the invoicing db"
  }

#}

}

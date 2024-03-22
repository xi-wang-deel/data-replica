##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:10/02/23;;
## Updated date:10/02/23;;
## Description:'Data Owner: Orest Tokovenko, Platform & HR\nSlack Channel ID: C05B5SLE8CX\nDev Owner: None\n\nA combination of manual and automated background checks and their respective statuses\n';;

view: rpt_mobility_invoicing_by_type {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_mobility.rpt_mobility_invoicing_by_type
    -- if prod -- analytics.dbt_mobility.rpt_mobility_invoicing_by_type
    ;;
#}

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [invoice_id,
            quote_id,
            related_ticket_type,
            invoice_issued_date]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: invoice_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: quote_id {
    type: string
    sql: ${TABLE}."QUOTE_ID" ;;
  }

  dimension_group: invoice_issued {
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."INVOICE_ISSUED_AT" ;;
  }

  dimension: related_ticket_type {
    type: string
    sql: ${TABLE}."RELATED_TICKET_TYPE" ;;
  }

  dimension: line_items {
    type: string
    sql: ${TABLE}."LINE_ITEMS" ;;
  }

  dimension: documentation_fee_usd {
    type: number
    sql: ${TABLE}."DOCUMENTATION_FEE_USD" ;;
  }

  dimension: expense_fees_usd {
    type: number
    sql: ${TABLE}."EXPENSE_FEES_USD" ;;
  }

  dimension: immigration_fees_usd_split {
    type: number
    sql: ${TABLE}."IMMIGRATION_FEES_USD_SPLIT" ;;
  }

  dimension: mobility_management_fee_usd {
    type: number
    sql: ${TABLE}."MOBILITY_MANAGEMENT_FEE_USD" ;;
  }

  dimension: mobility_revenue_usd {
    type: number
    sql: ${TABLE}."MOBILITY_REVENUE_USD" ;;
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }

#}
 }

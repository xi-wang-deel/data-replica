view: salesforce_opportunity_line_items {
  sql_table_name:
    -- if dev -- dev_analytics.salesforce.salesforce_opportunity_line_items
    -- if prod -- analytics.salesforce.salesforce_opportunity_line_items
    ;;

  dimension: line_item_country_name {
    type: string
    sql: ${TABLE}."LINE_ITEM_COUNTRY_NAME" ;;
  }

  dimension_group: line_item_created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
  }

  dimension: line_item_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."LINE_ITEM_ID" ;;
  }

  dimension_group: line_item_last_modified {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: CAST(${TABLE}."LINE_ITEM_LAST_MODIFIED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: avg_line_item_list_price {
    hidden: yes
    type: average
    sql: ${TABLE}."LINE_ITEM_LIST_PRICE" ;;
    value_format_name: usd
  }

  dimension_group: first_invoice {
    type: time
    description: "Date of the line item's first invoice, according to Salesforce"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."FIRST_INVOICE_DATE" ;;
  }

  dimension_group: sales_qualified {
    hidden: yes
    view_label: "Pipeline Timing"
    type: time
    timeframes: [
      date,
      day_of_month,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."SALES_QUALIFIED_DATE" ;;
  }

  dimension_group: line_item_order_form_start {
    type: time
    description: "Start date for the order form"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ORDER_FORM_START_DATE" ;;
  }

  dimension_group: line_item_order_form_end {
    type: time
    description: "End date for the order form"
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."ORDER_FORM_END_DATE" ;;
  }

  dimension: line_item_name {
    type: string
    sql: ${TABLE}."LINE_ITEM_NAME" ;;
  }

  dimension: line_item_order_form_year {
    description: "Year of the current line item on the order form"
    type: string
    sql: ${TABLE}."ORDER_FORM_YEAR" ;;
  }

  dimension: line_item_order_form_duration {
    label: "Line Item Order Form Duration (Months)"
    type: number
    sql: ${TABLE}."ORDER_FORM_DURATION" ;;
    description: "The duration of the line item, in months"
  }

  dimension: product_name {
    type: string
    sql: ${TABLE}."PRODUCT_NAME" ;;
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}."PRIMARY_PRODUCT_CODE" ;;
  }

  dimension: business_unit {
    type: string
    sql: ${TABLE}."BUSINESS_UNIT" ;;
  }

  dimension: net_price_dimension {
    type: number
    sql: ${TABLE}."NET_PRICE" ;;
    value_format: "0"
  }

  dimension: lifecycle_opportunity_line_item_type {
    hidden: yes
    type: string
    description: "The stage in the customer's lifecycle the opportunity falls under:
      - New Business: Opportunity Type is New Business
      - Expansion: The account has had an earlier opportunity where this product is included
      - Cross-Sell: The product does not feature in any of the customer's earlier won opportunities"
    sql: ${TABLE}.lifecycle_opportunity_line_item_type ;;
  }

  dimension: opportunity_type_gtm {
    label: "Opportunity Type - GTM"
    type: string
    sql: ${TABLE}."OPPORTUNITY_TYPE_GTM" ;;
    description: "Type of opportunity according to the 2025 sales plan:
- new_logo: The account associated with the opportunity had never generated revenue at the time the opportunity was created
- returning_logo: The account has had revenue in the past, but not in the last 180 days prior to the opportunity being created
- cross_sell: The account has had revenue in the last 180 days, but not on the same primary product as on the line item in question
- expansion: The account had revenue on the same product in the last 180 days prior to the opportunity being created"
  }


  dimension: quantity {
    description: "Dimension for Line Item Quantity"
    type: number
    sql: ${TABLE}."LINE_ITEM_QUANTITY" ;;
  }

  dimension: opportunity_owner_region {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_REGION" ;;
  }

  dimension: opportunity_owner_sub_region {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SUB_REGION" ;;
  }

  dimension: opportunity_owner_segment {
    type: string
    sql: ${TABLE}."OPPORTUNITY_OWNER_SEGMENT" ;;
  }

  dimension: qualifying_horseman {
    group_label: "Source / Category"
    description: "Horseman (Marketing, AE, SDR or Partner, CS) that qualifies opportunity, based on qualifying_source_category"
    type: string
    sql: ${TABLE}.qualifying_horseman ;;
  }

  dimension: qualifying_source_category {
    group_label: "Source / Category"
    description: "Category of the source that qualifies the opportunity"
    type: string
    sql: ${TABLE}.qualifying_source_category ;;
  }


  dimension: quantity_first_pay_cycle {
    description: "Dimension for Line Item Quantity First Pay Cycle"
    hidden: yes
    type: number
    sql: ${TABLE}."LINE_ITEM_QUANTITY_FIRST_PAY_CYCLE" ;;
  }

  dimension: stage_name {
    type: string
    hidden:  yes
    description: "Opportunity Stage Name"
    sql: ${salesforce_opportunities.stage_name} ;;
  }

  dimension: is_first_start_year {
    type: yesno
    description: "True if the year of the order form start date is the first for the opportunity the line item is for"
    sql: ${TABLE}."IS_FIRST_START_YEAR" ;;
  }

  dimension: is_first_invoice_year {
    type: yesno
    description: "True if the year of the first_invoice_date is the first for the opportunity the line item is for"
    sql: ${TABLE}."IS_FIRST_INVOICE_YEAR" ;;
  }

  measure: line_item_quantity {
    type: sum
    label: "# Quantity"
    sql: ${TABLE}."LINE_ITEM_QUANTITY" ;;
  }

  measure: line_item_quantity_first_pay_cycle {
    hidden: yes
    type: sum
    sql: ${TABLE}."LINE_ITEM_QUANTITY_FIRST_PAY_CYCLE" ;;
  }

  measure: avg_line_item_unit_price {
    hidden: yes
    type: average
    sql: ${TABLE}."LINE_ITEM_UNIT_PRICE" ;;
    value_format_name: usd
  }

  measure: total_price_first_pay_cycle {
    hidden: yes
    type: sum
    sql: ${TABLE}."LINE_ITEM_QUANTITY_FIRST_PAY_CYCLE" * ${TABLE}."LINE_ITEM_QUANTITY" ;;
    value_format_name: usd
  }

  measure: total_price {
    type: sum
    label: "$ Total Price"
    sql: ${TABLE}."TOTAL_PRICE" ;;
    value_format_name: usd_0
    drill_fields: [opportunity_id, salesforce_opportunities.opportunity_name, line_item_name, total_price, expected_mrr, stage_name, sales_qualified_date,salesforce_opportunities.opportunity_close_date,opportunity_type_gtm,primary_product_code]
    description: "Total dollars for the line item"
  }

  measure: total_unit_price {
    hidden: yes
    type: sum
    sql: ${TABLE}."LINE_ITEM_UNIT_PRICE" * ${TABLE}."LINE_ITEM_QUANTITY" ;;
    value_format_name: usd
  }

  measure: total_list_price {
    hidden: yes
    type: sum
    sql: ${TABLE}."LINE_ITEM_LIST_PRICE" * ${TABLE}."LINE_ITEM_QUANTITY" ;;
    value_format_name: usd
  }

  measure: expected_mrr {
    type: sum
    label: "$ Expected MRR"
    sql: ${TABLE}."EXPECTED_MRR" ;;
    value_format_name: usd_0
    drill_fields: [opportunity_id, salesforce_opportunities.opportunity_name, line_item_name, expected_mrr, stage_name, sales_qualified_date,salesforce_opportunities.opportunity_close_date,opportunity_type_gtm, primary_product_code]
  }

  measure: expected_mrr_new_logo {
    type: sum
    label: "$ Expected MRR - New Logo"
    sql: ${TABLE}."EXPECTED_MRR" ;;
    filters: [
      opportunity_type_gtm: "new_logo"
    ]
    value_format_name: usd_0
    drill_fields: [opportunity_id, salesforce_opportunities.opportunity_name, line_item_name, expected_mrr, stage_name, sales_qualified_date,salesforce_opportunities.opportunity_close_date,opportunity_type_gtm, primary_product_code]
  }

  measure: expected_mrr_cross_sell {
    type: sum
    label: "$ Expected MRR - Cross Sell"
    sql: ${TABLE}."EXPECTED_MRR" ;;
    filters: [
      opportunity_type_gtm: "cross_sell"
    ]
    value_format_name: usd_0
    drill_fields: [opportunity_id, salesforce_opportunities.opportunity_name, line_item_name, expected_mrr, stage_name, sales_qualified_date,salesforce_opportunities.opportunity_close_date,opportunity_type_gtm, primary_product_code]
  }

  measure: expected_arr {
    type: number
    label: "$ Expected ARR"
    sql: ${expected_mrr}*12;;
    value_format_name: usd_0
    drill_fields: [opportunity_id, salesforce_opportunities.opportunity_name, line_item_name, expected_mrr, stage_name, sales_qualified_date,salesforce_opportunities.opportunity_close_date,opportunity_type_gtm,primary_product_code]
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}."OPPORTUNITY_ID" ;;
  }

  dimension: product_code {
    type: string
    sql: ${TABLE}."PRODUCT_CODE" ;;
  }

  dimension: dcr_fee_percent {
    view_label: "Quotes/Order Forms"
    type: number
    sql: ${TABLE}.dcr_fee_percent ;;
    value_format_name: percent_1
  }

  dimension: dcr_fee_type {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}.dcr_fee_type ;;
  }

  dimension: ic_contract_type {
    view_label: "Quotes/Order Forms"
    type: string
    sql: ${TABLE}.ic_contract_type ;;
  }

  dimension: product_code_grouped {
    type: string
    sql: case when ${product_code} in ('MOB-EOR', 'MOB-SA') then 'MOB'
              when ${product_code} in ('PEO-T1', 'PEO-T2') then 'PEO'
              when ${product_code} in ('GP', 'EOR', 'IC', 'SHD', 'USP', 'ENG') then ${product_code}
        else 'OTHER' end ;;
  }

  dimension: line_item_list_price_dimension {
    label: "$ List Price Dimension"
    type: number
    sql: ${TABLE}.line_item_list_price ;;
    description: "Price the product is listed at (list_price_cpq_c in Salesforce)"
    value_format_name: usd
  }


   dimension: entity_type {
    description: "entity type on the opportunity product - (New - EOR/IC Transfer, New - New Employees, Existing Entity - Running Payroll )"
    type: string
    sql: ${TABLE}.entity_type;;
  }

  measure: num_line_items {
    label: "# Line Items"
    type: count
    drill_fields: [line_item_name, line_item_country_name]
  }

  measure: count_opportunities {
    label: "# Opportunities"
    type: count_distinct
    sql: ${opportunity_id} ;;
    description: "Count of total opportunities"
    drill_fields: [salesforce_opportunities.opportunity_name, salesforce_opportunities.opportunity_created_date, salesforce_opportunities.first_demo_date, salesforce_opportunities.sales_qualified_date, salesforce_opportunities.opportunity_close_date, salesforce_opportunities.stage_name, total_unit_price]
  }

  measure: num_sqo {
    label: "# SQO"
    type: count_distinct
    sql: ${opportunity_id} ;;
    filters: [salesforce_opportunities.sales_qualified_date: "-NULL"
    ]
    description: "Count of sales qualified opportunities"
    drill_fields: [salesforce_opportunities.opportunity_name, salesforce_opportunities.opportunity_created_date, salesforce_opportunities.first_demo_date, salesforce_opportunities.sales_qualified_date, salesforce_opportunities.opportunity_close_date, salesforce_opportunities.stage_name, total_unit_price]
  }

  measure: num_sqo_new_logo {
    label: "# SQO - New Logo"
    type: count_distinct
    sql: ${opportunity_id} ;;
    filters: [salesforce_opportunities.sales_qualified_date: "-NULL",
      opportunity_type_gtm: "new_logo"
    ]
    description: "Count of sales qualified new logo opportunities"
    drill_fields: [salesforce_opportunities.opportunity_name, salesforce_opportunities.opportunity_created_date, salesforce_opportunities.first_demo_date, salesforce_opportunities.sales_qualified_date, salesforce_opportunities.opportunity_close_date, salesforce_opportunities.stage_name, total_unit_price]
  }

  measure: num_sqo_cross_sell {
    label: "# SQO - Cross-Sell"
    type: count_distinct
    sql: ${opportunity_id} ;;
    filters: [salesforce_opportunities.sales_qualified_date: "-NULL",
      opportunity_type_gtm: "cross_sell"
    ]
    description: "Count of sales qualified cross-sell opportunities"
    drill_fields: [salesforce_opportunities.opportunity_name, salesforce_opportunities.opportunity_created_date, salesforce_opportunities.first_demo_date, salesforce_opportunities.sales_qualified_date, salesforce_opportunities.opportunity_close_date, salesforce_opportunities.stage_name, total_unit_price]
  }

  measure: num_won_opportunities {
    label: "# Won Opportunities"
    type: count_distinct
    sql: ${opportunity_id} ;;
    filters: [
      salesforce_opportunities.opportunity_won_date: "-NULL"
    ]
    description: "Count of won opportunities"
    drill_fields: [salesforce_opportunities.opportunity_name, salesforce_opportunities.opportunity_created_date, salesforce_opportunities.first_demo_date, salesforce_opportunities.sales_qualified_date, salesforce_opportunities.opportunity_close_date, salesforce_opportunities.stage_name, total_unit_price]
  }

  measure: num_decided_opportunities {
    type: count
    label: "# Decided Opportunities"
    description: "Count of Opportunities with a won/lost result"
    group_label: "Counts"
    filters: [salesforce_opportunities.opportunity_decided_date: "-NULL"]
  }

  measure: line_item_list_price {
    type: sum
    label: "$ List Price"
    sql: ${TABLE}."LINE_ITEM_LIST_PRICE" ;;
    description: "Price the product is listed at (list_price_cpq_c in Salesforce)"
    value_format_name: usd
  }

  measure: avg_list_price {
    type: number
    label: "$ Mean List Price"
    sql: ${line_item_list_price} / nullif(${num_line_items}, 0) ;;
    description: "Average list price per unit per month"
    value_format_name: usd
  }

  measure: net_price {
    type: sum
    label: "$ Net Price"
    sql: ${TABLE}."NET_PRICE" ;;
    description: "Net price paid by the customer per unit per month"
    value_format_name: usd
  }

  measure: avg_net_price {
    type: number
    label: "$ Mean Net Price"
    sql: ${net_price} / nullif(${num_line_items}, 0) ;;
    description: "Average net price paid by the customer per unit per month"
    value_format_name: usd
  }

  measure: median_net_price {
    type: median
    label: "$ Median Net Price"
    sql: ${TABLE}."NET_PRICE" ;;
    description: "Median net price paid by the customer per unit per month"
    value_format_name: usd
  }

  measure: discount {
    type: sum
    hidden: yes
    label: "$ Discount"
    sql: ${TABLE}."DISCOUNT" ;;
    description: "1 - net_price / (unit_price / duration)"
    value_format_name: usd
  }

  measure: line_item_order_form_minimum_payment {
    type: sum
    label: "$ Order Form Minimal Payment"
    sql: ${TABLE}."ORDER_FORM_MINIMUM_PAYMENT" ;;
    description: "Minimum payment for the order form"
    value_format_name: usd
  }

}

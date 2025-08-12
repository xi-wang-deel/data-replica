view: sales_crediting_bookings {
  sql_table_name:
   -- if dev -- dev_analytics.sales.sales_crediting_bookings
   -- if prod -- analytics.sales.sales_crediting_bookings
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MIGUEL_CHAMBEL' ;;
## Created date:08/06/24;;
## Updated date:06/03/25;;
## Description:'data coming from MySales Bookings';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [credited_owner_name,
      organization_id,
      company_name,
      opportunity_id,
      product_name_sfdc,
      credited_date,
      prepaid_contract_ids,
      total_commitment_usd,
      year_1,
      year_2,
      year_3,
      year_4,
      year_5]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: my_sales_booking_id {
    group_label: "IDs"
    label: "My Sales Booking ID"
    primary_key: yes
    type: string
    sql: ${TABLE}.my_sales_booking_id ;;
    description: "MySales Booking ID"
  }

  dimension: credit_id {
    group_label: "IDs"
    label: "Credit ID"
    type: string
    sql: ${TABLE}.credit_id ;;
    description: "Credit ID"
  }

  dimension: is_credited {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_credited ;;
    description: "If the credit status is true and is in the primary territory, then true."
  }

  dimension: is_signed {
    group_label: "Booleans"
    type: yesno
    sql:  coalesce(${TABLE}.is_signed,false) = true  ;;
    description: "Checks if the contract linked to this credit is signed"
  }

  dimension: is_synced {
    group_label: "Booleans"
    type: yesno
    sql:  coalesce(${TABLE}.is_synced,false) = true  ;;
    description: "True if the contract comes from an order form."
  }

  dimension: is_payment_initiated {
    group_label: "Booleans"
    type: yesno
    sql: coalesce(${TABLE}.is_payment_initiated,false) = true ;;
    description: "True if the contract in the order form has a payment date."
  }

  dimension: has_valid_contract {
    group_label: "Booleans"
    type: yesno
    sql:  coalesce(${TABLE}.has_valid_contract,false) = true  ;;
    description: "True if the contract in the order form is considered valid (not cancelled or terminated)."
  }

  dimension: crediting_month {
    hidden: yes #already in the credited date
    type: string
    sql: ${TABLE}.crediting_month ;;
    description: "Month of the crediting event"
  }

  dimension: organization_id {
    group_label: "IDs"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID of the credited organization"
    link: {
      label: "See it in Admin"
      url: "https://admin.deel.network/organizations/{{ value }}/overview"
    }
  }

  dimension: company_name {
    group_label: "Organization"
    type: string
    sql: ${TABLE}.company_name ;;
    description: "Name of the credited organization"
  }

  dimension: opportunity_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.opportunity_id ;;
    description: "Opportunity ID associated with the Order Form"
    link: {
      label: "See it in Salesforce"
      url: "https://deel.lightning.force.com/{{ value }}"
    }
  }

  dimension: prepaid_contract_ids {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.prepaid_contract_ids ;;
    description: "Lists the prepaid contract IDs linked to the order form."
  }

  dimension: crediting_owner_type {
    group_label: "Sales Rep"
    type: string
    sql: ${TABLE}.credited_owner_type ;;
    description: "Defines the Owner type of the credit. Can be Core or Specialist."
  }

  dimension: credited_owner_id {
    group_label: "IDs"
    type: string
    sql: ${TABLE}.credited_owner_id ;;
    description: "SFDC Id of the credit owner"
  }

  dimension: quote_payment_frequency {
    group_label: "Quote"
    type: string
    sql: ${TABLE}.quote_payment_frequency ;;
    description: "Payment Frenquency of the quote linked to the credit."
  }

  dimension: product_name_sfdc {
    group_label: "Product"
    type: string
    sql: ${TABLE}.product_name_sfdc ;;
    description: "Name of the Product linked to the credit. Matches the SFDC product names."
  }

  dimension: product_category_comp {
    group_label: "Product"
    type: string
    sql: ${TABLE}.product_category_comp ;;
    description: "Product Category for Compensation."
  }

  dimension: product_credit_type {
    group_label: "Product"
    type: string
    sql: ${TABLE}.product_credit_type ;;
    description: "Defines the credit type per product. can be cross-sell or expansion."
  }

  dimension: is_product_sor {
    group_label: "Product"
    type: yesno
    sql: ${TABLE}.is_product_sor ;;
    description: "True if the product code matches one of the following: 'ENG', 'GP', 'PEO-T1', 'PEO-T2', 'USP'. SoR stands for system-of-record."
  }

  dimension_group: first_contract_created {
    group_label: "First Contract Created Date"
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}.first_contract_created_date ;;
    description: "Date of the first contract linked to the order form"
  }

  dimension_group: first_payment {
    group_label: "First Payment Date"
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}.first_payment_date ;;
    description: "Date of the first payment linked to the order form"
  }

  dimension_group: credited {
    group_label: "Credited Date"
    type: time
    timeframes: [date,week,month,quarter,year]
    sql: ${TABLE}.crediting_date ;;
    description: "The related crediting event date. For `CORE` owners it is the `first_payment_at` and for `SPECIALIST` owners it is the `contract_created_at` date."
  }

  dimension: year_1 {
    type: string
    sql: ${TABLE}.year_1 ;;
    description: "Amount planned for Year 1 in Order Form"
  }

  dimension: year_2 {
    type: string
    sql: ${TABLE}.year_2 ;;
    description: "Amount planned for Year 2 in Order Form"
  }

  dimension: year_3 {
    type: number
    sql: ${TABLE}.year_3 ;;
    description: "Amount planned for Year 3 in Order Form"
  }

  dimension: year_4 {
    type: number
    sql: ${TABLE}.year_4 ;;
    description: "Amount planned for Year 4 in Order Form"
  }

  dimension: year_5 {
    type: number
    sql: ${TABLE}.year_5 ;;
    description: "Amount planned for Year 5 in Order Form"
  }

  dimension: total_commitment_usd {
    hidden:  yes # already in refined as measure
    type: number
    sql: ${TABLE}.years_total ;;
    description: "Total Committed amount in Order Form"
  }

  dimension: credited_owner_name {
    group_label: "Sales Rep"
    type: string
    sql: ${TABLE}.credited_owner_name ;;
    description: "Name of the assigned crediting owner in SFDC"
  }

  dimension: credited_owner_email {
    hidden: yes
    type: string
    sql: ${TABLE}.credited_owner_email ;;
    description: "Email of the assigned crediting owner in SFDC"
  }

  dimension: credited_owner_job_title {
    group_label: "Sales Rep"
    type: string
    sql: ${TABLE}.crediting_owner_job_title ;;
    description: "Job title of the assigned crediting owner in DeelHR"
  }

  dimension: multi_year_modified_credit {
    type: string
    sql: ${TABLE}.multi_year_modified_credit ;;
    description: "Credit after the multi year modified"
  }

  dimension: multiplier {
    type: string
    sql: ${TABLE}.multiplier ;;
    description: "Product Multiplier"
  }

  dimension: modified_credit {
    type: string
    sql: ${TABLE}.modified_credit ;;
    description: "Modified credit after multiplier"
  }

  dimension: is_audited {
    group_label: "Booleans"
    type: yesno
    sql: ${TABLE}.is_audited ;;
    description: "Whether the credit has been audited"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}

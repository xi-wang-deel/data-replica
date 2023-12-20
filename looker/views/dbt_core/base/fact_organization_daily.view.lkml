view: fact_organization_daily {
  sql_table_name: dbt_core.fact_organization_daily ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:11/29/23;;
## Updated date:11/29/23;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      organization_id,
      date_date,
      business_unit
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    description: "unique key"
    primary_key: yes
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
  }

  dimension: organization_id {
    # group_label: "Organization Dimensions"
    description: "The id of each organization in the Deel platform"
    type: string
    hidden: no
    sql: ${TABLE}.organization_id ;;
  }

  dimension: account_id {
    # group_label: "Organization Dimensions"
    description: "Identifier for an account in Salesforce"
    type: string
    hidden: yes
    sql: ${TABLE}.account_id ;;
  }

  dimension: account_owner_id {
    # group_label: "Organization Dimensions"
    description: ""
    type: string
    hidden: yes
    sql: ${TABLE}.account_owner_id ;;
  }

  dimension: is_organization_active {
    group_label: "Organization Booleans"
    description: "Returns TRUE if an organization has either revenue above 0 or contracts active above 0"
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_active ;;
  }

  dimension: is_week_last_day_or_now {
    group_label: "Date Booleans"
    description: "Returns TRUE if a given day is the last day of a week or the current day"
    type: yesno
    sql: ${TABLE}.is_week_last_day_or_now ;;
  }

  dimension: is_month_last_day_or_now {
    group_label: "Date Booleans"
    description: "Returns TRUE if a given day is the last day of a month or the current day"
    type: yesno
    sql: ${TABLE}.is_month_last_day_or_now ;;
  }

  dimension: is_quarter_last_day_or_now {
    group_label: "Date Booleans"
    description: "Returns TRUE if a given day is the last day of a quarter or the current day"
    type: yesno
    sql: ${TABLE}.is_quarter_last_day_or_now ;;
  }

  dimension: is_year_last_day_or_now {
    group_label: "Date Booleans"
    description: "Returns TRUE if a given day is the last day of a year or the current day"
    type: yesno
    sql: ${TABLE}.is_year_last_day_or_now ;;
  }

  dimension_group: date {
    group_label: "Date Dimensions"
    description: "Day that the activity occurred for a given organization"
    type: time
    timeframes: [raw, hour_of_day, date, day_of_month, day_of_week, day_of_week_index, day_of_year, week, month, month_name, month_num, quarter, quarter_of_year, year]
    sql: ${TABLE}.date ;;
  }

  dimension: organization_custom_new_status {
    # group_label: "Organization Dimensions"
    description: "Custom status for an organization, dependent on first revenue date. * pre_new - prior to the date of first revenue recorded * new - within the first three months of revenue recorded * existing - activity is after the third month since the first revenue recorded"
    type: string
    sql: ${TABLE}.organization_custom_new_status ;;
  }

  dimension: business_unit {
    # group_label: "Organization Dimensions"
    description: "Business unit derived from custom mapping"
    type: string
    hidden: no
    sql: ${TABLE}.business_unit ;;
  }

  dimension: contracts_active {
    group_label: "Contract Dimensions"
    description: "Total number of contracts active for an organization"
    type: number
    hidden: yes
    sql: ${TABLE}.contracts_active ;;
  }

  dimension: terminations {
    group_label: "Contract Dimensions"
    description: "Number of contract terminations (completed) for an organization. This included both IC and EOR terminations."
    type: number
    hidden: yes
    sql: ${TABLE}.terminations ;;
  }

  dimension: terminations_addressable {
    group_label: "Contract Dimensions"
    description: "Number of terminations completed, and having a value of TRUE for is_addressable"
    type: number
    hidden: yes
    sql: ${TABLE}.terminations_addressable ;;
  }

  dimension: eor_contracts_gp_migrated {
    group_label: "Contract Dimensions"
    description: "Number of EOR contracts migrated to GP for an organization, we utilize the migration date to capture this activity"
    type: number
    hidden: yes
    sql: ${TABLE}.eor_contracts_gp_migrated ;;
  }

  dimension: engage_plugins_active {
    group_label: "Product Usage Dimensions"
    description: "Number of Deel Engage Plugins active"
    type: number
    hidden: yes
    sql: ${TABLE}.engage_plugins_active ;;
  }

  dimension: equities_created {
    group_label: "Product Usage Dimensions"
    description: "Number of Equity records created in the specified period"
    type: number
    hidden: yes
    sql: ${TABLE}.equities_created ;;
  }

  dimension: api_calls_requested {
    group_label: "Product Usage Dimensions"
    description: "Number of API calls made by an organization"
    type: number
    hidden: yes
    sql: ${TABLE}.api_calls_requested ;;
  }

  dimension: addons_active {
    group_label: "Contract Dimensions"
    description: "Number of contracts with an active Add-on for an organization"
    type: number
    hidden: yes
    sql: ${TABLE}.addons_active ;;
  }

  dimension: deel_cards_active {
    group_label: "Product Usage Dimensions"
    description: ""
    type: number
    hidden: yes
    sql: ${TABLE}.deel_cards_active ;;
  }

  dimension: deel_advances_used {
    group_label: "Product Usage Dimensions"
    description: ""
    type: number
    hidden: yes
    sql: ${TABLE}.deel_advances_used ;;
  }

  dimension: zd_tickets_created {
    group_label: "Engagement Dimensions"
    description: "Number of Zendesk tickets created for an organization"
    type: number
    hidden: yes
    sql: ${TABLE}.zd_tickets_created ;;
  }

  dimension: reviews_submitted {
    group_label: "Engagement Dimensions"
    description: "Total number of CSAT reviews recorded for an organization"
    type: number
    hidden: yes
    sql: ${TABLE}.reviews_submitted ;;
  }

  dimension: good_reviews_submitted {
    group_label: "Engagement Dimensions"
    description: "Number of Good CSAT reviews recorded for an organization"
    type: number
    hidden: yes
    sql: ${TABLE}.good_reviews_submitted ;;
  }

  dimension: bad_reviews_submitted {
    group_label: "Engagement Dimensions"
    description: "Number of Bad CSAT reviews recorded for an organization"
    type: number
    hidden: yes
    sql: ${TABLE}.bad_reviews_submitted ;;
  }

  dimension: neutral_reviews_submitted {
    group_label: "Engagement Dimensions"
    description: "Number of Nuetral CSAT reviews recorded for an organization"
    type: number
    hidden: yes
    sql: ${TABLE}.neutral_reviews_submitted ;;
  }

  dimension: invoices_paid {
    group_label: "Payment Dimensions"
    description: "Total number of invoices paid for an organization"
    type: number
    hidden: yes
    sql: ${TABLE}.invoices_paid ;;
  }

  dimension: amount_usd_paid {
    group_label: "Payment Dimensions"
    description: "Total invoice amount paid for an organization (in usd)"
    type: number
    hidden: yes
    value_format_name: currency_value_format
    sql: ${TABLE}.amount_usd_paid ;;
  }

  dimension: gmv_amount_usd {
    group_label: "GMV Dimensions"
    description: "Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid, processing, pending, and open"
    type: number
    hidden: yes
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_amount_usd ;;
  }

  dimension: gmv_paid_amount_usd {
    group_label: "GMV Dimensions"
    description: "Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid only"
    type: number
    hidden: yes
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_paid_amount_usd ;;
  }

  dimension: gmv_processing_amount_usd {
    group_label: "GMV Dimensions"
    description: "Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are processing only"
    type: number
    hidden: yes
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_processing_amount_usd ;;
  }

  dimension: gmv_pending_amount_usd {
    group_label: "GMV Dimensions"
    description: "Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are pending only"
    type: number
    hidden: yes
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_pending_amount_usd ;;
  }

  dimension: gmv_open_amount_usd {
    group_label: "GMV Dimensions"
    description: "Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are open only"
    type: number
    hidden: yes
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_open_amount_usd ;;
  }

  dimension: revenue_usd {
    group_label: "Revenue Dimensions"
    description: "Total revenue recognized for an organization"
    type: string
    hidden: yes
    value_format_name: currency_value_format
    sql: ${TABLE}.revenue_usd ;;
  }

  dimension: mrr_usd {
    group_label: "Revenue Dimensions"
    description: "Total MRR recognized for an organization, revenue where is_mrr = true"
    type: string
    hidden: yes
    value_format_name: currency_value_format
    sql: ${TABLE}.mrr_usd ;;
  }

  dimension: arr_usd {
    group_label: "Revenue Dimensions"
    description: "Total ARR recognized for an organization, revenue where is_arr = true and multiplied by 12"
    type: string
    hidden: yes
    value_format_name: currency_value_format
    sql: ${TABLE}.arr_usd ;;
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

#}

}

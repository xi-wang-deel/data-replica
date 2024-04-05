view: fact_organization_monthly {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_core.fact_organization_monthly
    -- if prod -- analytics.dbt_core.fact_organization_monthly
    ;;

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
      date_month,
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
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
  }

  dimension: organization_id {
    # group_label: "Organization Dimensions"
    description: "The id of each organization in the Deel platform"
    type: string
    sql: ${TABLE}.organization_id ;;
  }

  dimension: business_unit {
    # group_label: "Organization Dimensions"
    description: "Business unit derived from custom mapping"
    type: string
    sql: ${TABLE}.business_unit ;;
  }

  dimension_group: date {
    # group_label: "Date Dimensions"
    description: "Month that the activity occurred for a given organization"
    type: time
    timeframes: [date, month, quarter, year]
    sql: ${TABLE}.date ;;
  }

  dimension: is_organization_revenue_contributing {
    group_label: "Revenue Dimensions"
    description: "Returns TRUE if an organization had at least one contract contributing revenue in a given month"
    hidden: yes
    type: yesno
    sql: ${TABLE}.is_organization_revenue_contributing ;;
  }

  dimension: is_organization_active {
    group_label: "Organization Booleans"
    description: "Returns TRUE if an organization had either revenue above 0 or contracts active above 0 in a given month"
    hidden: yes
    type: yesno
    sql: ${TABLE}.is_organization_active ;;
  }

  dimension: organization_custom_new_status {
    # group_label: "Organization Dimensions"
    description: "Custom status for an organization, dependent on first revenue date. * pre_new - prior to the date of first revenue recorded * new - within the first three months of revenue recorded * existing - activity is after the third month since the first revenue recorded"
    type: string
    sql: ${TABLE}.organization_custom_new_status ;;
  }

  dimension: contracts_active {
    group_label: "Contract Dimensions"
    description: "Total number of contracts active for an organization"
    hidden: yes
    type: number
    sql: ${TABLE}.contracts_active ;;
  }

  dimension: terminations_executed {
    group_label: "Contract Dimensions"
    description: "Number of contract terminations (completed) for an organization. This included both IC and EOR terminations."
    hidden: yes
    type: number
    sql: ${TABLE}.terminations_executed ;;
  }

  dimension: terminations_addressable_executed {
    group_label: "Contract Dimensions"
    description: "Number of terminations completed, and having a value of TRUE for is_addressable"
    hidden: yes
    type: number
    sql: ${TABLE}.terminations_addressable_executed ;;
  }

  dimension: eor_contracts_gp_migrated {
    group_label: "Contract Dimensions"
    description: "Number of EOR contracts migrated to GP for an organization, we utilize the migration date to capture this activity"
    hidden: yes
    type: number
    sql: ${TABLE}.eor_contracts_gp_migrated ;;
  }

  dimension: addons_active {
    group_label: "Contract Dimensions"
    description: "Number of contracts with an active Benefits Add-on for an organization"
    hidden: yes
    type: number
    sql: ${TABLE}.addons_active ;;
  }

  dimension: equities_created {
    group_label: "Product Usage Dimensions"
    description: "Number of Equity records created in the specified period"
    hidden: yes
    type: number
    sql: ${TABLE}.equities_created ;;
  }

  dimension: engage_plugins_active {
    group_label: "Product Usage Dimensions"
    description: "Number of Deel Engage Plugins active"
    hidden: yes
    type: number
    sql: ${TABLE}.engage_plugins_active ;;
  }

  dimension: deel_cards_active {
    group_label: "Product Usage Dimensions"
    description: ""
    hidden: yes
    type: number
    sql: ${TABLE}.deel_cards_active ;;
  }

  dimension: deel_advances_used {
    group_label: "Product Usage Dimensions"
    description: ""
    hidden: yes
    type: number
    sql: ${TABLE}.deel_advances_used ;;
  }

  dimension: api_calls_requested {
    group_label: "Product Usage Dimensions"
    description: "Number of API calls made by an organization"
    hidden: yes
    type: number
    sql: ${TABLE}.api_calls_requested ;;
  }

  dimension: zd_tickets_created {
    group_label: "Engagement Dimensions"
    description: "Number of Zendesk tickets created for an organization"
    hidden: yes
    type: number
    sql: ${TABLE}.zd_tickets_created ;;
  }

  dimension: reviews_submitted {
    group_label: "Engagement Dimensions"
    description: "Total number of CSAT reviews recorded for an organization"
    hidden: yes
    type: number
    sql: ${TABLE}.reviews_submitted ;;
  }

  dimension: good_reviews_submitted {
    group_label: "Engagement Dimensions"
    description: "Number of Good CSAT reviews recorded for an organization"
    hidden: yes
    type: number
    sql: ${TABLE}.good_reviews_submitted ;;
  }

  dimension: bad_reviews_submitted {
    group_label: "Engagement Dimensions"
    description: "Number of Bad CSAT reviews recorded for an organization"
    hidden: yes
    type: number
    sql: ${TABLE}.bad_reviews_submitted ;;
  }

  dimension: neutral_reviews_submitted {
    group_label: "Engagement Dimensions"
    description: "Number of Nuetral CSAT reviews recorded for an organization"
    hidden: yes
    type: number
    sql: ${TABLE}.neutral_reviews_submitted ;;
  }

  dimension: invoices_paid {
    group_label: "Payment Dimensions"
    description: "Total number of invoices paid for an organization"
    hidden: yes
    type: number
    sql: ${TABLE}.invoices_paid ;;
  }

  dimension: amount_usd_paid {
    group_label: "Payment Dimensions"
    description: "Total invoice amount paid for an organization (in usd)"
    hidden: yes
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.amount_usd_paid ;;
  }

  dimension: gmv_amount_usd {
    group_label: "GMV Dimensions"
    description: "Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid, processing, pending, and open"
    hidden: yes
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_amount_usd ;;
  }

  dimension: gmv_paid_amount_usd {
    group_label: "GMV Dimensions"
    description: "Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid only"
    hidden: yes
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_paid_amount_usd ;;
  }

  dimension: gmv_processing_amount_usd {
    group_label: "GMV Dimensions"
    description: "Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are processing only"
    hidden: yes
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_processing_amount_usd ;;
  }

  dimension: gmv_pending_amount_usd {
    group_label: "GMV Dimensions"
    description: "Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are pending only"
    hidden: yes
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_pending_amount_usd ;;
  }

  dimension: gmv_open_amount_usd {
    group_label: "GMV Dimensions"
    description: "Total amount (USD) of Gross Merchandise Value for an organization, considering invoices that are open only"
    hidden: yes
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_open_amount_usd ;;
  }

  dimension: revenue_usd {
    group_label: "Revenue Dimensions"
    description: "Total revenue recognized for an organization"
    hidden: yes
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.revenue_usd ;;
  }

  dimension: mrr_usd {
    group_label: "Revenue Dimensions"
    description: "Total MRR recognized for an organization, revenue where is_mrr = true"
    hidden: yes
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.mrr_usd ;;
  }

  dimension: arr_usd {
    group_label: "Revenue Dimensions"
    description: "Total ARR recognized for an organization, revenue where is_arr = true and multiplied by 12"
    hidden: yes
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.arr_usd ;;
  }

  dimension: contracts_revenue_contributing {
    group_label: "Revenue Dimensions"
    description: "Number of contracts that generated revenue above $0 in a given month"
    hidden: yes
    type: number
    sql: ${TABLE}.contracts_revenue_contributing ;;
  }

#}

##################
#--- Churn Dimensions---#
##################

#{

  dimension: is_organization_qual_1m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_qual_1m ;;
  }

  dimension: is_organization_retained_1m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_retained_1m ;;
  }

  dimension: is_organization_churn_1m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_churn_1m ;;
  }

  dimension: is_organization_new_1m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_new_1m ;;
  }

  dimension: is_organization_qual_3m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_qual_3m ;;
  }

  dimension: is_organization_retained_3m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_retained_3m ;;
  }

  dimension: is_organization_churn_3m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_churn_3m ;;
  }

  dimension: is_organization_new_3m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_new_3m ;;
  }

  dimension: is_organization_qual_12m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_qual_12m ;;
  }

  dimension: is_organization_retained_12m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_retained_12m ;;
  }

  dimension: is_organization_churn_12m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_churn_12m ;;
  }

  dimension: is_organization_new_12m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_new_12m ;;
  }

  dimension: is_organization_new_or_returning_1m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_new_or_returning_1m ;;
  }

  dimension: is_organization_new_or_returning_3m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_new_or_returning_3m ;;
  }

  dimension: is_organization_new_or_returning_12m {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_organization_new_or_returning_12m ;;
  }

#}

}

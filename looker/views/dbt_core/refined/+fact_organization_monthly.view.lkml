include: "/looker/views/dbt_core/base/fact_organization_monthly.view.lkml"

view: +fact_organization_monthly {

##################
#----CORE MEASURES----#
##################

#{

  measure: count_contracts_active {
    group_label: "Contract Measures"
    description: "Count of contracts active for an organization"
    type: sum
    sql: ${TABLE}.contracts_active ;;
    drill_fields: [detail*, count_contracts_active]
  }

  measure: count_terminations_executed {
    group_label: "Contract Measures"
    description: "Count of contract terminations (completed) for an organization. This included both IC and EOR terminations."
    type: sum
    sql: ${TABLE}.terminations_executed ;;
  }

  measure: count_terminations_addressable_executed {
    group_label: "Contract Measures"
    description: "Count of terminations completed, and having a value of TRUE for is_addressable"
    type: sum
    sql: ${TABLE}.terminations_addressable_executed ;;
  }

  measure: count_eor_contracts_gp_migrated {
    group_label: "Contract Measures"
    description: "Count of EOR contracts migrated to GP for an organization, we utilize the migration date to capture this activity"
    type: sum
    sql: ${TABLE}.eor_contracts_gp_migrated ;;
  }

  measure: count_addons_active {
    group_label: "Contract Measures"
    description: "Count of contracts with an active Benefits Add-on for an organization"
    type: sum
    sql: ${TABLE}.addons_active ;;
  }

  measure: count_equities_created {
    group_label: "Product Usage Measures"
    description: "Count of Equity records created in the specified period"
    type: sum
    sql: ${TABLE}.equities_created ;;
  }

  measure: count_engage_plugins_active {
    group_label: "Product Usage Measures"
    description: "Count of Deel Engage Plugins active"
    type: sum
    sql: ${TABLE}.engage_plugins_active ;;
  }

  measure: count_deel_cards_active {
    group_label: "Product Usage Measures"
    description: ""
    type: sum
    sql: ${TABLE}.deel_cards_active ;;
  }

  measure: count_deel_advances_used {
    group_label: "Product Usage Measures"
    description: ""
    type: sum
    sql: ${TABLE}.deel_advances_used ;;
  }

  measure: count_api_calls_requested {
    group_label: "Product Usage Measures"
    description: "Count of API calls made by an organization"
    type: sum
    sql: ${TABLE}.api_calls_requested ;;
  }

  measure: count_zd_tickets_created {
    group_label: "Engagement Measures"
    description: "Count of Zendesk tickets created for an organization"
    type: sum
    sql: ${TABLE}.zd_tickets_created ;;
  }

  measure: count_reviews_submitted {
    group_label: "Engagement Measures"
    description: "Count total number of CSAT reviews recorded for an organization"
    type: sum
    sql: ${TABLE}.reviews_submitted ;;
  }

  measure: count_good_reviews_submitted {
    group_label: "Engagement Measures"
    description: "Count of Good CSAT reviews recorded for an organization"
    type: sum
    sql: ${TABLE}.good_reviews_submitted ;;
  }

  measure: count_bad_reviews_submitted {
    group_label: "Engagement Measures"
    description: "Count of Bad CSAT reviews recorded for an organization"
    type: sum
    sql: ${TABLE}.bad_reviews_submitted ;;
  }

  measure: count_neutral_reviews_submitted {
    group_label: "Engagement Measures"
    description: "Count of Nuetral CSAT reviews recorded for an organization"
    type: sum
    sql: ${TABLE}.neutral_reviews_submitted ;;
  }

  measure: count_invoices_paid {
    group_label: "Payment Measures"
    description: "Count of invoices paid for an organization"
    type: sum
    sql: ${TABLE}.invoices_paid ;;
  }

  measure: sum_amount_usd_paid {
    group_label: "Payment Measures"
    description: "Sum of the invoice amount paid for an organization (in usd)"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.amount_usd_paid ;;
  }

  measure: sum_gmv_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid, processing, pending, and open"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_amount_usd ;;
  }

  measure: sum_gmv_paid_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are paid only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_paid_amount_usd ;;
  }

  measure: sum_gmv_processing_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are processing only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_processing_amount_usd ;;
  }

  measure: sum_gmv_pending_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are pending only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_pending_amount_usd ;;
  }

  measure: sum_gmv_open_amount_usd {
    group_label: "GMV Measures"
    description: "Sum of amount (USD) of Gross Merchandise Value for an organization, considering invoices that are open only"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_open_amount_usd ;;
  }

  measure: sum_revenue_usd {
    group_label: "Revenue Measures"
    description: "Sum of revenue recognized for an organization"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.revenue_usd ;;
    drill_fields: [detail*, sum_revenue_usd]
  }

  measure: sum_mrr_usd {
    group_label: "Revenue Measures"
    description: "Sum of MRR recognized for an organization, revenue where is_mrr = true"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.mrr_usd ;;
  }

  measure: sum_arr_usd {
    group_label: "Revenue Measures"
    description: "Sum of ARR recognized for an organization, revenue where is_arr = true and multiplied by 12"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.arr_usd ;;
  }

  measure: sum_mrr_usd_prev_1m {
    group_label: "Revenue Measures"
    description: "Sum of MRR recognized for an organization 1 month prior to the given month"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.mrr_usd_prev_1m ;;
    drill_fields: [detail*, sum_mrr_usd, sum_mrr_usd_prev_1m]
  }

  measure: sum_mrr_usd_prev_12m {
    group_label: "Revenue Measures"
    description: "Sum of MRR recognized for an organization 12 months prior to the given month"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.mrr_usd_prev_12m ;;
    drill_fields: [detail*, sum_mrr_usd, sum_mrr_usd_prev_12m]
  }

  measure: sum_mrr_usd_qual_12m {
    group_label: "Revenue Measures"
    description: "Sum of MRR recognized for an organization that had revenue recognized 12 months prior to the given month"
    value_format_name: currency_value_format
    type: sum
    sql: ${TABLE}.mrr_usd_qual_12m ;;
    drill_fields: [detail*, sum_mrr_usd, sum_mrr_usd_qual_12m]

  }

  measure: sum_mrr_usd_qual_1m {
    group_label: "Revenue Measures"
    description: "Sum of MRR recognized for an organization that had revenue recognized 1 month prior to the given month"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.mrr_usd_qual_1m ;;
    drill_fields: [detail*, sum_mrr_usd, sum_mrr_usd_qual_1m]

  }

  measure: net_revenue_retention_1m {
    group_label: "Revenue Measures"
    description: "Percent of revenue retention for a monthly cohort; mean for organizations with revenue last month, what is their current retention rate"
    type: number
    value_format_name: percent_2
    sql: ${sum_mrr_usd_qual_1m} / nullif(${sum_mrr_usd_prev_1m}, 0) ;;
    drill_fields: [detail*, sum_mrr_usd, sum_mrr_usd_prev_1m, sum_mrr_usd_qual_1m, net_revenue_retention_1m]
    }

  measure: net_revenue_retention_12m {
    group_label: "Revenue Measures"
    description: "Percent of revenue retention for a yearly cohort; meaning for organizations with revenue 12 months ago, what is their current retention rate"
    type: number
    value_format_name: percent_2
    sql: ${sum_mrr_usd_qual_12m} / nullif(${sum_mrr_usd_prev_12m}, 0) ;;
    drill_fields: [detail*, sum_mrr_usd, sum_mrr_usd_prev_12m, sum_mrr_usd_qual_12m, net_revenue_retention_12m]
    }

  measure: count_organizations_revenue_contributing {
    group_label: "Revenue Measures"
    description: "Count of organizations that had at least one contract contributing revenue in a given month"
    filters: [is_organization_revenue_contributing: "Yes"]
    type: count_distinct
    sql: ${organization_id} ;;
  }

  measure: count_contracts_revenue_contributing {
    group_label: "Revenue Measures"
    description: "Sum of contracts that generated revenue above $0 in a given month"
    type: sum
    sql: ${TABLE}.contracts_revenue_contributing ;;
  }

  measure: count_orgs_active {
    group_label: "Revenue Measures"
    description: "Count of organizations that had either revenue above $0 or an active contract - counted per month"
    filters: [is_organization_active: "Yes"]
    type: count_distinct
    sql: ${organization_id} ;;
  }

#}


##################
#----Dynamic Behavior ----#
##################
#{

#}


##################
#----Parameter ----#
##################
#{

#}


}

include: "/looker/views/dbt_core/base/fact_organization_monthly.view.lkml"

view: +fact_organization_monthly {

##################
#----CORE MEASURES----#
##################

#{

  measure: count_contracts_active {
    description: ""
    type: sum
    sql: ${TABLE}.contracts_active ;;
  }

  measure: count_terminations_executed {
    description: ""
    type: sum
    sql: ${TABLE}.terminations_executed ;;
  }

  measure: count_terminations_addressable_executed {
    description: ""
    type: sum
    sql: ${TABLE}.terminations_addressable_executed ;;
  }

  measure: count_eor_contracts_gp_migrated {
    description: ""
    type: sum
    sql: ${TABLE}.eor_contracts_gp_migrated ;;
  }

  measure: count_addons_active {
    description: ""
    type: sum
    sql: ${TABLE}.addons_active ;;
  }

  measure: count_equities_created {
    description: ""
    type: sum
    sql: ${TABLE}.equities_created ;;
  }

  measure: count_engage_plugins_active {
    description: ""
    type: sum
    sql: ${TABLE}.engage_plugins_active ;;
  }

  measure: count_deel_cards_active {
    description: ""
    type: sum
    sql: ${TABLE}.deel_cards_active ;;
  }

  measure: count_deel_advances_used {
    description: ""
    type: sum
    sql: ${TABLE}.deel_advances_used ;;
  }

  measure: count_api_calls_requested {
    description: ""
    type: sum
    sql: ${TABLE}.api_calls_requested ;;
  }

  measure: count_zd_tickets_created {
    description: ""
    type: sum
    sql: ${TABLE}.zd_tickets_created ;;
  }

  measure: count_reviews_submitted {
    description: ""
    type: sum
    sql: ${TABLE}.reviews_submitted ;;
  }

  measure: count_good_reviews_submitted {
    description: ""
    type: sum
    sql: ${TABLE}.good_reviews_submitted ;;
  }

  measure: count_bad_reviews_submitted {
    description: ""
    type: sum
    sql: ${TABLE}.bad_reviews_submitted ;;
  }

  measure: count_neutral_reviews_submitted {
    description: ""
    type: sum
    sql: ${TABLE}.neutral_reviews_submitted ;;
  }

  measure: count_invoices_paid {
    description: ""
    type: sum
    sql: ${TABLE}.invoices_paid ;;
  }

  measure: sum_amount_usd_paid {
    description: ""
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.amount_usd_paid ;;
  }

  measure: sum_gmv_amount_usd {
    description: ""
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_amount_usd ;;
  }

  measure: sum_gmv_paid_amount_usd {
    description: ""
    value_format_name: currency_value_format
    type: sum
    sql: ${TABLE}.gmv_paid_amount_usd ;;
  }

  measure: sum_gmv_processing_amount_usd {
    description: ""
    value_format_name: currency_value_format
    type: sum
    sql: ${TABLE}.gmv_processing_amount_usd ;;
  }

  measure: sum_gmv_pending_amount_usd {
    description: ""
    type: sum
    sql: ${TABLE}.gmv_pending_amount_usd ;;
  }

  measure: sum_gmv_open_amount_usd {
    description: ""
    value_format_name: currency_value_format
    type: sum
    sql: ${TABLE}.gmv_open_amount_usd ;;
  }

  measure: sum_revenue_usd {
    description: ""
    value_format_name: currency_value_format
    type: sum
    sql: ${TABLE}.revenue_usd ;;
  }

  measure: sum_mrr_usd {
    description: ""
    value_format_name: currency_value_format
    type: sum
    sql: ${TABLE}.mrr_usd ;;
  }

  measure: sum_arr_usd {
    description: ""
    value_format_name: currency_value_format
    type: sum
    sql: ${TABLE}.arr_usd ;;
  }

  measure: count_organizations_revenue_contributing {
    description: ""
    filters: [is_organizations_revenue_contributing: "Yes"]
    type: count_distinct
    sql: ${organization_id} ;;
  }

  measure: count_contracts_revenue_contributing {
    description: ""
    type: sum
    sql: ${TABLE}.revenue_contributing_contracts ;;
  }

  measure: count_orgs_active {
    description: ""
    filters: [is_organizations_active: "Yes"]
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

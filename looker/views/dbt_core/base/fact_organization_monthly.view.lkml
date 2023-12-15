view: fact_organization_monthly {
  sql_table_name: dbt_core.fact_organization_monthly ;;

  dimension: organization_id {
    description: ""
    type: string
    sql: ${TABLE}.organization_id ;;
  }

  dimension: business_unit {
    description: ""
    type: string
    sql: ${TABLE}.business_unit ;;
  }

  dimension_group: date {
    description: "The date when each user last ordered"
    type: time
    timeframes: [date, month, quarter, year]
    sql: ${TABLE}.date ;;
  }

  dimension: is_organizations_revenue_contributing {
    description: ""
    hidden: yes
    type: yesno
    sql: ${TABLE}.revenue_contributing_contracts > 0 ;;
  }

  dimension: is_organizations_active {
    description: ""
    type: yesno
    sql: ${TABLE}.is_organizations_active ;;
  }

  dimension: contracts_active {
    description: ""
    type: number
    sql: ${TABLE}.contracts_active ;;
  }

  dimension: terminations_executed {
    description: ""
    type: number
    sql: ${TABLE}.terminations_executed ;;
  }

  dimension: terminations_addressable_executed {
    description: ""
    type: number
    sql: ${TABLE}.terminations_addressable_executed ;;
  }

  dimension: eor_contracts_gp_migrated {
    description: ""
    type: number
    sql: ${TABLE}.eor_contracts_gp_migrated ;;
  }

  dimension: addons_active {
    description: ""
    type: number
    sql: ${TABLE}.addons_active ;;
  }

  dimension: equities_created {
    description: ""
    type: number
    sql: ${TABLE}.equities_created ;;
  }

  dimension: engage_plugins_active {
    description: ""
    type: number
    sql: ${TABLE}.engage_plugins_active ;;
  }

  dimension: deel_cards_active {
    description: ""
    type: number
    sql: ${TABLE}.deel_cards_active ;;
  }

  dimension: deel_advances_used {
    description: ""
    type: number
    sql: ${TABLE}.deel_advances_used ;;
  }

  dimension: api_calls_requested {
    description: ""
    type: number
    sql: ${TABLE}.api_calls_requested ;;
  }

  dimension: zd_tickets_created {
    description: ""
    type: number
    sql: ${TABLE}.zd_tickets_created ;;
  }

  dimension: reviews_submitted {
    description: ""
    type: number
    sql: ${TABLE}.reviews_submitted ;;
  }

  dimension: good_reviews_submitted {
    description: ""
    type: number
    sql: ${TABLE}.good_reviews_submitted ;;
  }

  dimension: bad_reviews_submitted {
    description: ""
    type: number
    sql: ${TABLE}.bad_reviews_submitted ;;
  }

  dimension: neutral_reviews_submitted {
    description: ""
    type: number
    sql: ${TABLE}.neutral_reviews_submitted ;;
  }

  dimension: invoices_paid {
    description: ""
    type: number
    sql: ${TABLE}.invoices_paid ;;
  }

  dimension: amount_usd_paid {
    description: ""
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.amount_usd_paid ;;
  }

  dimension: gmv_amount_usd {
    description: ""
    type: number
    value_format_name: currency_value_format
    sql: ${TABLE}.gmv_amount_usd ;;
  }

  dimension: gmv_paid_amount_usd {
    description: ""
    value_format_name: currency_value_format
    type: number
    sql: ${TABLE}.gmv_paid_amount_usd ;;
  }

  dimension: gmv_processing_amount_usd {
    description: ""
    value_format_name: currency_value_format
    type: number
    sql: ${TABLE}.gmv_processing_amount_usd ;;
  }

  dimension: gmv_pending_amount_usd {
    description: ""
    type: number
    sql: ${TABLE}.gmv_pending_amount_usd ;;
  }

  dimension: gmv_open_amount_usd {
    description: ""
    value_format_name: currency_value_format
    type: number
    sql: ${TABLE}.gmv_open_amount_usd ;;
  }

  dimension: revenue_usd {
    description: ""
    value_format_name: currency_value_format
    type: number
    sql: ${TABLE}.revenue_usd ;;
  }

  dimension: mrr_usd {
    description: ""
    value_format_name: currency_value_format
    type: number
    sql: ${TABLE}.mrr_usd ;;
  }

  dimension: arr_usd {
    description: ""
    value_format_name: currency_value_format
    type: number
    sql: ${TABLE}.arr_usd ;;
  }

  dimension: contracts_revenue_contributing {
    description: ""
    type: number
    sql: ${TABLE}.revenue_contributing_contracts ;;
  }

}

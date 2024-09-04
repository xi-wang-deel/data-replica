view: new_business_attribution {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_marketing.new_business_attribution
   -- if prod -- analytics.dbt_marketing.new_business_attribution
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETTER_PREMBERG' ;;
## Created date:08/07/24;;
## Updated date:08/07/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

  dimension: product_multiplier {
    hidden: yes
    type: number
    sql: {% if primary_product_code._is_selected or primary_product_code._is_filtered
            or business_unit._is_selected or business_unit._is_filtered %}
          1
        {% else %}
          ${TABLE}.product_account_multiplier
        {% endif %} ;;
  }


  dimension: touchpoint_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.touchpoint_id ;;
    description: "Unique identifier for a touchpoint (the event of a prospect interacting with a marketing campaign)"
  }

  dimension: account_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.account_id ;;
    description: "Account ID from Salesforce"
  }

  dimension: salesforce_campaign_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.salesforce_campaign_id ;;
    description: "Campaign ID from Salesforce"
  }

  dimension: utm_medium {
    type: string
    group_label: "Traffic Source"
    sql: ${TABLE}.utm_medium ;;
  }

  dimension: utm_source {
    type: string
    group_label: "Traffic Source"
    sql: ${TABLE}.utm_source ;;
  }

  dimension: utm_campaign {
    type: string
    group_label: "Traffic Source"
    sql: ${TABLE}.utm_campaign ;;
  }

  dimension: utm_content {
    type: string
    group_label: "Traffic Source"
    sql: ${TABLE}.utm_content ;;
  }

  dimension: utm_term {
    type: string
    group_label: "Traffic Source"
    sql: ${TABLE}.utm_term ;;
  }

  dimension: utm_place {
    type: string
    group_label: "Traffic Source"
    sql: ${TABLE}.utm_place ;;
  }

  dimension: salesforce_campaign_name {
    type: string
    group_label: "Traffic Source"
    sql: ${TABLE}.salesforce_campaign_name ;;
  }

  dimension: touchpoint_source {
    type: string
    sql: ${TABLE}.touchpoint_source ;;
  }

  dimension: business_unit {
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "Business Unit based on the opportunity's line items"
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "Primary Product code based on the opportunity's line items"
  }

  dimension: account_multiplier {
    type: number
    hidden: yes
    sql: ${TABLE}.account_multiplier ;;
    description: "% of accounts attributed to the touchpoint in question, according to an even touch attribution model (i.e. all an account's
    touchpoints will get the same share, so 1 / # touchpoints)"
  }

  dimension: product_account_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}.product_account_multiplier ;;
    description: "1 / number of product line items for new business opportunities under the account in question, used to be able to sum
    non-additive Conversions in our account level attribution models"
  }

  dimension_group: touched {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.touched_at ;;
    description: "The time the user was influenced by the campaign in question"
  }

  dimension_group: first_contact_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_contact_created_at ;;
    description: "Timestamp when the account's first contact was created"
  }

  dimension_group: first_opportunity_created {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_opportunity_created_at ;;
    description: "Timestamp when the account's first New Business opportunity was created"
  }

  dimension_group: first_sales_qualified {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_sales_qualified_date ;;
    description: "Timestamp when the account's first New Business opportunity becomes sales qualified"
  }

##################
#----MEASURES----#
##################

  measure: accounts_marketing_qualified {
    type: sum
    group_label: "Conversions"
    sql: ${TABLE}.accounts_marketing_qualified * ${account_multiplier} * ${product_multiplier} ;;
    description: "The number of accounts with at least one marketing qualified contact"
    value_format_name: decimal_0
  }

  measure: accounts_demo_occurred {
    type: sum
    group_label: "Conversions"
    sql: ${TABLE}.accounts_demo_occurred * ${account_multiplier} * ${product_multiplier} ;;
    description: "The number of accounts with at least one demo occurred contact    "
    value_format_name: decimal_0
  }

  measure: accounts_sales_ready {
    type: sum
    group_label: "Conversions"
    sql: ${TABLE}.accounts_sales_ready * ${account_multiplier} * ${product_multiplier} ;;
    description: "The number of accounts with at least one sales ready contact    "
    value_format_name: decimal_0
  }

  measure: accounts_sales_working {
    type: sum
    group_label: "Conversions"
    sql: ${TABLE}.accounts_sales_working * ${account_multiplier} * ${product_multiplier} ;;
    description: "The number of accounts with at least one sales working contact  "
    value_format_name: decimal_0
  }

  measure: accounts_sales_qualified {
    type: sum
    group_label: "Conversions"
    sql: ${TABLE}.accounts_sales_qualified * ${account_multiplier} * ${product_multiplier} ;;
    description: "1 if the opportunity has become sales qualified, 0 if not"
    value_format_name: decimal_0
  }

  measure: accounts_closed_won {
    type: sum
    group_label: "Conversions"
    sql: ${TABLE}.accounts_closed_won * ${account_multiplier} * ${product_multiplier} ;;
    description: "1 if the opportunity was closed won, 0 if lost or still open"
    value_format_name: decimal_0
  }

  measure: pipeline_arr_generated {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Pipeline ARR Generated"
    sql: ${TABLE}.pipeline_arr_generated * ${account_multiplier} ;;
    description: "Total attributed [$] pipeline (ARR forecast for all open + closed opportunities)"
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Estimated ARR Forecast"
    sql: ${TABLE}.estimated_arr_forecast * ${account_multiplier} ;;
    description: "Estimation of Attributed [$] Closed Won ARR forecast based on # SQO, last 30 day win rate + deal size"
    value_format_name: usd_0
  }

  measure: closed_won_arr {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Closed Won ARR"
    sql: ${TABLE}.closed_won_arr * ${account_multiplier} ;;
    description: "Attributed [$] Closed Won ARR"
    value_format_name: usd_0
  }
#}

}

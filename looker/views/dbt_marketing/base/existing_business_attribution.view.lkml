view: existing_business_attribution {
  sql_table_name:

    -- if dev -- dev_analytics.dbt_marketing.existing_business_attribution
    -- if prod -- analytics.dbt_marketing.existing_business_attribution
    ;;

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
          ${TABLE}.product_opportunity_multiplier
        {% endif %} ;;
  }

  dimension: touchpoint_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.touchpoint_id ;;
    description: "Unique identifier for a touchpoint (the event of a prospect interacting with a marketing campaign)"
  }

  dimension: opportunity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.opportunity_id ;;
    description: "Opportunity ID from Salesforce"
  }

  dimension: account_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.account_id ;;
    description: "Account ID from Salesforce"
  }

  dimension: contact_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.contact_id ;;
    description: "Contact ID from Salesforce"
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

  dimension: business_unit{
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "Business Unit based on the opportunity's line items"
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "Primary Product code based on the opportunity's line items"
  }

  dimension: opportunity_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}.opportunity_multiplier ;;
    description: "Share of the opportunity that's attributed to the touchpoint in question"
  }

  dimension: sqo_closed_won_ratio_last_month {
    hidden: yes
    type: number
    sql: ${TABLE}.sqo_closed_won_ratio_last_month ;;
    description: "Historical win rate (closed won ARR / closed ARR within last 30 days)"
  }

  dimension_group: sales_qualified {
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
    sql: ${TABLE}.sales_qualified_date ;;
    description: "Time when the opportunity was qualified by our sales team"
  }

  dimension_group: opportunity_close {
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
    sql: ${TABLE}.opportunity_close_date ;;
    description: "Time when the opportunity was closed"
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

  dimension_group: opportunity_created {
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
    sql: ${TABLE}.opportunity_created_at ;;
    description: "Time when the opportunity was created"
  }

##################
#----MEASURES----#
##################

  measure: qualified_meeting {
    type: sum
    label: "# QM"
    group_label: "Conversions"
    sql: ${TABLE}.qualified_meeting * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "Attributed qualified meetings"
    value_format_name: decimal_0
  }

  measure: sales_qualified {
    type: sum
    label: "# SQO"
    group_label: "Conversions"
    sql: ${TABLE}.sales_qualified * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "Attributed SQOs"
    value_format_name: decimal_0
  }

  measure: closed_won {
    type: sum
    label: "# Closed Won"
    group_label: "Conversions"
    sql: ${TABLE}.closed_won * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "Attributed closed won opportunities"
    value_format_name: decimal_0
  }

  measure: expected_arr {
    type: string
    label: "$ Expected ARR"
    group_label: "MRR / ARR"
    sql: ${TABLE}.expected_arr * ${opportunity_multiplier} ;;
    description: "Attributed Pipeline"
    value_format_name: usd_0
  }

  measure: estimated_closed_won_arr {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Estimated ARR Forecast"
    sql: ${TABLE}.expected_arr * ${sqo_closed_won_ratio_last_month} * ${opportunity_multiplier} ;;
    description: "Estimated closed won ARR"
    value_format_name: usd_0
  }
  }

view: salesforce_account_products {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_marketing.salesforce_account_products
   -- if prod -- analytics.dbt_marketing.salesforce_account_products
   ;;

##################
#---DIMENSIONS---#
##################

  dimension: account_product_id {
    type: string
    hidden: yes
    sql: ${TABLE}.account_product_id ;;
    description: ""
  }

  dimension: account_id {
    type: string
    sql: ${TABLE}.account_id ;;
    description: "Identifier for an account in Salesforce"
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "The product code of the primary product, as written in Salesforce's Product 2 object (e.g. EOR)"
  }

  dimension: business_unit {
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "The business unit that the primary product in question belongs to"
  }

  dimension_group: marketing_qualified {
    view_label: "Milestones"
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
    sql: ${TABLE}.marketing_qualified_date ;;
    description: "The last time the contact reached marketing_qualified status (overwritten if it happens multiple times)"
  }

  dimension_group: sales_ready {
    view_label: "Milestones"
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
    sql: ${TABLE}.sales_ready_date ;;
    description: "The first time the lead reached sales_ready status - (Sales Ready means A or B graded MQLs)
    It is casted as date because logic runs once a day"
  }

  dimension_group: sales_working {
    view_label: "Milestones"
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
    sql: ${TABLE}.sales_working_date ;;
    description: "The last time the contact reached sales_accepted (sales_working) status (overwritten if it happens multiple times)"
  }

  dimension_group: new_business_sales_qualified {
    view_label: "Milestones"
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
    sql: ${TABLE}.new_business_sales_qualified_date ;;
    description: "Date when the account first gets sales qualified for a new business opportunity for the product in question"
  }

  dimension_group: new_business_closed_won {
    view_label: "Milestones"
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
    sql: ${TABLE}.new_business_closed_won_date ;;
    description: "Date when a new business opportunity first was closed won for the product in question"
  }

  dimension_group: upsell_sales_qualified {
    view_label: "Milestones"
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
    sql: ${TABLE}.upsell_sales_qualified_date ;;
    description: "Date when the account first gets sales qualified for an upsell of the product in question (an existing business opportunity
    for a product that is also included in earlier opportunities under the same account) "
  }

  dimension_group: upsell_closed_won {
    view_label: "Milestones"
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
    sql: ${TABLE}.upsell_closed_won_date ;;
    description: "Date when an upsell opportunity first gets closed won the product in question (an existing business opportunity
    for a product that is also included in earlier opportunities under the same account)"
  }

  dimension_group: cross_sell_sales_qualified {
    view_label: "Milestones"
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
    sql: ${TABLE}.cross_sell_sales_qualified_date ;;
    description: "Date when the account first gets sales qualified for a cross-sell of the product in question (an existing business opportunity
    for a product that is not included in earlier opportunities under the same account)"
  }

  dimension_group: cross_sell_closed_won {
    view_label: "Milestones"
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
    sql: ${TABLE}.cross_sell_closed_won_date ;;
    description: "Date when a cross-sell opportunity first gets closed won the product in question (an existing business opportunity
    for a product that is not included in earlier opportunities under the same account)"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: num_account_products {
    type: count
    label: "# Account Products"
    description: "Number of unique account + product combinations"
  }

}

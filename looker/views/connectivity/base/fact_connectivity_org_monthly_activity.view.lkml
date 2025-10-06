view: fact_connectivity_org_monthly_activity {
  sql_table_name:
    -- if dev -- dev_analytics.connectivity.fact_connectivity_org_monthly_activity
    -- if prod -- analytics.connectivity.fact_connectivity_org_monthly_activity
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:03/14/24;;
## Updated date:09/02/25;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{


#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.pk ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: product_name {
    type: string
    sql: ${TABLE}.product_name ;;
    description: "Name of the product being used e.g. `api`, `slack`, `xero`, `bamboohr` etc."
  }

  dimension: product_category {
    type: string
    sql: ${TABLE}.product_category ;;
    description: "Category to which the product belongs e.g. `accounting`, `hris`, `expense management`, `api` etc."
  }

  dimension: product_segment {
    type: string
    sql: ${TABLE}.product_segment ;;
    description: "Segment of the Connectivity product. Can be `Deel-built integration`, `Partner-built integration`, or `Deel API`."
  }

  dimension: number_of_products_used {
    type: number
    sql: ${TABLE}.number_of_products_used ;;
    description: "Count of the distinct product names used by the organization."
  }

  dimension: has_active_api_usage {
    type: yesno
    sql: ${TABLE}.has_active_api_usage ;;
    description: "Flag whether the organization has active usage of Deel API. This means the organization is directly or indirectly using API or webhook."
  }

  dimension: has_active_connectivity_usage {
    type: yesno
    sql: ${TABLE}.has_active_connectivity_usage ;;
    description: "Flag whether the organization has active usage of a Connectivity product."
  }

  dimension: has_active_deel_integration {
    type: yesno
    sql: ${TABLE}.has_active_deel_integration ;;
    description: "Flag whether the organization has active usage of a Deel-built integration."
  }

  dimension: has_active_partner_integration {
    type: yesno
    sql: ${TABLE}.has_active_partner_integration ;;
    description: "Flag whether the organization has active usage of a partner-built integration."
  }

  dimension_group: activity_month {
    type: time
    sql: ${TABLE}.activity_month ;;
    timeframes: [
      raw,
      month,
      quarter,
      year
    ]
    description: "The month of activity."
  }

  dimension: revenue_usd {
    type: number
    sql: ${TABLE}.revenue_usd ;;
    description: "Total amount of revenue we receive from our customer, measured in USD. This includes revenue from ALL revenue streams."
  }

  dimension: gmv_usd {
    type: number
    sql: ${TABLE}.gmv_usd ;;
    description: "Total amount of GMV associated with paid and processing invoices."
  }

  dimension: api_gmv_usd {
    type: number
    sql: ${TABLE}.api_gmv_usd ;;
    description: "The total transaction value handled by Deel API in USD."
  }

  dimension: gp_integration_gmv_usd {
    type: number
    sql: ${TABLE}.gp_integration_gmv_usd ;;
    description: "Total amount of GMV from the organizations activated a GP integration."
  }

  dimension: is_new_client_this_month {    
    type: yesno
    sql: ${TABLE}.is_new_client_this_month ;;
    description: "True if the org’s first invoice due month matches the current activity month."
  }

  dimension: is_new_client_last_3m {    
    type: yesno
    sql: ${TABLE}.is_new_client_last_3m ;;
    description: "True if the org became a client within the last 3 months relative to the activity month."
  }

  dimension_group: org_first_invoice_due_month {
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
    sql: ${TABLE}.org_first_invoice_due_month ;;
    description: "Month of the org’s first invoice due date."
  }

  dimension: has_ever_activated_accounting_integration {
    type: yesno
    sql: ${TABLE}.has_ever_activated_accounting_integration ;;
    description: "True if the org has ever activated at least one accounting integration."
  }
#}

##################
#----MEASURES----#
##################

#{
#}

}

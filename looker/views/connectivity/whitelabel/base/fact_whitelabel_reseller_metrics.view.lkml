view: fact_whitelabel_reseller_metrics {
  sql_table_name:
   -- if dev -- dev_analytics.connectivity.fact_whitelabel_reseller_metrics
   -- if prod -- analytics.connectivity.fact_whitelabel_reseller_metrics
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:07/22/24;;
## Updated date:10/01/24;;
## Description:' This table returns monthly metrics for potential Whitelabel resellers, including active contract counts, contract details, revenue, and ARR. ';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    type: string
    sql: ${TABLE}.pk ;;
    primary_key: yes
    hidden: yes
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension_group: reporting {
    type: time
    timeframes: [
      month,
      quarter,
      year
     ]
    sql: ${TABLE}.reporting_month ;;
    description: "The reporting month / quarter / year."
  }

  dimension_group: first_won {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_won_month ;;
    description: "Month when the organization had its first Closed Won opportunity."
  }

  dimension: client_category {
    type: string
    sql: ${TABLE}.client_category ;;
    description: "The category of Whitelabel client. Can be one of:
    'white-label reseller': organizations that are both resellers and have white-label product enabled;
    'reseller only': organizations that are resellers, but do not have white-label enabled;
    'white-label only': organizations that have white-label enabled but are not resellers"
  }

  dimension: revenue_usd {
    type: string
    sql: ${TABLE}.revenue_usd ;;
    description: "Total amount of revenue we receive from our customer, measured in USD. This includes revenue from ALL revenue streams."
  }

  dimension: arr_usd {
    type: string
    sql: ${TABLE}.arr_usd ;;
    description: "Annual Recurring Revenue (ARR) is the total money we expect to make from our subscription services in a year. It helps us understand our steady income from ongoing subscriptions, excluding one-time fees and variable charges."
  }

  dimension: count_active_contracts {
    type: number
    sql: ${TABLE}.count_active_contracts ;;
    description: "Distinct count of contracts active for an organization in a given month. This is captured across all contract types and based on a contracts activation and deactivation dates."
  }

  dimension: contract_count_details {
    type: string
    sql: ${TABLE}.contract_count_details ;;
    description: "Number of active contracts by type and month as JSON object."
  }

  dimension: arr_usd_since_first_won {
    type: string
    sql: ${TABLE}.arr_usd_since_first_won ;;
    description: "ARR in USD from the month of first Closed Won opportunity onward."
  }

  dimension: has_first_won_opportunity {
    type: yesno
    sql: ${TABLE}.has_first_won_opportunity ;;
    description: "Indicates if the organization has at least one Closed Won opportunity."
  }


  dimension: is_whitelabel_enabled {
    type: yesno
    sql: ${TABLE}.is_whitelabel_enabled ;;
    description: "Boolean whether the whitelabel feature is enabled.
    Whitelabel is about offering aspects of the Deel platform whitelabelled, enabling staffing agencies, talent marketplaces, and enterprises to quickly offer global employment capabilities to their clients."
  }

  dimension_group: whitelabel_enabled_at {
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
    sql: ${TABLE}.whitelabel_enabled_at ;;
    description: "Timestamp when the whitelabel feature was enabled."
  }

#}

}

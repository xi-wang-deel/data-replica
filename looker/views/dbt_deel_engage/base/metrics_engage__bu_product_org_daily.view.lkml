view: metrics_engage__bu_product_org_daily {
  sql_table_name:
   -- if dev -- dev_analytics.core.metrics_engage__bu_product_org_daily
   -- if prod -- analytics.core.metrics_engage__bu_product_org_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:11/26/24;;
## Updated date:11/26/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique id for a record. A surrogate key created from date, organization, and business unit, and primary product code."
  }

  dimension_group: reporting {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.reporting_date ;;
    description: "Day that the organization's engage activity occurred"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Deel organization identifier"
  }

  dimension: business_unit {
    group_label: "Core"
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "The business unit to which the organization belongs"
  }

  dimension: primary_product_code {
    group_label: "Core"
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "The primary product code of the product. Mapping done via seed (search_keywords_business_units_product_code_mapping)"
  }

  dimension: engage_performance_status {
    group_label: "Status"
    type: string
    sql: ${TABLE}.engage_performance_status ;;
    description: "The status of the Deel Engage Performance product for the organization"
  }

  dimension: engage_career_status {
    group_label: "Status"
    type: string
    sql: ${TABLE}.engage_career_status ;;
    description: "The status of the Deel Engage Career product for the organization"
  }

  dimension: engage_learning_status {
    group_label: "Status"
    type: string
    sql: ${TABLE}.engage_learning_status ;;
    description: "The status of the Deel Engage Learning product for the organization"
  }

  dimension: is_deel_engage_enabled {
    group_label: "Core"
    type: yesno
    sql: ${TABLE}.is_deel_engage_enabled ;;
    description: "Indicates whether the Deel Engage product is enabled for the organization"
  }

  dimension: total_active_worker_users_count {
    group_label: "Core"
    type: number
    sql: ${TABLE}.total_active_worker_users_count ;;
    description: "The total number of active workers within Deel Engage"
  }

  dimension: pricing_plan_fee {
    group_label: "Core"
    type: number
    sql: ${TABLE}.pricing_plan_fee ;;
    description: "The pricing for Deel Engage in dollars"
  }


 ###### ###### ###### ######
###### MEASURES ######
 ###### ###### ###### ######

  measure: count {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "Deel organization identifier"
  }

#}

}

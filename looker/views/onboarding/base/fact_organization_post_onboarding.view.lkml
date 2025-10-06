view: fact_organization_post_onboarding {
  sql_table_name:
   -- if dev -- dev_analytics.onboarding.fact_organization_post_onboarding
   -- if prod -- analytics.onboarding.fact_organization_post_onboarding
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PABLO_MARTINEZ' ;;
## Created date:08/29/25;;
## Updated date:08/29/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    primary_key: yes
    description: "Primary Key"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Unique key"
  }

  dimension: product {
    type: string
    sql: ${TABLE}.product ;;
    description: "Product associated with the metrics (e.g., primary product codes: ic, eor, gp, peo and benefits)."
  }

  dimension: active_contracts_30_days_after_onboarding {
    type: number
    sql: ${TABLE}.active_contracts_30_days_after_onboarding ;;
    description: "The number of active contracts for the product 30 days after the organization completed basic setup."
  }

  dimension: active_contracts_90_days_after_onboarding {
    type: number
    sql: ${TABLE}.active_contracts_90_days_after_onboarding ;;
    description: "The number of active contracts for the product 90 days after the organization completed basic setup."
  }

  dimension: active_contracts_180_days_after_onboarding {
    type: number
    sql: ${TABLE}.active_contracts_180_days_after_onboarding ;;
    description: "The number of active contracts for the product 180 days after the organization completed basic setup."
  }

  dimension: revenue_30_days_after_onboarding {
    type: string
    sql: ${TABLE}.revenue_30_days_after_onboarding ;;
    description: "The cumulative revenue in USD generated from the product within the first 30 days after the organization completed basic setup."
  }

  dimension: revenue_90_days_after_onboarding {
    type: string
    sql: ${TABLE}.revenue_90_days_after_onboarding ;;
    description: "The cumulative revenue in USD generated from the product within the first 90 days after the organization completed basic setup."
  }

  dimension: revenue_180_days_after_onboarding {
    type: string
    sql: ${TABLE}.revenue_180_days_after_onboarding ;;
    description: "The cumulative revenue in USD generated from the product within the first 180 days after the organization completed basic setup."
  }

  dimension: is_adopted_30_days_after_onboarding {
    type: yesno
    sql: ${TABLE}.is_adopted_30_days_after_onboarding ;;
    description: "A boolean flag indicating if the product was considered adopted by the organization 30 days after completing basic setup."
  }

  dimension: is_adopted_90_days_after_onboarding {
    type: yesno
    sql: ${TABLE}.is_adopted_90_days_after_onboarding ;;
    description: "A boolean flag indicating if the product was considered adopted by the organization 90 days after completing basic setup."
  }

  dimension: is_adopted_180_days_after_onboarding {
    type: yesno
    sql: ${TABLE}.is_adopted_180_days_after_onboarding ;;
    description: "A boolean flag indicating if the product was considered adopted by the organization 180 days after completing basic setup."
  }

  dimension: is_adopted_now {
    type: yesno
    sql: ${TABLE}.is_adopted_now ;;
    description: "A boolean flag indicating if the product is considered currently adopted by the organization."
  }

  dimension: has_ever_adopted {
    type: yesno
    sql: ${TABLE}.has_ever_adopted ;;
    description: "A boolean flag indicating if the product has ever been adopted by the organization."
  }

#}

}

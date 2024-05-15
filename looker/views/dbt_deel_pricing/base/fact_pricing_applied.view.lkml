view: fact_pricing_applied {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_pricing.fact_pricing_applied
   -- if prod -- analytics.dbt_deel_pricing.fact_pricing_applied
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 05/14/24
## Updated date: 05/14/24
## Description: Mart model that brings together pricing configurations and pricing applied log records.

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [pricing_id, creator_id, legal_entity_id, product_type, pricing_plan_name
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Primary key"
  }

  dimension: pricing_id {
    group_label: "1) Pricing Configuration"
    type: number
    sql: ${TABLE}.pricing_id ;;
    description: "The id of pricing configuration"
  }

  dimension: creator_id {
    group_label: "1) Pricing Configuration"
    type: number
    sql: ${TABLE}.creator_id ;;
    description: "Person who created the pricing"
  }

  dimension: fallback_pricing_id {
    group_label: "1) Pricing Configuration"
    type: number
    sql: ${TABLE}.fallback_pricing_id ;;
    description: ""
  }

  dimension: pricing_applied_id {
    group_label: "2) Pricing Applied Dimensions"
    type: number
    sql: ${TABLE}.pricing_applied_id ;;
    description: ""
  }

  dimension: legal_entity_id {
    group_label: "2) Pricing Applied Dimensions"
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: ""
  }

  dimension: organization_id {
    group_label: "2) Pricing Applied Dimensions"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: ""
  }

  dimension: team_id {
    group_label: "2) Pricing Applied Dimensions"
    type: number
    sql: ${TABLE}.team_id ;;
    description: ""
  }

  dimension: agreement_id {
    group_label: "2) Pricing Applied Dimensions"
    type: number
    sql: ${TABLE}.agreement_id ;;
    description: ""
  }

  dimension: description {
    group_label: "1) Pricing Configuration"
    type: string
    sql: ${TABLE}.description ;;
    description: "Friendly description of the pricing plan for display purpose"
  }

  dimension: fee_type {
    group_label: "1) Pricing Configuration"
    type: string
    sql: ${TABLE}.fee_type ;;
    description: "Type of the fee, FLAT, PER_CONTRACT, et"
  }

  dimension: type {
    group_label: "1) Pricing Configuration"
    type: string
    sql: ${TABLE}.type ;;
    description: "Type of the pricing plan, can be either PRESET or CUSTOM"
  }

  dimension: product_type {
    group_label: "1) Pricing Configuration"
    type: string
    sql: ${TABLE}.product_type ;;
    description: "Type of the product that the pricing applies, like EOR, CONTRACTOR, etc"
  }

  dimension: pricing_plan_name {
    group_label: "1) Pricing Configuration"
    type: string
    sql: ${TABLE}.pricing_plan_name ;;
    description: "Name of the pricing plan'"
  }

  dimension: pricing_plan_fee {
    group_label: "1) Pricing Configuration"
    type: number
    sql: ${TABLE}.pricing_plan_fee ;;
    description: "Fee in usd of the pricing plan"
  }

  dimension: salary_fee {
    group_label: "1) Pricing Configuration"
    type: number
    sql: ${TABLE}.salary_fee ;;
    description: ""
  }

  dimension: expires_after {
    group_label: "1) Pricing Configuration"
    type: number
    sql: ${TABLE}.expires_after ;;
    description: "Number of months when the trial period will expire"
  }

  dimension: trial_expires_after {
    group_label: "1) Pricing Configuration"
    type: number
    sql: ${TABLE}.trial_expires_after ;;
    description: "Number of months when the trial period will expire"
  }

  dimension: warranty_amount {
    group_label: "1) Pricing Configuration"
    type: number
    sql: ${TABLE}.warranty_amount ;;
    description: "Warranty amount for the pricing plan"
  }

  dimension: is_standard {
    group_label: "1) Pricing Configuration"
    type: yesno
    sql: ${TABLE}.is_standard ;;
    description: ""
  }

  dimension: was_applied {
    group_label: "2) Pricing Applied Dimensions"
    type: yesno
    sql: ${TABLE}.was_applied ;;
    description: "True if pricing was applied."
  }

  dimension_group: applied {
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
    sql: ${TABLE}.applied_at ;;
    description: ""
  }

  dimension_group: applied_updated {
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
    sql: ${TABLE}.applied_updated_at ;;
    description: ""
  }

  dimension_group: pricing_expired {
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
    sql: ${TABLE}.pricing_expired_at ;;
    description: ""
  }

  dimension_group: pricing_expires {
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
    sql: ${TABLE}.pricing_expires_at ;;
    description: ""
  }

  dimension_group: trial_expires {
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
    sql: ${TABLE}.trial_expires_at ;;
    description: ""
  }

  dimension_group: config_created {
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
    sql: ${TABLE}.config_created_at ;;
    description: "Time when pricing plan was created"
  }

  dimension_group: config_updated {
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
    sql: ${TABLE}.config_updated_at ;;
    description: "Last updated date when pricing plan was created"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}
}

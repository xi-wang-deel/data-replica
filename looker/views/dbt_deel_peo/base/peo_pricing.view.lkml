view: peo_pricing {
  sql_table_name:
   -- if dev -- dev_analytics.peo.peo_pricing
   -- if prod -- analytics.peo.peo_pricing
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'IGNACIO_CHAIA' ;;
## Created date:10/30/24;;
## Updated date:10/30/24;;
## Description:'PEO Pricing provides an overview of PEO contract pricing, including key contract details, pricing tiers, discounts, and fee information';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pricing_peo_id {
    type: number
    sql: ${TABLE}.pricing_peo_id ;;
    description: "Primary key of the PEO pricing table."
  }

  dimension: pricing_id {
    type: number
    sql: ${TABLE}.pricing_id ;;
    description: "ID of the pricing plan associated with the PEO contract."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: ""
  }

  dimension: tier {
    type: string
    sql: ${TABLE}.tier ;;
    description: "Tier or category of the PEO contract."
  }

  dimension: duration {
    type: string
    sql: ${TABLE}.duration ;;
    description: "Duration of the PEO contract."
  }

  dimension: insured_individuals {
    type: string
    sql: ${TABLE}.insured_individuals ;;
    description: "Number of insured individuals under the PEO contract."
  }

  dimension: fee_discount {
    type: number
    sql: ${TABLE}.fee_discount ;;
    description: "Discount applied to the fee."
  }

  dimension: implementation_fee {
    type: string
    sql: ${TABLE}.implementation_fee ;;
    description: "Amount of the one-time implementation fee charged per organization. This fee is applied only once and covers the initial setup and onboarding costs for a specific organization."
  }

  dimension: employee_fee {
    type: string
    sql: ${TABLE}.employee_fee ;;
    description: "Amount of the monthly fee charged per employee for **all** employees. This recurring fee covers the ongoing services provided to each employee within the organization."
  }

  dimension: physical_check_processing_fee {
    type: string
    sql: ${TABLE}.physical_check_processing_fee ;;
    description: "Amount of the monthly fee charged per employee for physical check processing, applicable only to **PEO_ONLY** employees. This fee covers the additional costs associated with handling and processing physical checks for these employees."
  }

  dimension_group: pricing_peo_efective_date {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.pricing_peo_efective_date ;;
    description: "Effective date of the PEO contract pricing."
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp when the record was created."
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp when the record was last updated."
  }

#}

}

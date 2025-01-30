view: dim_gp_treasury_pricing {
  label: "dim_gp_treasury_pricing"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.dim_gp_treasury_pricing
   -- if prod -- analytics.payroll.dim_gp_treasury_pricing
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 01/29/25;;
## Updated date: 01/29/25;;
## Description: 'Model with gp treasury fees';;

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
    description: "Table Unique Key. Concatenation of pricing_id, treasury_fee_type and breakpoint_lower_bound"
  }

  dimension: pricing_id {
    type: string
    sql: ${TABLE}.pricing_id ;;
    description: "FK for pricing table"
  }

  dimension: treasury_fee_key {
    type: string
    sql: ${TABLE}.treasury_fee_key ;;
    description: "Identifier of the treasury fee"
  }

  dimension: treasury_fee_type {
    type: string
    sql: ${TABLE}.treasury_fee_type ;;
    description: "Type of the treasury fee"
  }

  dimension: breakpoint_lower_bound {
    type: string
    sql: ${TABLE}.breakpoint_lower_bound ;;
    description: "The lower bound to apply the treasury fee for treasury prices with breakpoints"
  }

  dimension: breakpoint_upper_bound {
    type: string
    sql: ${TABLE}.breakpoint_upper_bound ;;
    description: "The upper bound to apply the treasury fee for treasury prices with breakpoints"
  }

  dimension: treasury_fee_price {
    type: number
    sql: ${TABLE}.treasury_fee_price ;;
    description: "Price of the treasury fee"
  }

#}

}

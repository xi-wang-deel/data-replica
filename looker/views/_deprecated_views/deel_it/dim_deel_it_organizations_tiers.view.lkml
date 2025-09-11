view: dim_deel_it_organizations_tiers {
  sql_table_name: 
   -- if dev -- dev_analytics.deel_it.dim_deel_it_organizations_tiers
   -- if prod -- analytics.deel_it.dim_deel_it_organizations_tiers
   ;;

##################
#---VIEW ADMIN---#
##################
    
#{

## Owner:'ALESSANDRO_BROGGIO' ;;
## Created date:07/30/25;;
## Updated date:07/30/25;;
## Description:'Dimension table that tracks organization tier changes over time. Organizations without an attached contract starts as Free tier when created and transition to Paid tier when they have active contracts. Each row represents a distinct period when an organization had a specific tier status.';;

#}

##################
#---DIMENSIONS---#
##################
    
#{
  dimension: organization_id {
    type: string
    label: "Organization ID"
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Unique identifier for the Deel IT organization."
  }

  dimension: contract_id {
    type: string
    label: "Contract ID"
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Unique identifier for the contract associated with this tier period. NULL for Free tier periods."
  }

  dimension: organization_status {
    type: string
    label: "Organization Status"
    group_label: "Organization"
    sql: ${TABLE}.organization_status ;;
    description: "Current status of the organization (e.g., 'active', 'inactive'). Indicates if the organization is operational."
  }

  dimension: organization_tier {
    type: string
    label: "Organization Tier"
    group_label: "Organization"
    sql: ${TABLE}.organization_tier ;;
    description: "The tier status of the organization during this period: 'Free' or 'Paid'."
  }

  dimension: monthly_seat_price_amount {
    type: number
    label: "Monthly Seat Price"
    group_label: "Contract"
    sql: ${TABLE}.monthly_seat_price_amount ;;
    description: "Monthly cost per seat for the contract. NULL for Free tier periods."
  }

  dimension: paid_seats {
    type: number
    label: "Paid Seats"
    group_label: "Contract"
    sql: ${TABLE}.paid_seats ;;
    description: "Number of paid seats included in the contract. NULL for Free tier periods."
  }

  dimension: contract_term{
    type: number
    label: "Contract Term"
    group_label: "Contract"
    sql: ${TABLE}.contract_term ;;
    description: "If the organization purcahsed paid seats, for how long did they lock in this contract"
  }

  dimension_group: valid_from {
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
    sql: ${TABLE}.valid_from ;;
    description: "SCD2 field indicating when this tier period began. Same as daily_date for tier change events."
  }

  dimension_group: valid_to {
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
    sql: ${TABLE}.valid_to ;;
    description: "SCD2 field indicating when this tier period ended. NULL indicates the record is currently active."
  }

  dimension_group: organization_created {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.organization_created_date ;;
    description: "Date when the organization was first created in the Deel IT platform."
  }

  dimension_group: contract_created {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contract_created_date ;;
    description: "Date when the associated contract was created in the system."
  }

  dimension_group: contract_start {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contract_start_date ;;
    description: "Date when the contract period officially begins and the organization transitions to Paid tier."
  }

  dimension_group: contract_end {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.contract_end_date ;;
    description: "Date when the contract period ends."
  }

#}

##################
#---MEASURES---#
##################

#{

  measure: count {
    type: count
    description: "Count of organization tier records"
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count of distinct organizations"
  }

  measure: avg_monthly_seat_price {
    type: average
    sql: ${monthly_seat_price_amount} ;;
    description: "Average monthly seat price across all paid contracts"
  }

  measure: total_paid_seats {
    type: sum
    sql: ${paid_seats} ;;
    description: "Total number of paid seats across all contracts"
  }

#}

##################
#---FILTERS---#
##################

#{

  filter: is_current_tier_status {
    type: yesno
    sql: ${valid_to_date} IS NULL ;;
    description: "Filter for currently active tier periods (valid_to_date is NULL)"
  }

  filter: is_paid_tier {
    type: yesno
    sql: ${organization_tier} = 'Paid' ;;
    description: "Filter for Paid tier periods only"
  }

  filter: is_free_tier {
    type: yesno
    sql: ${organization_tier} = 'Free' ;;
    description: "Filter for Free tier periods only"
  }

#}

}
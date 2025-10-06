view: dim_deel_it_organization_status_periods {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.dim_deel_it_organization_status_periods
   -- if prod -- analytics.deel_it.dim_deel_it_organization_status_periods
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ALESSANDRO_BROGGIO' ;;
## Created date:12/19/24;;
## Updated date:12/19/24;;
## Description:'Dimension table that tracks organization status changes over time. Tracks changes in daily_migration_status and organization_tier to create historical periods. Each row represents a distinct period when an organization had specific status values. Used for analyzing organization evolution and migration progress over time.';;

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: unique_key {
    type: string
    label: "Unique Key"
    group_label: "IDs"
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key uniquely identifying each status period record"
    hidden: yes
    primary_key: yes
  }

  dimension: organization_id {
    type: string
    label: "Organization ID"
    group_label: "IDs"
    sql: ${TABLE}.organization_id ;;
    description: "Unique identifier for the Deel IT organization"
  }

  dimension: organization_uuid {
    type: string
    label: "Organization UUID"
    group_label: "IDs"
    sql: ${TABLE}.organization_uuid ;;
    description: "UUID identifier for the organization"
  }

  dimension: deel_organization_id {
    type: string
    label: "Deel Organization ID"
    group_label: "IDs"
    sql: ${TABLE}.deel_organization_id ;;
    description: "Deel platform organization identifier"
  }

  dimension: contract_id {
    type: string
    label: "Contract ID"
    group_label: "IDs"
    sql: ${TABLE}.contract_id ;;
    description: "Unique identifier for the contract associated with this status period"
  }

  dimension: daily_migration_status {
    type: string
    label: "Daily Migration Status"
    group_label: "Migration"
    sql: ${TABLE}.daily_migration_status ;;
    description: "Current migration status of the organization on this date"
  }

  dimension: organization_tier {
    type: string
    label: "Organization Tier"
    group_label: "Organization"
    sql: ${TABLE}.organization_tier ;;
    description: "Tier classification of the organization during this period"
  }

  dimension: organization_status {
    type: string
    label: "Organization Status"
    group_label: "Organization"
    sql: ${TABLE}.organization_status ;;
    description: "Overall operational status of the organization"
  }

  dimension: is_deel_it_enabled {
    type: yesno
    label: "Is Deel IT Enabled"
    group_label: "Organization"
    sql: ${TABLE}.is_deel_it_enabled ;;
    description: "Whether Deel IT functionality is enabled for this organization"
  }

  dimension: is_current {
    type: yesno
    label: "Is Current Status"
    group_label: "Status"
    sql: ${TABLE}.is_current ;;
    description: "Whether this status period is currently active (valid_to is NULL)"
  }

  dimension: first_terms_and_conditions_name {
    type: string
    label: "First Terms and Conditions"
    group_label: "Legal"
    sql: ${TABLE}.first_terms_and_conditions_name ;;
    description: "Name of the first terms and conditions accepted by the organization"
  }

  dimension: latest_terms_and_conditions_name {
    type: string
    label: "Latest Terms and Conditions"
    group_label: "Legal"
    sql: ${TABLE}.latest_terms_and_conditions_name ;;
    description: "Name of the most recent terms and conditions accepted by the organization"
  }

  dimension: monthly_seat_price_amount {
    type: number
    label: "Monthly Seat Price"
    group_label: "Contract"
    sql: ${TABLE}.monthly_seat_price_amount ;;
    description: "Monthly cost per seat for the contract during this period"
  }

  dimension: paid_seats {
    type: number
    label: "Paid Seats"
    group_label: "Contract"
    sql: ${TABLE}.paid_seats ;;
    description: "Number of paid seats included in the contract during this period"
  }

  dimension: contract_term {
    type: number
    label: "Contract Term"
    group_label: "Contract"
    sql: ${TABLE}.contract_term ;;
    description: "Duration of the contract in months during this period"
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
    description: "SCD2 field indicating when this status period began"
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
    description: "SCD2 field indicating when this status period ended. NULL indicates currently active period"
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
    description: "Date when the organization was first created in the Deel IT platform"
  }

  dimension_group: deel_it_activated {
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
    sql: ${TABLE}.deel_it_activated_at ;;
    description: "Timestamp when Deel IT was activated for this organization"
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
    description: "Date when the associated contract was created"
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
    description: "Date when the contract period officially begins"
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
    description: "Date when the contract period ends"
  }

#}

##################
#---MEASURES---#
##################

#{
  measure: count {
    type: count
    description: "Count of organization status period records"
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    description: "Count of distinct organizations"
  }

  measure: avg_monthly_seat_price {
    type: average
    sql: ${monthly_seat_price_amount} ;;
    description: "Average monthly seat price across all periods"
  }

  measure: total_paid_seats {
    type: sum
    sql: ${paid_seats} ;;
    description: "Total number of paid seats across all periods"
  }

#}

##################
#---FILTERS---#
##################

#{
  filter: is_current_status {
    type: yesno
    sql: ${is_current} ;;
    description: "Filter for currently active status periods (valid_to is NULL)"
  }

  filter: is_deel_it_enabled_filter {
    type: yesno
    sql: ${is_deel_it_enabled} ;;
    description: "Filter for organizations with Deel IT enabled"
  }

  filter: has_contract {
    type: yesno
    sql: ${contract_id} IS NOT NULL ;;
    description: "Filter for periods where organization has an active contract"
  }

#}

}

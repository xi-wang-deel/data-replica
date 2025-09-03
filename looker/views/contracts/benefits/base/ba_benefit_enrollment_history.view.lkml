view: ba_benefit_enrollment_history {
  sql_table_name:
    -- if dev -- dev_analytics.benefits.fact_ba_benefit_enrollment_history_monthly
    -- if prod -- analytics.benefits.fact_ba_benefit_enrollment_history_monthly
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:03/06/24;;
## Updated date:03/06/24;;
## Description:'This view contains information per month per contract about all offered and enrolled benefits. Data starts on August 16, 2023, and is based on snapshots.';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique key for the specific Benefit on the specific Month"
  }

  dimension: ba_contract_benefit_id {
    type: string
    sql: ${TABLE}.ba_contract_benefit_id ;;
    description: "ID of the specific benefit"
  }

  dimension: ba_benefit_provider_id {
    type: string
    sql: ${TABLE}.ba_benefit_provider_id ;;
    description: "Benefit Provider ID"
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Contract OID"
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Type of contract"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Benefit enrollment status. Logic is slightly modified from other benefits data in order to account for snapshot behavior"
  }

  dimension: country {
    type: string
    sql: ${TABLE}.country ;;
    description: "Country of contract"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency of contract"
  }

  dimension: benefit_type {
    type: string
    sql: ${TABLE}.benefit_type ;;
    description: "Type of benefit"
  }

  dimension: benefit_provider_name {
    type: string
    sql: case
            when ${TABLE}.benefit_provider_name in ('United Healthcare', 'UnitedHealthcare', 'UnitedHealthcare 2024') then 'UnitedHealthcare' --Multiple names of the same provider in Admin
            else ${TABLE}.benefit_provider_name
         end;;
    description: "Benefit Provider Name"
  }

  dimension: employee_period_contribution {
    type: number
    sql: ${TABLE}.employee_period_contribution ;;
    description: "Total contribution by employee + client for the period.
    Note: The column name is a misnomer, as this includes both employee and client contributions.
    Column name is kept as [employee] to remain consistent with existing Benefits data on Prod."
  }

  dimension: total_period_contribution {
    type: number
    sql: ${TABLE}.total_period_contribution ;;
    value_format_name: decimal_2
    description: "Total contribution by employee + client for the period. This is the actual amount expected to be paid by the
    employee + client in the currency of the contract"
  }

  dimension: total_period_contribution_usd {
    type: string
    sql: ${TABLE}.total_period_contribution_usd ;;
    value_format_name: usd
    description: "total_period_contribution converted to USD"
  }

  dimension: premium_percent {
    type: number
    value_format_name: percent_2
    sql: ${TABLE}.premium_percent ;;
    description: "Percentage of premium that Deel keeps as revenue"
  }

  dimension: revenue_share_amount {
    type: number
    sql: ${TABLE}.revenue_share_amount ;;
    value_format_name: decimal_2
    description: "Deel's revenue share, calculated as total_period_contribution * premium_percent"
  }

  dimension: revenue_share_amount_usd {
    type: number
    sql: ${TABLE}.revenue_share_amount_usd ;;
    value_format_name: usd
    description: "Deel's revenue share converted to USD, calculated as calculated as total_period_contribution_usd * premium_percent"
  }

  dimension: is_offered {
    type: yesno
    sql: ${TABLE}.is_offered ;;
    description: "Indicates if the benefit was offered by the client to the employee"
  }

  dimension: is_active {
    label: "Is active contract"
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "Indicates if the contract was active on the specified month"
  }

  dimension: is_ben_admin {
    type: yesno
    sql: ${TABLE}.is_ben_admin ;;
    description: "Flag indicating if the benefit provider is administered by Deel in BenAdmin"
  }

  dimension_group: observed {
    type: time
    sql: ${TABLE}.month ;;
    timeframes: [
      month
    ]
    description: "Month of the data snapshot"
  }

  dimension_group: estimated_enrolled_at {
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
    sql: ${TABLE}.enrolled_at ;;
    description: "Estimated enrollment date of the benefit.
    Obtained by getting the datetime of the first snapshot in which the benefit was enrolled."
  }

  dimension_group: contract_end_at {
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
    sql: ${TABLE}.contract_end_at ;;
    description: "End date of the contract"
  }

#}

}

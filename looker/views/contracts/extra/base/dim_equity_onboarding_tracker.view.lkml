view: dim_equity_onboarding_tracker {
  sql_table_name:
   -- if dev -- dev_analytics.extras.dim_equity_onboarding_tracker
   -- if prod -- analytics.extras.dim_equity_onboarding_tracker
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:05/26/25;;
## Updated date:05/26/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    group_label: "Ids"
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "PK of the table (contract_id + equity_onboarding_tracker_id)"
  }

  dimension: equity_onboarding_tracker_id {
    type: string
    group_label: "Ids"
    sql: ${TABLE}.equity_onboarding_tracker_id ;;
    description: "Id of the onboarded equity"
  }

  dimension: created_by_profile_id {
    type: number
    group_label: "Ids"
    sql: ${TABLE}.created_by_profile_id ;;
    description: "Profile id of the user who initiated this onboarding "
  }

  dimension: organization_id {
    type: number
    group_label: "Ids"
    sql: ${TABLE}.organization_id ;;
    description: "Reference to the Organization entity"
  }

  dimension: contract_id {
    type: string
    group_label: "Ids"
    sql: ${TABLE}.contract_id ;;
    description: "Reference to the Contract which the equity is created for."
  }

  dimension: status {
    type: string
    group_label: "Onboarding Tracker Info"
    sql: ${TABLE}.status ;;
    description: "Current status of the onboarding process"
  }

  dimension: current_step {
    type: string
    group_label: "Onboarding Tracker Info"
    sql: ${TABLE}.current_step ;;
    description: "Current active step in the onboarding process"
  }

  dimension: complexity_level {
    type: string
    group_label: "Onboarding Tracker Info"
    sql: ${TABLE}.complexity_level ;;
    description: "Level of the complexity of the onboarding tracker"
  }

  dimension: onboarding_source {
    type: string
    group_label: "Equity grant profile"
    sql: ${TABLE}.onboarding_source ;;
    description: "Source of onboarding the profile to Equity service. (ADMIN_ONBOARDING, SELF_ONBOARDING, CONTRACT_CREATION_ONBOARDING)"
  }

  dimension: onboarding_status {
    type: string
    group_label: "Equity grant profile"
    sql: ${TABLE}.onboarding_status ;;
    description: "Status of the Equity grant profile onboarding"
  }


  dimension: is_eor_onboarded {
    type: yesno
    group_label: "Onboarding Tracker Info"
    sql: ${TABLE}.is_eor_onboarded ;;
    description: "True if the given contract has a tied hris profile that is equity onboarded meaning that there is a record in equity_enabled_profiles that is enabled"
  }

  dimension_group: created_at {
    type: time
    group_label: "Onboarding Tracker Info"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Date when the onboarding tracker was created"
  }

  dimension_group: equity_grant_profile_created_at {
    type: time
    group_label: "Equity grant profile"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.equity_grant_profile_created_at ;;
    description: "Timestamp when the equity grant profile is created"
  }

  dimension_group: updated_at {
    type: time
    group_label: "Onboarding Tracker Info"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Date when the onboarding tracker was updated"
  }

  dimension_group: call_scheduled_at {
    type: time
    group_label: "Onboarding Tracker Info"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.call_scheduled_at ;;
    description: "The date on which the customer would like to have an onboarding call"
  }

  dimension: selected_workers {
    type: string
    group_label: "Onboarding Tracker Info"
    sql: ${TABLE}.selected_workers ;;
    description: "Temporary storage for selected workers during onboarding process, includes equity and service type preferences"
  }

  dimension: selected_signatories {
    type: string
    group_label: "Onboarding Tracker Info"
    sql: ${TABLE}.selected_signatories ;;
    description: "Temporary storage for selected signatories during onboarding process, includes client and legal entity IDs"
  }

#}

##################
#---Measures---#
##################

#{

  measure: count_contracts {
    type: count_distinct
    label: "Distinct Contract Count"
    description: "Distinct number of Contracts"
    sql: ${TABLE}.contract_id ;;
  }

  measure: count_onboarding_tracker_id {
    type: count_distinct
    label: "Distinct Onboarding Tracker Count"
    description: "Distinct number of Onboarding Trackers"
    sql: ${TABLE}.equity_onboarding_tracker_id ;;
  }

  measure: count_organizations {
    type: count_distinct
    label: "Distinct Organization Count"
    description: "Distinct number of Organizations"
    sql: ${TABLE}.organization_id ;;
  }


#}

}

view: eor_onboarding_obstacle_flags {
  sql_table_name: dbt_eor.eor_onboarding_obstacle_flags ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:11/29/23;;
## Updated date:11/29/23;;
## Description:None;;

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

  dimension: eor_contract_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.eor_contract_id ;;
    description: "EOR contract ID"
  }

  dimension: onboarding_flow_id {
    type: number
    sql: ${TABLE}.onboarding_flow_id ;;
    description: "Onboarding ID - foreign key to eor_employee_onboarding_flows"
  }

  dimension: onboarding_duration_days {
    type: number
    sql: ${TABLE}.onboarding_duration_days ;;
    value_format_name: decimal_1
    description: "Duration of onboarding - from SOW signed by client to EA countersigning by Deel."
  }

  dimension: is_ea_wet_ink_signature_required {
    type: yesno
    sql: ${TABLE}.is_ea_wet_ink_signature_required ;;
    description: "Flag (T/F) indicating whether EA require wet ink signature. Data comes from country validations."
  }

  dimension: has_redline {
    type: yesno
    sql: ${TABLE}.has_redline ;;
    description: "Flag (T/F) indicating whether redline was requested."
  }

  dimension: has_qes {
    type: yesno
    sql: ${TABLE}.has_qes ;;
    description: "Flag (T/F) indicating whether QES was required."
  }

  dimension: is_hourly {
    type: yesno
    sql: ${TABLE}.is_hourly ;;
    description: "Flag (T/F) indicating whether contract is hourly."
  }

  dimension: has_mobility_visa {
    type: yesno
    sql: ${TABLE}.has_mobility_visa ;;
    description: "Flag (T/F) indicating whether visa was required."
  }

  dimension: has_ea_client_review {
    type: yesno
    sql: ${TABLE}.has_ea_client_review ;;
    description: "Flag (T/F) indicating whether client requested EA review."
  }

  dimension: has_amendment_pre_ea {
    type: yesno
    sql: ${TABLE}.has_amendment_pre_ea ;;
    description: "Flag (T/F) indicating whether pre EA amendment was requested."
  }

  dimension: has_no_obstacles {
    type: yesno
    sql: ${TABLE}.has_no_obstacles ;;
    description: "Flag (T/F) indicating whether there were no obstacles during onboarding."
  }

  dimension: onboarding_duration_percentile_group {
    type: number
    sql: ${TABLE}.onboarding_duration_percentile_group ;;
    description: "Percentile group of onboarding duration. Buckets from 1 to 10, bucket 1: 0-10 percentile, bucket 2: 10-20 percentile etc."
  }

#}

}

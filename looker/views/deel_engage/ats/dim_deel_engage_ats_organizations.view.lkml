view: dim_deel_engage_ats_organizations {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_ats_organizations
   -- if prod -- analytics.engage.dim_deel_engage_ats_organizations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/06/25;;
## Updated date:03/06/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: organization_features_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.organization_features_id ;;
    description: "ATS Organization features ID"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "the ID of the ATS organization"
  }

  dimension: feature_id {
    type: string
    sql: ${TABLE}.feature_id ;;
    description: "Feature ID for ATS Organization features"
  }

  dimension: created_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.created_by_hris_organization_user_id ;;
    description: "ATS Organization features user id"
  }

  dimension_group: organization_feature_created_at {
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
    sql: ${TABLE}.organization_feature_created_at ;;
    description: "ATS Organization features created at timestamp"
  }

  dimension_group: organization_feature_deleted_at {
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
    sql: ${TABLE}.organization_feature_deleted_at ;;
    description: "ATS Organization features deleted timestamp"
  }

  dimension: is_candidate_consent_required {
    type: yesno
    sql: ${TABLE}.is_candidate_consent_required ;;
    description: "Boolean, whether the candidate consent is required"
  }

  dimension: candidate_id_sequence_current_value {
    type: number
    sql: ${TABLE}.candidate_id_sequence_current_value ;;
    description: "TBD"
  }

  dimension: application_id_sequence_current_value {
    type: number
    sql: ${TABLE}.application_id_sequence_current_value ;;
    description: "TBD"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "name of the ATS Organization"
  }

  dimension_group: departments_and_teams_sync_with_deel_hr_enabled_at {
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
    sql: ${TABLE}.departments_and_teams_sync_with_deel_hr_enabled_at ;;
    description: "ATS Last department and teams sync timestamp with Deel HR enabled"
  }

  dimension_group: departments_and_teams_last_synced_with_deel_hr_at {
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
    sql: ${TABLE}.departments_and_teams_last_synced_with_deel_hr_at ;;
    description: "ATS Last department and teams sync timestamp with Deel HR"
  }

  dimension_group: locations_sync_with_deel_hr_enabled_at {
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
    sql: ${TABLE}.locations_sync_with_deel_hr_enabled_at ;;
    description: "TBD"
  }

  dimension_group: locations_last_synced_with_deel_hr_at {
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
    sql: ${TABLE}.locations_last_synced_with_deel_hr_at ;;
    description: "ATS Last location sync timestamp with Deel HR"
  }

  dimension_group: org_created_at {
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
    sql: ${TABLE}.org_created_at ;;
    description: "ATS Organization created at timestamp"
  }

  dimension: slug {
    type: string
    sql: ${TABLE}.slug ;;
    description: "ATS Features Slug"
  }

  dimension: label {
    type: string
    sql: ${TABLE}.label ;;
    description: "ATS Features Label"
  }

  dimension_group: feature_created_at {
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
    sql: ${TABLE}.feature_created_at ;;
    description: "ATS Features Created at Timestamp"
  }

  dimension: dwd_type {
    type: string
    sql: ${TABLE}.dwd_type ;;
    description: "Slug to specify the type of DWD (e.g., google, msteams)"
  }

  dimension: is_dwd_enabled {
    type: yesno
    sql: ${TABLE}.is_dwd_enabled ;;
    description: "Flag to enable/disable dwd"
  }

##################
#---MEASURES---#
##################

  measure: count_organization_features {
    type: count_distinct
    sql: ${TABLE}.organization_features_id ;;
    description: "count of organization features"
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${TABLE}.organization_id ;;
    description: "count of organizations"
  }


#}

}

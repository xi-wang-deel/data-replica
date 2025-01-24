view: dim_hris_data_change_policies {
  sql_table_name:
   -- if dev -- dev_analytics.deel_hr.DIM_HRIS_DATA_CHANGE_POLICIES
   -- if prod -- analytics.deel_hr.DIM_HRIS_DATA_CHANGE_POLICIES
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO RABAJOLI' ;;
## Created date:27/11/24;;
## Updated date:27/11/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

  dimension: approval_policy_id {
    type: number
    sql: ${TABLE}."APPROVAL_POLICY_ID" ;;
  }
  dimension: created_by_profile_id {
    type: number
    sql: ${TABLE}."CREATED_BY_PROFILE_ID" ;;
    description: "Profile ID of the policy creator."
  }
  dimension: data_change_policy_description {
    type: string
    sql: ${TABLE}."DATA_CHANGE_POLICY_DESCRIPTION" ;;
  }
  dimension: data_change_policy_field {
    type: string
    sql: ${TABLE}."DATA_CHANGE_POLICY_FIELD" ;;
    description: "Fields handled by the policy."
  }
  dimension: data_change_policy_field_id {
    type: string
    primary_key: yes
    sql: ${TABLE}."DATA_CHANGE_POLICY_FIELD_ID" ;;
    description: "PK of the table, corresponds to the field the data change policy applies to."
  }
  dimension: data_change_policy_id {
    type: string
    sql: ${TABLE}."DATA_CHANGE_POLICY_ID" ;;
    description: "ID of the data change policy."
  }
  dimension: data_change_policy_name {
    type: string
    sql: ${TABLE}."DATA_CHANGE_POLICY_NAME" ;;
  }
  dimension: is_default_data_change_policy {
    type: yesno
    sql: ${TABLE}."IS_DEFAULT_DATA_CHANGE_POLICY" ;;
    description: "Flag to identify whether the policy is the default one for the organization"
  }
  dimension: is_enabled_worldwide {
    type: yesno
    sql: ${TABLE}."IS_ENABLED_WORLDWIDE" ;;
    description: "Flag to identify whether the policy is valid in all countries"
  }
  dimension: modified_by_profile_id {
    type: number
    sql: ${TABLE}."MODIFIED_BY_PROFILE_ID" ;;
    description: "Profile ID of the policy last editor."
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: updated {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."UPDATED_AT" ;;
  }

#}

##################
#---MEASURES---#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [data_change_policy_name]
  }


#}


}

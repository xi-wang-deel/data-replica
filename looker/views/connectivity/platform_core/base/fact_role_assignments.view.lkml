view: fact_role_assignments {
  sql_table_name:
   -- if dev -- dev_analytics.platform.fact_role_assignments
   -- if prod -- analytics.platform.fact_role_assignments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:01/28/25;;
## Updated date:01/28/25;;
## Description:'This model provides roles assigned to profiles across different scopes such as teams, organizations, and entities';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key with unique combination of fields"
  }

  dimension: role_id {
    type: string
    sql: ${TABLE}.role_id ;;
    description: "ID of the role."
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "ID of the user profile associated with role."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "ID of the organization associated with role."
  }

  dimension: team_id {
    type: string
    sql: ${TABLE}.team_id ;;
    description: "ID of the team (group) associated with role."
  }

  dimension: legal_entity_id {
    type: string
    sql: ${TABLE}.legal_entity_id ;;
    description: "ID of the legal entity associated with role."
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "The type of profile, e.g. client, contractor, direct_employee etc."
  }

  dimension: is_profile_org_admin {
    type: yesno
    sql: ${TABLE}.is_profile_org_admin ;;
    description: "Checks if profile is associated to an organization admin role"
  }

  dimension: role_name {
    type: string
    sql: ${TABLE}.role_name ;;
    description: "The name of the role, e.g. `Manager`, `Head of Department` or `CEO`."
  }

  dimension: role_type {
    type: string
    sql: ${TABLE}.role_type ;;
    description: "Type of the role, can be `WORKER` or `CLIENT`."
  }

  dimension: role_scope {
    type: string
    sql: ${TABLE}.role_scope ;;
    description: "Scope of the role which indicates the level of access or visibility for a user."
  }

  dimension: role_description {
    type: string
    sql: ${TABLE}.role_description ;;
    description: "Description of the role"
  }

  dimension: is_custom_role {
    type: yesno
    sql: ${TABLE}.is_custom_role ;;
    description: "Indicates if the role assigned is a custom role."
  }

  dimension: count_unique_team_roles {
    type: number
    sql: ${TABLE}.count_unique_team_roles ;;
    description: "The number of unique team roles assigned to the profile."
  }

  dimension: team_roles {
    type: string
    sql: ${TABLE}.team_roles ;;
    description: "A list of unique team roles assigned to the profile."
  }

  dimension: permission_sets {
    type: string
    sql: ${TABLE}.permission_sets ;;
    description: "The permission sets associated with the role. These are specific actions or tasks that a user is allowed to perform."
  }

  dimension_group: role_created_at {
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
    sql: ${TABLE}.role_created_at ;;
    description: "Timestamp for when the role was created."
  }

  dimension_group: role_assigned_at {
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
    sql: ${TABLE}.role_assigned_at ;;
    description: "Timemstamp for when the role is assigned."
  }

#}

  ##### MEASURES #####
  measure: count_unique_key {
    type: count_distinct
    description: "Distinct count of unique key"
    sql: ${unique_key}  ;;
  }
}

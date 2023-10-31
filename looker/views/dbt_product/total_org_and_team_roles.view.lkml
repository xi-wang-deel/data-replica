view: total_org_and_team_roles {
  sql_table_name: "DBT_PRODUCT"."TOTAL_ORG_AND_TEAM_ROLES"
    ;;

  dimension: role {
    type: string
    description: "The organization or team role"
    sql: ${TABLE}."ROLE" ;;
  }

  dimension: role_type {
    type: string
    description: "Is this role team or organization role"
    sql: ${TABLE}."ROLE_TYPE" ;;
  }

  dimension: org_tier {
    type: string
    description: "Organization CS tier"
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }

  dimension: orgs_with_role {
    hidden: yes
    type: number
    description: "Total organizations with any role"
    sql: ${TABLE}."ORGS_WITH_ROLE" ;;
  }

  dimension: profiles_with_role {
    hidden: yes
    type: number
    description: "Total profiles with the specific role"
    sql: ${TABLE}."PROFILES_WITH_ROLE" ;;
  }

  dimension: total_orgs {
    hidden: yes
    type: number
    description: "Total organizations with any kind of role"
    sql: ${TABLE}."TOTAL_ORGS" ;;
  }

  dimension: total_profiles_with_org_role_per_tier_dimension {
    hidden: yes
    type: number
    description: "Total profiles with organization role per org tier"
    sql: ${TABLE}."TOTAL_PROFILES_WITH_ORG_ROLE_PER_TIER" ;;
  }

  dimension: total_profiles_with_team_role_per_tier_demension {
    hidden: yes
    type: number
    description: "Total profiles with team role per org tier"
    sql: ${TABLE}."TOTAL_PROFILES_WITH_TEAM_ROLE_PER_TIER" ;;
  }


  ##### MEASURES #####



  measure: count {
    type: count
    drill_fields: []
  }

  measure: total_organizations_with_role {
    type: max
    description: "Total organizations with any role"
    sql: ${orgs_with_role} ;;
  }

  measure: total_profiles_with_role {
    type: max
    description: "Total profiles with the specific role"
    sql: ${profiles_with_role} ;;
  }

  measure: total_organizations {
    type: max
    description: "Total organizations with any kind of role"
    sql: ${total_orgs} ;;
  }

  measure: average_managers_per_organization {
    type: number
    value_format: "0.0"
    description: "Average profiles with role per organization"
    sql: ${total_profiles_with_role} / ${total_organizations} ;;
  }

  measure: total_profiles_with_org_role_per_tier {
    type: max
    description: "Total profiles with organization role per org tier"
    sql: ${total_profiles_with_org_role_per_tier_dimension} ;;
  }

  measure: total_profiles_with_team_role_per_tier {
    type: max
    description: "Total profiles with team role per org tier"
    sql: ${total_profiles_with_team_role_per_tier_demension} ;;
  }

}

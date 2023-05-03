view: total_org_and_team_roles {
  sql_table_name: "DBT_PRODUCT"."TOTAL_ORG_AND_TEAM_ROLES"
    ;;

  dimension: role {
    type: string
    sql: ${TABLE}."ROLE" ;;
  }

  dimension: role_type {
    type: string
    sql: ${TABLE}."ROLE_TYPE" ;;
  }

  dimension: org_tier {
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }

  dimension: orgs_with_role {
    hidden: yes
    type: number
    sql: ${TABLE}."ORGS_WITH_ROLE" ;;
  }

  dimension: profiles_with_role {
    hidden: yes
    type: number
    sql: ${TABLE}."PROFILES_WITH_ROLE" ;;
  }

  dimension: total_orgs {
    hidden: yes
    type: number
    sql: ${TABLE}."TOTAL_ORGS" ;;
  }


  ##### MEASURES #####



  measure: count {
    type: count
    drill_fields: []
  }

  measure: total_organizations_with_role {
    type: max
    sql: ${orgs_with_role} ;;
  }

  measure: total_profiles_with_role {
    type: max
    sql: ${profiles_with_role} ;;
  }

  measure: total_organizations {
    type: max
    sql: ${total_orgs} ;;
  }

  measure: average_managers_per_organization {
    type: number
    value_format: "0.00%"
    sql: ${total_profiles_with_role} / ${total_organizations} ;;
  }

}

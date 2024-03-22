view: dim_team_profiles {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.dim_team_profiles
    -- if prod -- analytics.dbt_postgres_rds.dim_team_profiles
    ;;

  dimension: organization_team_profile_id {
    type: number
    primary_key: yes
    hidden: yes
    sql: CONCAT(${TABLE}."ORGANIZATION_ID", ${TABLE}."PROFILE_ID", ${TABLE}."TEAM_ID");;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: role {
    type: string
    sql: ${TABLE}."ROLE" ;;
  }

  dimension: team_id {
    type: number
    sql: ${TABLE}."TEAM_ID" ;;
  }

  dimension: approver {
    type: yesno
    sql: ${TABLE}."APPROVER" ;;
  }

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: has_item_adjuster {
    type: yesno
    sql: ${TABLE}."HAS_ITEM_ADJUSTER" ;;
  }

  dimension: has_item_approver {
    type: yesno
    sql: ${TABLE}."HAS_ITEM_APPROVER" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }


##### MEASURES #####


  measure: count {
    type: count
    drill_fields: [name]
  }

  measure: count_distinct_organizations {
    label: "Count Distinct Organizations"
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [name]
  }

  measure: count_distinct_profiles {
    label: "Count Distinct Profiles"
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [name]
  }
}

view: new_roles_per_organization {
  sql_table_name: "DBT_PRODUCT"."NEW_ROLES_PER_ORGANIZATION"
    ;;

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: is_deel_org {
    type: string
    sql: ${TABLE}."IS_DEEL_ORG" ;;
  }

  dimension: has_new_role {
    type: number
    sql: ${TABLE}."HAS_NEW_ROLE" ;;
  }

  dimension: has_old_role {
    type: number
    sql: ${TABLE}."HAS_OLD_ROLE" ;;
  }



##### MEASURES #####


  measure: total_orgs {
    type: count
    drill_fields: []
  }

  measure: deel_orgs_with_new_roles {
    type: count_distinct
    sql: case when ${is_deel_org} = 'yes' and ${has_new_role} = 1 then ${organization_id} end ;;
    drill_fields: []
  }

  measure: orgs_with_new_roles {
    type: count_distinct
    sql: case when ${has_new_role} = 1 then ${organization_id} end ;;
    drill_fields: []
  }

  measure: orgs_with_new_roles_ratio {
    type: number
    value_format: "0.0%"
    sql:  ${orgs_with_new_roles} / ${total_orgs};;
    drill_fields: []
  }

}

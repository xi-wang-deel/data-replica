view: fact_role_tier_summary {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_role_tier_summary
    -- if prod -- analytics.dbt_product.fact_role_tier_summary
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

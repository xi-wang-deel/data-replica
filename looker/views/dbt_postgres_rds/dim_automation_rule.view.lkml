view: dim_automation_rule {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.dim_automation_rule
    -- if prod -- analytics.dbt_postgres_rds.dim_automation_rule
    ;;

  dimension: automation_rule_id {
    type: number
    sql: ${TABLE}."AUTOMATION_RULE_ID" ;;
    primary_key: yes
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}."IS_ACTIVE" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  measure: count {
    type: count
    drill_fields: [name]
  }
}

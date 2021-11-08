view: customer_success_manager {
  derived_table: {
    sql:
      SELECT
        user_id,
        user_name
      FROM analytics.dbt_sales.dim_salesforce_user
      WHERE department = 'Success';;
  }
  dimension: user_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.user_id ;;
  }
  dimension: user_name {
    type: string
    sql: ${TABLE}.user_name ;;
  }
}

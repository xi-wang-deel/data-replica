view: customer_success_manager {
  derived_table: {
    sql:
      select
        user_id,
        user_name,
        user_email
      from analytics.dbt_sales.dim_salesforce_user
      where team ilike '%success%' or department ilike '%success%';;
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
  dimension: user_email {
    type: string
    sql: ${TABLE}.user_email ;;
  }
}

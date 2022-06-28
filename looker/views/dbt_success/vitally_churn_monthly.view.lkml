view: vitally_churn_monthly {
  sql_table_name: "DBT_VITALLY"."VITALLY_CHURN_MONTHLY"
    ;;

  dimension: churned_reason {
    type: string
    sql: ${TABLE}."CHURNED_REASON" ;;
  }

  dimension: churned_sub_reason {
    type: string
    sql: ${TABLE}."CHURNED_SUB_REASON" ;;
  }

  dimension_group: month {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."MONTH" ;;
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: [churn_base*]
    }

  measure: count_churn_reason {
    type: sum
    sql: case when ${churned_reason} is not null then 1 else 0 end ;;
    drill_fields: [churn_base*]
    }

  measure: count_churn_subreason {
    type: sum
    sql: case when ${churned_sub_reason} is not null then 1 else 0 end ;;
    drill_fields: [churn_base*]
  }

  set: churn_base {
    fields: [organization_id, organization.account_name, month_date, churned_reason, churned_sub_reason, churn_and_retention_2mth.activity_type, churn_and_retention_2mth.current_revenue ]
  }

}

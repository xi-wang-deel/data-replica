view: payout_packages {
    sql_table_name:
        -- if dev -- dev_analytics.payments.dim_payment_packages
        -- if prod -- analytics.payments.dim_payment_packages
    ;;

  drill_fields: [payout_package_id]

  dimension: payout_package_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."PAYOUT_PACKAGE_ID" ;;
  }

  dimension_group: created {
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: is_ocp {
    type: yesno
    sql: ${TABLE}."IS_OCP" ;;
  }

  dimension: package_name {
    type: string
    sql: ${TABLE}."PACKAGE_NAME" ;;
  }

  dimension: reference {
    type: string
    sql: ${TABLE}."REFERENCE" ;;
  }

  dimension_group: updated {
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  measure: count_distinct_package_id {
    type: count_distinct
    sql: ${payout_package_id} ;;
    drill_fields: [payout_package_id, package_name]
    description: "Distinct count of the payout package IDs."
  }
}

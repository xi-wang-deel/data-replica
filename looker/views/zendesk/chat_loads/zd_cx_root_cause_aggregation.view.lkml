view: zd_cx_root_cause_aggregation{
    sql_table_name: "DBT_ZENDESK_SUPPORT"."ZD_SUPPORT_L1_ROOT_CAUSE_AGGREGATIONS"
      ;;

  #############DIMENSIONS###############

    dimension_group: month {
      type: time
      timeframes: [
        month,
        quarter,
        year
      ]
      convert_tz: no
      datatype: date
      sql: ${TABLE}."MONTH" ;;
    }

    dimension: root_cause_team {
      type: string
      sql: ${TABLE}."ROOT_CAUSE_TEAM" ;;
    }

    dimension: root_cause_count {
      type: string
      sql: ${TABLE}."ROOT_CAUSE_COUNT" ;;
    }

    dimension: total_contracts {
      type: number
      sql: ${TABLE}."TOTAL_CONTRACTS" ;;
    }

    dimension: total_contractor_contracts {
      type: number
      sql: ${TABLE}."TOTAL_CONTRACTOR_CONTRACTS" ;;
    }

    dimension: total_eor_contracts {
      type: number
      hidden:  yes
      sql: ${TABLE}."TOTAL_EOR_CONTRACTS" ;;
    }

  dimension: total_clients {
    type: number
    sql: ${TABLE}."TOTAL_CLIENTS" ;;
  }

  dimension: total_contractors {
    type: number
    sql: ${TABLE}."TOTAL_CONTRACTORS" ;;
  }

  dimension: total_withdrawals{
    type: number
    sql: ${TABLE}."TOTAL_WITHDRAWALS" ;;
  }

  dimension: total_invoices{
    type: number
    sql: ${TABLE}."TOTAL_INVOICES" ;;
  }

   #############CUSTOM DIMENSIONS###############
  dimension: total_users {
    type: number
    sql: ${total_clients} + ${total_contractors} ;;
  }

  #############MEASURES########################


  measure: root_cause_over_active_contracts {
    type: sum
    value_format: "0.00%"
    sql: ${root_cause_count}/NULLIF(${total_contracts}, 0) ;;
    drill_fields: [month_month, root_cause_team,root_cause_count]
  }

  measure: root_cause_over_contractor_contracts {
    type: sum
    value_format: "0.00%"
    sql: ${root_cause_count}/NULLIF(${total_contractor_contracts}, 0) ;;
    drill_fields: [month_month, root_cause_team,root_cause_count]
  }

  measure: root_cause_over_eor_contracts {
    type: sum
    value_format: "0.00%"
    sql: ${root_cause_count}/NULLIF(${total_eor_contracts}, 0) ;;
    drill_fields: [month_month, root_cause_team,root_cause_count]
  }

  measure: root_cause_over_total_users {
    type: sum
    value_format: "0.00%"
    sql: ${root_cause_count}/NULLIF(${total_users}, 0) ;;
    drill_fields: [month_month, root_cause_team,root_cause_count]
  }

  measure: root_cause_over_total_clients {
    type: sum
    value_format: "0.00%"
    sql: ${root_cause_count}/NULLIF(${total_clients}, 0) ;;
    drill_fields: [month_month, root_cause_team,root_cause_count]
  }

  measure: root_cause_over_total_contractors {
    type: sum
    value_format: "0.00%"
    sql: ${root_cause_count}/NULLIF(${total_contractors}, 0) ;;
    drill_fields: [month_month, root_cause_team,root_cause_count]
  }

  measure: root_cause_over_total_withdrawals {
    type: sum
    value_format: "0.00%"
    sql: ${root_cause_count}/NULLIF(${total_withdrawals}, 0) ;;
    drill_fields: [month_month, root_cause_team,root_cause_count]
  }

  measure: root_cause_over_total_invoices {
    type: sum
    value_format: "0.00%"
    sql: ${root_cause_count}/NULLIF(${total_invoices}, 0) ;;
    drill_fields: [month_month, root_cause_team,root_cause_count]
  }

    measure: sum_root_cause {
      type: sum
      sql: ${root_cause_count};;
      drill_fields: [month_month, root_cause_team, sum_root_cause]
    }

  }

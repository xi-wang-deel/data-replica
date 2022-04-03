view: zd_chatloads_per_active {
  sql_table_name: "DBT_ZENDESK_SUPPORT"."ZD_CHATLOADS_PER_ACTIVE"
    ;;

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

  dimension: tag {
    type: string
    sql: ${TABLE}."TAG" ;;
  }

  dimension: custom_root_cause_support {
    type: string
    sql: ${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT" ;;
  }

  dimension: custom_root_cause_support_top_10 {
    type: string
    sql: ${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT_TOP_10" ;;
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}."TEAM_NAME" ;;
  }

  dimension: tag_count {
    type: number
    hidden: yes
    sql: ${TABLE}."TAG_COUNT" ;;
  }

  measure: overall_tag_counts {
    type: sum
    sql: ${tag_count};;
  }

  dimension: count_total_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_TOTAL_CONTRACTS_ACTIVE" ;;
  }

  measure: overall_contracts {
    type: average
    sql: ${count_total_contracts_active};;
  }

  dimension: count_eor_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_EOR_CONTRACTS_ACTIVE" ;;
  }

  measure: overall_eor_contracts {
    type: average
    sql: ${count_eor_contracts_active};;
  }

  dimension: count_contractor_contracts_active {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_CONTRACTOR_CONTRACTS_ACTIVE" ;;
  }

  dimension: count_active_clients {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_ACTIVE_CLIENTS" ;;
  }

  dimension: count_active_contractors {
    type: number
    hidden: yes
    sql: ${TABLE}."COUNT_ACTIVE_CONTRACTORS" ;;
  }

  measure: chatload_pct_old {
    type: sum
    value_format: "0.0%"
    sql: CASE
         WHEN ${TABLE}."TEAM_NAME" = 'Payments' THEN ${tag_count}/NULLIF(${count_active_clients} + ${count_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Integrations' THEN ${tag_count}/NULLIF(${count_total_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Contracts' THEN ${tag_count}/NULLIF(${count_contractor_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'EOR' THEN ${tag_count}/NULLIF(${count_eor_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Home' THEN ${tag_count}/NULLIF(${count_active_clients} + ${count_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Other' THEN ${tag_count}/NULLIF(${count_active_clients} + ${count_active_contractors}, 0)
        END ;;
    drill_fields: [month_month, team_name, custom_root_cause_support, tag, tag_count]
  }

  measure: chatload_pct {
    type: sum
    value_format: "0.0%"
    sql: CASE
         WHEN ${TABLE}."TEAM_NAME" = 'Payments' THEN ${tag_count}/NULLIF(${count_active_clients} + ${count_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Integrations' THEN ${tag_count}/NULLIF(${count_total_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Contracts' THEN ${tag_count}/NULLIF(${count_active_clients} + ${count_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'EOR' THEN ${tag_count}/NULLIF(${count_eor_contracts_active}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Home' THEN ${tag_count}/NULLIF(${count_active_clients} + ${count_active_contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Other' THEN ${tag_count}/NULLIF(${count_active_clients} + ${count_active_contractors}, 0)
        END ;;
    drill_fields: [month_month, team_name, custom_root_cause_support, tag, tag_count]
  }

  measure: chatload_per_all_active_contracts {
    type: sum
    value_format: "0.00%"
    sql: ${tag_count}/NULLIF(${count_total_contracts_active}, 0) ;;
    drill_fields: [month_month, team_name, custom_root_cause_support, tag, tag_count]
  }

  measure: chatload_per_eor_active_contracts {
    type: sum
    value_format: "0.00%"
    sql: ${tag_count}/NULLIF(${count_eor_contracts_active}, 0) ;;
    drill_fields: [month_month, team_name, custom_root_cause_support, tag, tag_count]
  }

  measure: chatload_per_contractor_active_contracts {
    type: sum
    value_format: "0.00%"
    sql: ${tag_count}/NULLIF(${count_contractor_contracts_active}, 0) ;;
    drill_fields: [month_month, team_name, custom_root_cause_support, tag, tag_count]
  }

  measure: chatload_per_all_active_users {
    type: sum
    value_format: "0.00%"
    sql: ${tag_count}/NULLIF(${count_active_clients} + ${count_active_contractors}, 0) ;;
    drill_fields: [month_month, team_name, custom_root_cause_support, tag, tag_count]
  }

}

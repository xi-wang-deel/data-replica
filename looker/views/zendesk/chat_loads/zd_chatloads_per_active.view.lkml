view: zd_chatloads_per_active {
  sql_table_name: "DBT_ZENDESK_SUPPORT"."ZD_CHATLOADS_PER_ACTIVE"
    ;;

  dimension: clients {
    type: number
    sql: ${TABLE}."CLIENTS" ;;
  }

  dimension: contractors {
    type: number
    sql: ${TABLE}."CONTRACTORS" ;;
  }

  dimension: counts {
    type: number
    sql: ${TABLE}."COUNTS" ;;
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

  dimension: tag_name {
    type: string
    sql: ${TABLE}."TAG_NAME" ;;
  }

  dimension: custom_root_cause_support {
    type: string
    sql: ${TABLE}."CUSTOM_ROOT_CAUSE_SUPPORT" ;;
  }

  dimension: team_name {
    type: string
    sql: ${TABLE}."TEAM_NAME" ;;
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

  dimension: official_team_name {
    type: string
    sql: CASE WHEN ${TABLE}."TEAM_NAME" = 'Other'
              AND ${custom_root_cause_support} like '%payments%'
              THEN 'Payments' ELSE ${TABLE}."TEAM_NAME" END;;
  }


  measure: calc_chatload_per_user {
    type: sum
    value_format: "0.0%"
    sql: CASE
         WHEN ${TABLE}."TEAM_NAME" = 'Payments' THEN ${counts}/NULLIF(${clients} + ${contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Integrations' THEN ${counts}/NULLIF(${total_contracts}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Contracts' THEN ${counts}/NULLIF(${total_contractor_contracts}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'EOR' THEN ${counts}/NULLIF(${total_eor_contracts}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Home' THEN THEN ${counts}/NULLIF(${clients} + ${contractors}, 0)
         WHEN ${TABLE}."TEAM_NAME" = 'Other' THEN THEN ${counts}/NULLIF(${clients} + ${contractors}, 0)
        END ;;
    drill_fields: [team_name,custom_root_cause_support, tag_name, counts, month_month]
  }


  measure: calc_chatload_per_active_contract {
    type: sum
    value_format: "0.00%"
    sql: ${counts}/NULLIF(${total_contracts}, 0) ;;
    drill_fields: [team_name, custom_root_cause_support, tag_name, counts, month_month]
  }

  measure: overall_contracts {
    type: average
    sql: ${total_contracts};;
  }

  measure: overall_eor_contracts {
    type: average
    sql: ${total_eor_contracts};;
  }

  measure: overall_counts {
    type: sum
    sql: ${counts};;
  }



  measure: count {
    type: count
    drill_fields: [tag_name, team_name]
  }
}

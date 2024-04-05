view: fact_draft_contracts {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_draft_contracts
    -- if prod -- analytics.dbt_postgres_rds.fact_draft_contracts
    ;;

  dimension: draft_contract_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."DRAFT_CONTRACT_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: integration_type {
    type: string
    sql: ${TABLE}."INTEGRATION_TYPE" ;;
  }

  dimension: name_in_draft_contract {
    type: string
    sql: ${TABLE}."DRAFT_NAME" ;;
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week
    ]
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week
    ]
    sql: ${TABLE}."CREATED_AT" ;;
  }



  ###############
  # MEASURES
  ###############

  measure: count {
    type: count
    drill_fields: [detail*]
  }

   ###############
  # SETS
  ###############

  set: detail {
    fields: [
      contract_id,
      fact_contracts.admin_dash_link,
      fact_contracts.client_profile_id,
      fact_contracts.contractor_profile_id,
      fact_contracts.contract_type_group,
      fact_contracts.status,
      created_at_time,
      updated_at_time,
      fact_contracts.effective_date_time

    ]
  }


   }

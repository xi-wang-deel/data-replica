  view: fact_contracts_activity {
    sql_table_name: "DBT_POSTGRES_RDS"."FACT_CONTRACTS_ACTIVITY"
      ;;

    dimension: admin_dash_link {
      type: string
      sql: ${TABLE}."ADMIN_DASH_LINK" ;;
    }

    dimension: client_country {
      type: string
      sql: ${TABLE}."CLIENT_COUNTRY" ;;
    }

    dimension: client_email {
      type: string
      sql: ${TABLE}."CLIENT_EMAIL" ;;
    }

    dimension: has_background_check {
      type: yesno
      sql: ${TABLE}."HAS_BACKGROUND_CHECK" ;;
    }

    dimension: client_last_organization_id {
      type: number
      sql: ${TABLE}."CLIENT_LAST_ORGANIZATION_ID" ;;
    }

    dimension: client_name {
      type: string
      sql: ${TABLE}."CLIENT_NAME" ;;
    }

    dimension: client_profile_id {
      type: number
      sql: ${TABLE}."CLIENT_PROFILE_ID" ;;
    }

    dimension: company_name {
      type: string
      sql: ${TABLE}."COMPANY_NAME" ;;
    }

    dimension_group: completed {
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
      sql: ${TABLE}."COMPLETED_DATE" ;;
    }

    dimension: contract_id {
      type: number
      sql: ${TABLE}."CONTRACT_ID" ;;
    }

    dimension: contract_status {
      type: string
      sql: ${TABLE}."CONTRACT_STATUS" ;;
    }

    dimension: contract_type {
      type: string
      sql: ${TABLE}."CONTRACT_TYPE" ;;
    }

    dimension: contract_type_main {
      type: string
      description: "Main contract type (ic, hris, eor, peo, gp)"
      sql: ${TABLE}."CONTRACT_TYPE_MAIN" ;;
    }

    dimension: contract_type_group {
      type: string
      description: "Grouping of the contract type"
      sql: ${TABLE}."CONTRACT_TYPE_GROUP" ;;
    }

    dimension: contractor_country {
      type: string
      sql: ${TABLE}."CONTRACTOR_COUNTRY" ;;
    }

    dimension: contractor_email {
      type: string
      sql: ${TABLE}."CONTRACTOR_EMAIL" ;;
    }

    dimension: contractor_name {
      type: string
      sql: ${TABLE}."CONTRACTOR_NAME" ;;
    }

    dimension: contractor_profile_id {
      type: number
      sql: ${TABLE}."CONTRACTOR_PROFILE_ID" ;;
    }

    dimension: country {
      type: string
      map_layer_name: countries
      sql: ${TABLE}."COUNTRY" ;;
    }

    dimension: currency {
      type: string
      sql: ${TABLE}."CURRENCY" ;;
    }

    dimension_group: date {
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
      sql: ${TABLE}."DATE" ;;
    }

    dimension: employment_country {
      type: string
      sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
    }

    dimension: employment_state {
      type: string
      sql: ${TABLE}."EMPLOYMENT_STATE" ;;
    }

    dimension: eor_active_type {
      type: string
      sql: ${TABLE}."EOR_ACTIVE_TYPE" ;;
    }

    dimension: eor_termination_type {
      type: string
      sql: ${TABLE}."EOR_TERMINATION_TYPE" ;;
    }

    dimension: eor_is_internal {
      type: yesno
      sql: ${TABLE}."EOR_IS_INTERNAL" ;;
    }

    dimension: eor_legal_name {
      type: string
      sql: ${TABLE}."EOR_LEGAL_NAME" ;;
    }

    dimension: eor_name {
      type: string
      sql: case
          when ${TABLE}."EOR_NAME" = 'Credit Control' then 'People 2.0'
          else ${TABLE}."EOR_NAME"
         end ;;
    }

    dimension: eor_type {
      type: string
      sql: ${TABLE}."EOR_TYPE" ;;
    }

    dimension: hiring_country {
      type: string
      sql: ${TABLE}."HIRING_COUNTRY" ;;
    }

    dimension: is_activated_or_deactivated {
      type: string
      sql: ${TABLE}."IS_ACTIVATED_OR_DEACTIVATED" ;;
    }

    dimension: is_end_of_quarter_or_now {
      type: number
      sql: ${TABLE}."IS_END_OF_QUARTER_OR_NOW" ;;
    }

    dimension: is_month_last_day_or_now {
      type: number
      sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
    }

    dimension: is_msa {
      type: yesno
      sql: ${TABLE}."IS_MSA" ;;
    }

    dimension: is_new_contract {
      type: yesno
      sql: ${TABLE}."IS_NEW_CONTRACT" ;;
    }

    dimension: is_payroll_active {
      type: yesno
      sql: ${TABLE}."IS_PAYROLL_ACTIVE" ;;
    }

    dimension: is_shielded {
      type: yesno
      sql: ${TABLE}."IS_SHIELDED" ;;
    }

    dimension: job_title {
      type: string
      sql: ${TABLE}."JOB_TITLE" ;;
    }

    dimension: job_title_group {
      type: string
      sql: ${TABLE}."JOB_TITLE_GROUP" ;;
    }

    dimension: job_title_name {
      type: string
      sql: ${TABLE}."JOB_TITLE_NAME" ;;
    }

    dimension_group: next {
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
      sql: ${TABLE}."NEXT_DATE" ;;
    }

    dimension: organization_id {
      type: number
      sql: ${TABLE}."ORGANIZATION_ID" ;;
    }

    dimension_group: previous {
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
      sql: ${TABLE}."PREVIOUS_DATE" ;;
    }

    dimension: annual_salary_usd {
      type: number
      sql: ${TABLE}."ANNUAL_SALARY_USD" ;;
    }

    dimension_group: start {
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
      sql: ${TABLE}."START_DATE" ;;
    }

    dimension_group: activated {
      type: time
      description: "Date of activation of contract"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."ACTIVATED_AT" ;;
    }

    dimension_group: deactivated {
      type: time
      description: "Date of deactivation of contract"
      timeframes: [
        raw,
        time,
        date,
        week,
        month,
        quarter,
        year
      ]
      sql: ${TABLE}."DEACTIVATED_AT" ;;
    }

    dimension: state {
      type: string
      sql: ${TABLE}."STATE" ;;
    }

    dimension: team_id {
      type: number
      sql: ${TABLE}."TEAM_ID" ;;
    }

  ##################
  #---PARAMETERS---#
  ##################

  parameter: timeframe_start_date {
    type: date_time
    description: "Timeframe start date."
  }

  parameter: timeframe_end_date {
    type: date_time
    description: "Timeframe end date."
  }

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_date {
    type: string
    sql:
        CASE
        WHEN {% parameter timeframe_picker %} = 'Date' THEN ${date_date}
        WHEN {% parameter timeframe_picker %} = 'Week' THEN ${date_week}
        WHEN {% parameter timeframe_picker %} = 'Month' THEN ${date_month}
        WHEN {% parameter timeframe_picker %} = 'Quarter' THEN ${date_quarter}
        END ;;
  }

  #########################
  #---CUSTOM DIMENSIONS---#
  #########################

  dimension: date_contract_id {
    type: string
    sql: concat(${date_raw}, ${contract_id}) ;;
    primary_key: yes
  }

  dimension: is_start_date {
    type: yesno
    sql: date_trunc('month', ${date_raw}) = date_trunc('month', {% parameter timeframe_start_date %}) ;;
  }

  dimension: is_end_date {
    type: yesno
    sql: date_trunc('month', ${date_raw}) = date_trunc('month',{% parameter timeframe_end_date %}) ;;
  }

  dimension: is_between_start_end_date {
    type: yesno
    sql: ${date_raw} between date_trunc('month', {% parameter timeframe_start_date %}) and last_day({% parameter timeframe_end_date %}) ;;
  }

  dimension: is_remote {
    type: yesno
    sql: ${country} != ${hiring_country} ;;
  }

  dimension: is_new {
    type: yesno
    sql: ${start_date} = ${date_date} ;;
  }

  dimension: is_ending {
    type: yesno
    sql: ${completed_date} = ${date_date} ;;
  }

  ############
  #---SETS---#
  ############

  # ----- Sets of fields for drilling ------
  set: detail {
    fields: [
      admin_dash_link,
      contract_id,
      eor_contracts.employment_country,
      contract_status,
      contract.client_signed_date,
      employee_contract.contractor_signed_date,
      eor_contracts.actual_start_date,
      eor_contracts.employee_legal_name,
      eor_contracts.employee_email,
      company_name,
      client_name,
      client_email,
      eor_name
    ]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: distinct_count {
    type: count_distinct
    sql: ${TABLE}."CONTRACT_ID" ;;
    drill_fields: [detail*]
  }

  measure: count_background_checks {
    type: count
    filters: [has_background_check: "yes"]
    drill_fields: [admin_dash_link, contract_id, start_date, client_name, client_email, company_name, eor_name, contract_status]
  }

  measure: count_activated {
    type: sum
    sql: case when ${is_activated_or_deactivated} = 'activated_contract' then 1 else 0 end ;;
    filters: [is_activated_or_deactivated: "activated_contract"]
    drill_fields: [admin_dash_link, contract_id, start_date, client_name, client_email, company_name, eor_name, contract_status]
  }

  measure: count_deactivated {
    type: sum
    sql: case when ${is_activated_or_deactivated} = 'deactivated_contract' then -1 else 0 end ;;
    filters: [is_activated_or_deactivated: "deactivated_contract"]
    drill_fields: [admin_dash_link, contract_id, start_date, client_name, client_email, company_name, eor_name, contract_status]
  }

  measure: total_annual_salary_usd {
    type: sum
    sql: ${annual_salary_usd} ;;
  }

}


view: derived_active_entity_count {

  derived_table: {
    sql:
        select
          case
            when eor_name = 'Credit Control' then 'People 2.0'
            else eor_name
          end as eor_name,
          count(*) as total_count,
          rank() over (order by count(*) desc) AS rnk
        from "DBT_POSTGRES_RDS"."FACT_CONTRACTS_ACTIVITY"
        where
          is_month_last_day_or_now = 1
          and date_trunc(month, date) = date_trunc(month, current_date())
        group by 1
        order by 2 desc
        ;;
  }

  measure: count {
    type: count
  }

  dimension: eor_name {
    type: string
    sql: ${TABLE}.eor_name ;;
  }

  dimension: total_count {
    type: number
    sql: ${TABLE}.total_count ;;
  }

  dimension: rnk {
    type: number
    sql: ${TABLE}.rnk ;;
  }

  dimension: ranked_eor_name {
    type: string
    sql:
        case
          when ${rnk} < 10 THEN '0'|| ${rnk} || ') ' || ${eor_name}
          else ${rnk} || ') ' || ${eor_name}
        end ;;
  }
}

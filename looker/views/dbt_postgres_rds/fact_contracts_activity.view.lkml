view: contracts_activity {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_CONTRACTS_ACTIVITY"
    ;;

  dimension: client_country {
    type: string
    sql: ${TABLE}."CLIENT_COUNTRY" ;;
  }

  dimension: contractor_country {
    type: string
    sql: ${TABLE}."CONTRACTOR_COUNTRY" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
    description: "Link to fact_contracts."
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

  dimension: eor_name {
    type: string
    sql: case
          when ${TABLE}."EOR_NAME" = 'Credit Control' then 'People 2.0'
          else ${TABLE}."EOR_NAME"
         end ;;
  }

  dimension: eor_legal_name {
    type: string
    sql: ${TABLE}."EOR_LEGAL_NAME" ;;
  }

  dimension: eor_type {
    type: string
    sql: ${TABLE}."EOR_TYPE" ;;
    description: "Affiliate, deel, or partner."
  }

  dimension: is_month_last_day_or_now {
    type: number
    sql: ${TABLE}."IS_MONTH_LAST_DAY_OR_NOW" ;;
    description: "Use this flag if using '_active' fields to prevent duplication over periods greater than a day."
  }

  dimension: is_end_of_quarter_or_now {
    type: number
    sql: ${TABLE}."IS_END_OF_QUARTER_OR_NOW" ;;
    description: "Use this flag if using '_active' fields to prevent duplication over periods greater than a day."
  }

  dimension: eor_active_type {
    type: string
    sql: ${TABLE}."EOR_ACTIVE_TYPE" ;;
    description: "Waiting for deposit, start date in the future or live employee."
  }

  dimension: is_payroll_active {
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ACTIVE" ;;
  }

  dimension: admin_dash_link {
    type: string
    sql: ${TABLE}."ADMIN_DASH_LINK" ;;
    link: {
      label: "Admin Dash Link"
      url: "{{ value }}"
    }
    description: "Admin dash link."
  }

  dimension: contract_status {
    type: string
    sql: ${TABLE}."CONTRACT_STATUS" ;;
    description: "Current contract status."
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: completed_date {
    type: date_raw
    sql: ${TABLE}."COMPLETED_DATE" ;;
  }

  dimension_group: start {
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
    sql: ${TABLE}."START_DATE" ;;
  }

  dimension: is_new_contract {
    type: yesno
    sql: ${TABLE}."IS_NEW_CONTRACT" ;;
  }

  dimension: client_last_organization_id {
    type: number
    sql: ${TABLE}."CLIENT_LAST_ORGANIZATION_ID" ;;
  }

  dimension: client_email {
    type: string
    sql: ${TABLE}."CLIENT_EMAIL" ;;
  }

  dimension: client_name {
    type: string
    sql: ${TABLE}."CLIENT_NAME" ;;
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}."COMPANY_NAME" ;;
  }

  dimension: is_activated_or_deactivated {
    type: string
    sql: ${TABLE}."IS_ACTIVATED_OR_DEACTIVATED" ;;
  }

  dimension: is_shielded {
    type: yesno
    sql: ${TABLE}."IS_SHIELDED" ;;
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

  measure: count {
    type: count
    drill_fields: [eor_name, eor_type]
  }

  measure: distinct_count {
    type: count_distinct
    sql: ${TABLE}."CONTRACT_ID" ;;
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

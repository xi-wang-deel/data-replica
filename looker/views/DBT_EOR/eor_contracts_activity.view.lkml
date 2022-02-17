view: eor_contracts_activity {
  sql_table_name: "DBT_EOR"."EOR_CONTRACTS_ACTIVITY"
    ;;

  dimension: client_country {
    type: string
    sql: ${TABLE}."CLIENT_COUNTRY" ;;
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

  dimension: eor_active_type {
    type: string
    sql: ${TABLE}."EOR_ACTIVE_TYPE" ;;
    description: "Waiting for deposit, start date in the future or live employee."
  }

    dimension: is_payroll_active {
    type: yesno
    sql: ${TABLE}."IS_PAYROLL_ACTIVE" ;;
  }

  measure: count {
    type: count
    drill_fields: [eor_name, eor_type]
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
        from "DBT_EOR"."EOR_CONTRACTS_ACTIVITY"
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

view: agg_eor_contracts_expected_to_start {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.agg_eor_contracts_expected_to_start
    -- if prod -- analytics.dbt_eor.agg_eor_contracts_expected_to_start
    ;;

  ##################
  #---PARAMETERS---#
  ##################

  parameter: count_type {
    label: "Type of EOR count"
    type: string
    description: "- Current Day - MTD: EOR Contracts expected to start at the end of previous day and corresponding days of prior months
    - End of the month: EOR Contracts expected to start at the end of previous day of current month and last day of prior months
    - All dates: EOR Contracts expected to start at any point in time - please use it with dimension active_date_date
    - Pick a day (1-31): EOR Contracts expected to start at the end of selected day of month"

    default_value: "Current Day - MTD"
    allowed_value: {value: "Current Day - MTD"}
    allowed_value: {value: "End of the month"}
    allowed_value: {value: "All dates"}
    allowed_value: {value: "1"}
    allowed_value: {value: "2"}
    allowed_value: {value: "3"}
    allowed_value: {value: "4"}
    allowed_value: {value: "5"}
    allowed_value: {value: "6"}
    allowed_value: {value: "7"}
    allowed_value: {value: "8"}
    allowed_value: {value: "9"}
    allowed_value: {value: "10"}
    allowed_value: {value: "11"}
    allowed_value: {value: "12"}
    allowed_value: {value: "13"}
    allowed_value: {value: "14"}
    allowed_value: {value: "15"}
    allowed_value: {value: "16"}
    allowed_value: {value: "17"}
    allowed_value: {value: "18"}
    allowed_value: {value: "19"}
    allowed_value: {value: "20"}
    allowed_value: {value: "21"}
    allowed_value: {value: "22"}
    allowed_value: {value: "23"}
    allowed_value: {value: "24"}
    allowed_value: {value: "25"}
    allowed_value: {value: "26"}
    allowed_value: {value: "27"}
    allowed_value: {value: "28"}
    allowed_value: {value: "29"}
    allowed_value: {value: "30"}
    allowed_value: {value: "31"}

  }

  #########################
  #---    DIMENSIONS   ---#
  #########################

  dimension: build_source {
    type: string
    sql: ${TABLE}."BUILD_SOURCE" ;;
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}."COMPANY_NAME" ;;
  }

  dimension_group: snapshot_date {
    type: time
    timeframes: [
      raw,
      date,
      month
    ]
    convert_tz: no
    sql: ${TABLE}."D_DATE" ;;
  }

  dimension: date_day_number {
    type: number
    sql: ${TABLE}."D_DAY_NUMBER" ;;
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
  }

  dimension: employment_subregion {
    type: string
    sql: ${TABLE}."EMPLOYMENT_SUBREGION" ;;
  }

  dimension: employment_region {
    type: string
    sql: ${TABLE}."EMPLOYMENT_REGION" ;;
  }

  dimension: eor_name {
    type: string
    sql: ${TABLE}."EOR_NAME" ;;
  }

  dimension: eor_type {
    type: string
    sql: ${TABLE}."EOR_TYPE" ;;
  }

  dimension: count_starting_month_0 {
    type: number
    sql: ${TABLE}."COUNT_STARTING_MONTH_0" ;;
    hidden: yes
  }

  dimension: count_starting_month_1 {
    type: number
    sql: ${TABLE}."COUNT_STARTING_MONTH_1" ;;
    hidden: yes
  }

  dimension: count_starting_month_2_and_later {
    type: number
    sql: ${TABLE}."COUNT_STARTING_MONTH_2_AND_LATER" ;;
    hidden: yes
  }

  dimension: is_month_last_day_or_now {
    type: yesno
    sql: case
            when ${snapshot_date_date} = last_day(${snapshot_date_date}::date) and date_trunc('month', ${snapshot_date_date}::date) != date_trunc('month', current_date()) then true
            when ${snapshot_date_date} = dateadd(day, -1, current_date()) then true
            else false
        end ;;
  }

  #########################
  #---     MEASURES    ---#
  #########################


  measure: count_eor_contracts_starting_month_0 {
    type: sum
    label: "Count EOR Contracts - start date current month (M0)"
    description: "Count active EOR contracts at the end of selected day or month.
    In order to control this measure please use parameter 'count_type':
    - Current Day - MTD: EOR Contracts active at the end of previous day and corresponding days of prior months
    - End of the month: Contracts active at the end of previous day of current month and last day of prior months
    - All dates: EOR Contracts active at any point in time - please use it with dimension active_date_date"
    sql: CASE
            WHEN
              {% parameter count_type %} = 'Current Day - MTD' and
                case when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number} then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}
                     when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1 and ${date_day_number} = 30 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1
                     when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2 and ${date_day_number} = 29 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2
                     when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3 and ${date_day_number} = 28 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3
                end
              THEN ${count_starting_month_0}
            WHEN
              {% parameter count_type %} = 'End of the month' and ${is_month_last_day_or_now} = 'Yes'
              THEN ${count_starting_month_0}
            WHEN
              {% parameter count_type %} = 'All dates'
              THEN ${count_starting_month_0}
            WHEN
              {% parameter count_type %} = '31' and
                case when 31 = ${date_day_number} then 31 = ${date_day_number}
                     when 31 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+1
                     when 31 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+2
                     when 31 = ${date_day_number}+3 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+3
                end
              THEN ${count_starting_month_0}
            WHEN
              {% parameter count_type %} = '30' and
                case when 30 = ${date_day_number} then 30 = ${date_day_number}
                     when 30 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+1
                     when 30 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+2
                end
              THEN ${count_starting_month_0}
            WHEN
              {% parameter count_type %} = '29' and
                case when 29 = ${date_day_number} then 29 = ${date_day_number}
                     when 29 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 29 = ${date_day_number}+1
                end
              THEN ${count_starting_month_0}
            WHEN
              {% parameter count_type %} = ${date_day_number}::text
              THEN ${count_starting_month_0}
         END ;;
    }

  measure: count_eor_contracts_starting_month_1 {
    type: sum
    label: "Count EOR Contracts - start date next month (M1)"
    description: "Count active EOR contracts at the end of selected day or month.
    In order to control this measure please use parameter 'count_type':
    - Current Day - MTD: EOR Contracts active at the end of previous day and corresponding days of prior months
    - End of the month: Contracts active at the end of previous day of current month and last day of prior months
    - All dates: EOR Contracts active at any point in time - please use it with dimension active_date_date"
    sql: CASE
            WHEN
              {% parameter count_type %} = 'Current Day - MTD' and
                case when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number} then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}
                     when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1 and ${date_day_number} = 30 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1
                     when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2 and ${date_day_number} = 29 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2
                     when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3 and ${date_day_number} = 28 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3
                end
              THEN ${count_starting_month_1}
            WHEN
              {% parameter count_type %} = 'End of the month' and ${is_month_last_day_or_now} = 'Yes'
              THEN ${count_starting_month_1}
            WHEN
              {% parameter count_type %} = 'All dates'
              THEN ${count_starting_month_1}
            WHEN
              {% parameter count_type %} = '31' and
                case when 31 = ${date_day_number} then 31 = ${date_day_number}
                     when 31 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+1
                     when 31 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+2
                     when 31 = ${date_day_number}+3 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+3
                end
              THEN ${count_starting_month_1}
            WHEN
              {% parameter count_type %} = '30' and
                case when 30 = ${date_day_number} then 30 = ${date_day_number}
                     when 30 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+1
                     when 30 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+2
                end
              THEN ${count_starting_month_1}
            WHEN
              {% parameter count_type %} = '29' and
                case when 29 = ${date_day_number} then 29 = ${date_day_number}
                     when 29 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 29 = ${date_day_number}+1
                end
              THEN ${count_starting_month_1}
            WHEN
              {% parameter count_type %} = ${date_day_number}::text
              THEN ${count_starting_month_1}
         END ;;
  }

  measure: count_eor_contracts_starting_month_2_and_later {
    type: sum
    label: "Count EOR Contracts - start date further months (M2+)"
    description: "Count active EOR contracts at the end of selected day or month.
    In order to control this measure please use parameter 'count_type':
    - Current Day - MTD: EOR Contracts active at the end of previous day and corresponding days of prior months
    - End of the month: Contracts active at the end of previous day of current month and last day of prior months
    - All dates: EOR Contracts active at any point in time - please use it with dimension active_date_date"
    sql: CASE
            WHEN
              {% parameter count_type %} = 'Current Day - MTD' and
                case when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number} then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}
                     when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1 and ${date_day_number} = 30 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+1
                     when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2 and ${date_day_number} = 29 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+2
                     when date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3 and ${date_day_number} = 28 and ${is_month_last_day_or_now} = 'Yes' then date_part('day', dateadd(day, -1, CURRENT_TIMESTAMP)) = ${date_day_number}+3
                end
              THEN ${count_starting_month_2_and_later}
            WHEN
              {% parameter count_type %} = 'End of the month' and ${is_month_last_day_or_now} = 'Yes'
              THEN ${count_starting_month_2_and_later}
            WHEN
              {% parameter count_type %} = 'All dates'
              THEN ${count_starting_month_2_and_later}
            WHEN
              {% parameter count_type %} = '31' and
                case when 31 = ${date_day_number} then 31 = ${date_day_number}
                     when 31 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+1
                     when 31 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+2
                     when 31 = ${date_day_number}+3 and ${is_month_last_day_or_now} = 'Yes' then 31 = ${date_day_number}+3
                end
              THEN ${count_starting_month_2_and_later}
            WHEN
              {% parameter count_type %} = '30' and
                case when 30 = ${date_day_number} then 30 = ${date_day_number}
                     when 30 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+1
                     when 30 = ${date_day_number}+2 and ${is_month_last_day_or_now} = 'Yes' then 30 = ${date_day_number}+2
                end
              THEN ${count_starting_month_2_and_later}
            WHEN
              {% parameter count_type %} = '29' and
                case when 29 = ${date_day_number} then 29 = ${date_day_number}
                     when 29 = ${date_day_number}+1 and ${is_month_last_day_or_now} = 'Yes' then 29 = ${date_day_number}+1
                end
              THEN ${count_starting_month_2_and_later}
            WHEN
              {% parameter count_type %} = ${date_day_number}::text
              THEN ${count_starting_month_2_and_later}
         END ;;
  }

}

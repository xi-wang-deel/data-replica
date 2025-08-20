  view: derived_workers_daily_activity {
    derived_table: {
      sql: select
              base_date,
              base_month,
              base_quarter,
              base_year,
              max(COUNT(DISTINCT case when was_active_first_day_of_month and base_date <= current_date and date_trunc(month, base_date) = base_month then worker_id  end )) over (partition by base_month) AS active_beginning_of_month,
              max(COUNT(DISTINCT case when was_active_first_day_of_quarter and base_date <= current_date and date_trunc(quarter, base_date) = base_quarter then worker_id  end )) over (partition by base_quarter) AS active_beginning_of_quarter,
              max(COUNT(DISTINCT case when was_active_first_day_of_year and base_date <= current_date and date_trunc(year, base_date) = base_year then worker_id  end )) over (partition by base_year) AS active_beginning_of_year,
              max(COUNT(DISTINCT case when was_active_last_day_of_month and base_date <= current_date and last_day(base_date,month) = base_date then worker_id  end )) over (partition by base_month) AS active_end_of_month,
              max(COUNT(DISTINCT case when was_active_last_day_of_quarter and base_date <= current_date and last_day(base_date,quarter) = base_date then worker_id  end )) over (partition by base_quarter) AS active_end_of_quarter,
              max(COUNT(DISTINCT case when was_active_last_day_of_year and base_date <= current_date and last_day(base_date,year) = base_date then worker_id  end )) over (partition by base_year) AS active_end_of_year,
              sum(COUNT(DISTINCT case when was_terminated_this_day then worker_id end )) over (partition by base_month order by base_date) AS terminated_mtd,
              sum(COUNT(DISTINCT case when was_terminated_this_day then worker_id end )) over (partition by base_quarter order by base_date ) AS terminated_qtd,
              sum(COUNT(DISTINCT case when was_terminated_this_day then worker_id end )) over (partition by base_year order by base_date ) AS terminated_ytd,


              from dev_people_analytics.dbt_employees.fact_workers_daily_activity

              group by all
              order by base_date desc;;
    }

    measure: count {
      type: count
      drill_fields: [detail*]
    }

    dimension: base_date {
      type: date
      sql: ${TABLE}."BASE_DATE" ;;
    }

    dimension: base_month {
      type: date
      sql: ${TABLE}."BASE_MONTH" ;;
    }

    dimension: base_quarter {
      type: date
      sql: ${TABLE}."BASE_QUARTER" ;;
    }

    dimension: base_year {
      type: date
      sql: ${TABLE}."BASE_YEAR" ;;
    }

    measure: active_beginning_of_month {
      type: max
      sql: ${TABLE}."ACTIVE_BEGINNING_OF_MONTH" ;;
    }

    measure: active_beginning_of_quarter {
      type: max
      sql: ${TABLE}."ACTIVE_BEGINNING_OF_QUARTER" ;;
    }

    measure: active_beginning_of_year {
      type: max
      sql: ${TABLE}."ACTIVE_BEGINNING_OF_YEAR" ;;
    }

    measure: active_end_of_month {
      type: max
      sql: ${TABLE}."ACTIVE_END_OF_MONTH" ;;
    }

    measure: active_end_of_quarter {
      type: max
      sql: ${TABLE}."ACTIVE_END_OF_QUARTER" ;;
    }

    measure: active_end_of_year {
      type: max
      sql: ${TABLE}."ACTIVE_END_OF_YEAR" ;;
    }

    measure: terminated_ytd {
      type: max
      sql: ${TABLE}."TERMINATED_YTD" ;;
    }

    measure: terminated_mtd {
      type: max
      sql: ${TABLE}."TERMINATED_MTD" ;;
    }

    measure: terminated_qtd {
      type: max
      sql: ${TABLE}."TERMINATED_QTD" ;;
    }

    set: detail {
      fields: [
        base_date,
        base_month,
        base_quarter,
        base_year,
        active_beginning_of_month,
        active_beginning_of_quarter,
        active_beginning_of_year
      ]
    }
  }
